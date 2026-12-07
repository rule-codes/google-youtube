import Byte
import Google_YouTube
import HTTP
import HTTP_Client
import IETF_RFC_9110
import Synchronization
import Testing

@Suite
struct `Google.YouTube.Client Tests` {
    struct Seen: Equatable {
        var method: String
        var address: String
        var bearer: String?
        var range: String?
        var body: String
    }

    typealias Reply = (part: String, status: Int, headers: [(String, String)], body: String)

    final class Wire: Sendable {
        let seen = Mutex<[Seen]>([])
        let answers: Mutex<[Reply]>

        init(_ answers: [Reply]) {
            self.answers = Mutex(answers)
        }

        var client: Google.YouTube.Client {
            let http = HTTP.Client { [self] request throws(HTTP.Client.Error) in
                let address = request.target.reference ?? ""
                let header = { (name: String) in request.headers.first { $0.name.description.lowercased() == name }?.value.description }
                let body = String(decoding: (request.content ?? []).map(\.bitPattern), as: UTF8.self)
                seen.withLock { $0.append(Seen(method: "\(request.method)", address: address, bearer: header("authorization"), range: header("content-range"), body: body)) }
                let answer = answers.withLock { answers -> Reply? in
                    guard let index = answers.firstIndex(where: { address.contains($0.part) }) else { return nil }
                    return answers.remove(at: index)
                }
                guard let answer else { throw .unreachable }
                return IETF.RFC.`9110`.Message.Response(
                    status: .init(answer.status),
                    headers: .init(answer.headers.map { IETF.RFC.`9110`.Field(name: .init(unchecked: $0.0), value: .init(unchecked: $0.1)) }),
                    content: answer.body.utf8.map { Byte($0) }
                )
            }
            return Google.YouTube.Client(client: http, credential: .init(id: "client id", secret: "invented"))
        }
    }

    static let video = #"{"id":"abc","status":{"uploadStatus":"uploaded","privacyStatus":"private"}}"#

    @Test
    func `the consent address asks for a refresh token and carries the state`() {
        let address = Wire([]).client.consent(state: "s 1", redirect: "https://site.example/back")
        #expect(address.hasPrefix("https://accounts.google.com/o/oauth2/v2/auth?client_id=client%20id&redirect_uri=https%3A%2F%2Fsite.example%2Fback&response_type=code"))
        #expect(address.contains("access_type=offline&prompt=consent"))
        #expect(address.hasSuffix("state=s%201"))
    }

    @Test
    func `a refresh token gives an access token`() async throws {
        let wire = Wire([("token", 200, [], #"{"access_token":"access","expires_in":3599}"#)])
        let tokens = try await wire.client.tokens(refresh: "kept")
        #expect(tokens == .init(access: "access", refresh: nil))
        #expect(wire.seen.withLock { $0.first?.body } == "grant_type=refresh_token&refresh_token=kept&client_id=client%20id&client_secret=invented")
    }

    @Test
    func `a refused token says Google's own words`() async throws {
        let wire = Wire([("token", 400, [], #"{"error":"invalid_grant","error_description":"Token has been expired or revoked."}"#)])
        await #expect(throws: Google.YouTube.Client.Error.refused(status: 400, reason: "invalid_grant: Token has been expired or revoked.")) {
            try await wire.client.tokens(refresh: "kept")
        }
    }

    @Test
    func `an upload starts private, goes in parts and ends with the video`() async throws {
        let wire = Wire([
            ("uploadType=resumable", 200, [("Location", "https://upload.example/session")], ""),
            ("upload.example", 308, [("Range", "bytes=0-2")], ""),
            ("upload.example", 201, [], Self.video),
        ])
        let client = wire.client
        let upload = try await client.start(.init(title: "T", description: "D"), size: 5, access: "access")
        #expect(upload == .init(address: "https://upload.example/session", size: 5))
        #expect(try await client.send([1, 2, 3].map { Byte($0 as UInt8) }, at: 0, of: upload) == .received(3))
        #expect(try await client.send([4, 5].map { Byte($0 as UInt8) }, at: 3, of: upload) == .done(.init(id: "abc", upload: "uploaded", privacy: "private")))
        let seen = wire.seen.withLock { $0 }
        #expect(seen[0].body.contains(#""privacyStatus":"private""#))
        #expect(seen[0].bearer == "Bearer access")
        #expect(seen.map(\.range) == [nil, "bytes 0-2/5", "bytes 3-4/5"])
    }

    @Test
    func `an upload that received nothing says so`() async throws {
        let wire = Wire([("upload.example", 308, [], "")])
        #expect(try await wire.client.progress(of: .init(address: "https://upload.example/session", size: 5)) == .received(0))
        #expect(wire.seen.withLock { $0.first?.range } == "bytes */5")
    }

    @Test
    func `a video is found by its id, and one that is gone is nil`() async throws {
        let wire = Wire([("videos?part=status&id=abc", 200, [], #"{"items":[\#(Self.video)]}"#), ("videos?part=status&id=gone", 200, [], #"{"items":[]}"#)])
        #expect(try await wire.client.video("abc", access: "access")?.privacy == "private")
        #expect(try await wire.client.video("gone", access: "access") == nil)
    }

    @Test
    func `publish makes the video public`() async throws {
        let wire = Wire([("videos?part=status", 200, [], #"{"id":"abc","status":{"uploadStatus":"processed","privacyStatus":"public"}}"#)])
        let video = try await wire.client.publish("abc", access: "access")
        #expect(video.privacy == "public")
        #expect(video.address == "https://youtu.be/abc")
        #expect(wire.seen.withLock { $0.first?.body.contains(#""privacyStatus":"public""#) } == true)
    }

    @Test
    func `the account's channel is read`() async throws {
        let wire = Wire([("channels?part=snippet&mine=true", 200, [], #"{"items":[{"id":"UC1","snippet":{"title":"Lantern"}}]}"#)])
        #expect(try await wire.client.channel(access: "access") == .init(id: "UC1", title: "Lantern"))
    }
}

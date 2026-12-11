import Byte
public import HTTP
public import HTTP_Client
import IETF_RFC_8259
import IETF_RFC_9110

extension Google.YouTube {
    // UNFROZEN: a client that gains operations and settings.
    public struct Client: Sendable {
        public let client: HTTP.Client
        public let credential: Credential

        public init(client: HTTP.Client, credential: Credential) {
            self.client = client
            self.credential = credential
        }
    }
}

extension Google.YouTube.Client {
    public static let consent = "https://accounts.google.com/o/oauth2/v2/auth"
    public static let token = "https://oauth2.googleapis.com/token"
    public static let api = "https://www.googleapis.com/youtube/v3"
    public static let uploads = "https://www.googleapis.com/upload/youtube/v3/videos"
    public static let scope = "https://www.googleapis.com/auth/youtube.force-ssl"
    public static let step = 262_144
}

extension Google.YouTube.Client {
    public func channel(access: String) async throws(Error) -> Google.YouTube.Channel? {
        let answer = try accepted(try await answer(.get, Self.api + "/channels?part=snippet&mine=true", bearer: access))
        guard let item = try Self.members(answer.bytes)["items"]?.array?.first else { return nil }
        guard let id = item["id"]?.string else { throw .unreadable("id") }
        return Google.YouTube.Channel(id: id, title: item["snippet"]?["title"]?.string ?? id)
    }
}

extension Google.YouTube.Client {
    public func consent(state: String, redirect: String) -> String {
        Self.consent + "?"
            + Self.form([
                ("client_id", credential.id), ("redirect_uri", redirect), ("response_type", "code"), ("scope", Self.scope),
                ("access_type", "offline"), ("prompt", "consent"), ("include_granted_scopes", "false"), ("state", state),
            ])
    }

    public func tokens(code: String, redirect: String) async throws(Error) -> Tokens {
        try await tokens([("grant_type", "authorization_code"), ("code", code), ("redirect_uri", redirect)])
    }

    public func tokens(refresh: String) async throws(Error) -> Tokens {
        try await tokens([("grant_type", "refresh_token"), ("refresh_token", refresh)])
    }

    func tokens(_ fields: [(String, String)]) async throws(Error) -> Tokens {
        let body = Self.form(fields + [("client_id", credential.id), ("client_secret", credential.secret)])
        let answer = try accepted(
            try await answer(.post, Self.token, headers: [("Content-Type", "application/x-www-form-urlencoded")], content: body.utf8.map { Byte($0) })
        )
        let members = try Self.members(answer.bytes)
        guard let access = members["access_token"]?.string else { throw .unreadable("access_token") }
        return Tokens(access: access, refresh: members["refresh_token"]?.string)
    }
}

extension Google.YouTube.Client {
    public func video(_ id: String, access: String) async throws(Error) -> Google.YouTube.Video? {
        let answer = try accepted(try await answer(.get, Self.api + "/videos?part=status&id=" + Self.escaped(id), bearer: access))
        guard let item = try Self.members(answer.bytes)["items"]?.array?.first else { return nil }
        return try Self.video(item)
    }

    public func publish(_ id: String, access: String) async throws(Error) -> Google.YouTube.Video {
        let body = IETF.RFC.`8259`.Encode.encode(
            .object(
                .init([
                    ("id", .string(id)),
                    ("status", .object(.init([("privacyStatus", .string("public")), ("selfDeclaredMadeForKids", .bool(false)), ("embeddable", .bool(true))]))),
                ])
            )
        )
        let answer = try accepted(
            try await answer(
                .put,
                Self.api + "/videos?part=status",
                bearer: access,
                headers: [("Content-Type", "application/json; charset=UTF-8")],
                content: body.map { Byte($0) }
            )
        )
        guard let value = try? IETF.RFC.`8259`.Decode.parse(answer.bytes.map(Byte.init(bitPattern:))) else { throw .unreadable("") }
        return try Self.video(value)
    }

    static func video(_ item: IETF.RFC.`8259`.Value) throws(Error) -> Google.YouTube.Video {
        guard let id = item["id"]?.string else { throw .unreadable("id") }
        let status = item["status"]
        return Google.YouTube.Video(
            id: id,
            upload: status?["uploadStatus"]?.string ?? "",
            privacy: status?["privacyStatus"]?.string ?? "",
            reason: status?["rejectionReason"]?.string ?? status?["failureReason"]?.string
        )
    }
}

import Byte
import IETF_RFC_8259
import IETF_RFC_9110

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
                    ("status", .object(.init([("privacyStatus", .string("public")), ("selfDeclaredMadeForKids", .bool(false))]))),
                ])
            )
        )
        let answer = try accepted(
            try await answer(
                .put, Self.api + "/videos?part=status", bearer: access, headers: [("Content-Type", "application/json; charset=UTF-8")],
                content: body.map { Byte($0) })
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

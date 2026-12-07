import IETF_RFC_8259
import IETF_RFC_9110

extension Google.YouTube.Client {
    public func channel(access: String) async throws(Error) -> Google.YouTube.Channel? {
        let answer = try accepted(try await answer(.get, Self.api + "/channels?part=snippet&mine=true", bearer: access))
        guard let item = try Self.members(answer.bytes)["items"]?.array?.first else { return nil }
        guard let id = item["id"]?.string else { throw .unreadable("id") }
        return Google.YouTube.Channel(id: id, title: item["snippet"]?["title"]?.string ?? id)
    }
}

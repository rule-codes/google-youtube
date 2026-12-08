import IETF_RFC_3339
import IETF_RFC_8259

extension Google.YouTube.Comment {
    /// One page of a video's comment threads: each thread's top comment, then its replies, without empty comments.
    @frozen
    public struct Page: Sendable, Hashable {
        public let comments: [Google.YouTube.Comment]
        /// The token that asks for the next page; nil on the last page.
        public let next: String?

        public init(comments: [Google.YouTube.Comment], next: String?) {
            self.comments = comments
            self.next = next
        }
    }
}

extension Google.YouTube.Comment.Page {
    /// The address of one page of `video`'s comment threads, most relevant first, read with an API key.
    public static func address(of video: String, key: String, after next: String? = nil) -> String {
        Google.YouTube.Client.api + "/commentThreads?"
            + Google.YouTube.Client.form(
                [
                    ("part", "snippet,replies"), ("videoId", video), ("maxResults", "100"), ("order", "relevance"),
                    ("textFormat", "plainText"), ("key", key),
                ] + (next.map { [("pageToken", $0)] } ?? [])
            )
    }

    /// A page as the Data API writes it.
    public init(_ bytes: [UInt8]) throws(Google.YouTube.Client.Error) {
        let members = try Google.YouTube.Client.members(bytes)
        guard let threads = members["items"]?.array else { throw .unreadable("items") }
        var comments: [Google.YouTube.Comment] = []
        for thread in threads {
            let owner = thread["snippet"]?["channelId"]?.string
            guard let top = thread["snippet"]?["topLevelComment"] else { throw .unreadable("topLevelComment") }
            for item in [top] + Swift.Array(thread["replies"]?["comments"]?.array ?? []) {
                if let comment = try Self.comment(item, owner: owner) { comments.append(comment) }
            }
        }
        self.init(comments: comments, next: members["nextPageToken"]?.string)
    }

    static func comment(_ item: IETF.RFC.`8259`.Value, owner: String?) throws(Google.YouTube.Client.Error) -> Google.YouTube.Comment? {
        guard let id = item["id"]?.string else { throw .unreadable("id") }
        let snippet = item["snippet"]
        guard let text = snippet?["textOriginal"]?.string, !text.isEmpty else { return nil }
        let author = snippet?["authorChannelId"]?["value"]?.string
        return Google.YouTube.Comment(
            id: id,
            parent: snippet?["parentId"]?.string,
            author: snippet?["authorDisplayName"]?.string ?? "",
            text: text,
            published: snippet?["publishedAt"]?.string.flatMap(Self.published),
            likes: snippet?["likeCount"]?.number?.int.flatMap { $0 < 0 ? nil : UInt($0) },
            channel: owner != nil && author == owner ? .owner : .other
        )
    }

    static func published(_ text: String) -> IETF.RFC.`3339`.DateTime? {
        do throws(IETF.RFC.`3339`.DateTime.Error) {
            return try IETF.RFC.`3339`.DateTime(text)
        } catch {
            return nil
        }
    }
}

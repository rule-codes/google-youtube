import Google_YouTube
import IETF_RFC_3339
import IETF_RFC_3986
import Testing

@Suite
struct `Google.YouTube.Comment Tests` {
    static let page = Swift.Array(
        #"""
        {"items":[{"snippet":{"channelId":"owner","topLevelComment":{"id":"a","snippet":{
          "textOriginal":"Nice","authorDisplayName":"Sam","authorChannelId":{"value":"sam"},"likeCount":2,"publishedAt":"2026-11-03T10:00:00Z"}}},
          "replies":{"comments":[{"id":"a.b","snippet":{"textOriginal":"Thanks","authorDisplayName":"Owner","authorChannelId":{"value":"owner"},"parentId":"a"}},
            {"id":"a.c","snippet":{"textOriginal":""}}]}}],"nextPageToken":"more"}
        """#.utf8
    )

    @Test(arguments: [
        ("https://www.youtube.com/watch?v=abc&t=3", "abc"),
        ("https://youtu.be/abc?si=x", "abc"),
        ("https://www.youtube.com/shorts/abc", "abc"),
    ])
    func `a video's id is found in each form of its address`(address: String, id: String) throws {
        #expect(Google.YouTube.Video.id(in: try IETF.RFC.`3986`.URI(address)) == id)
    }

    @Test
    func `another site has no video`() throws {
        #expect(Google.YouTube.Video.id(in: try IETF.RFC.`3986`.URI("https://example.com/watch?v=abc")) == nil)
    }

    @Test
    func `a page's address names the video, the key and the next page`() {
        let address = Google.YouTube.Comment.Page.address(of: "abc", key: "k", after: "more")
        #expect(address.hasPrefix("https://www.googleapis.com/youtube/v3/commentThreads?part=snippet%2Creplies&videoId=abc"))
        #expect(address.contains("key=k"))
        #expect(address.hasSuffix("pageToken=more"))
    }

    @Test
    func `a page flattens to its comments and replies, leaving out empty ones`() throws {
        let page = try Google.YouTube.Comment.Page(Self.page)
        #expect(page.next == "more")
        #expect(page.comments.map(\.id) == ["a", "a.b"])
        #expect(page.comments[0].channel == .other)
        #expect(page.comments[0].likes == 2)
        #expect(page.comments[0].published == (try IETF.RFC.`3339`.DateTime("2026-11-03T10:00:00Z")))
        #expect(page.comments[1].channel == .owner)
        #expect(page.comments[1].parent == "a")
    }
}

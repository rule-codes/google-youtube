public import IETF_RFC_3339

extension Google.YouTube {
    /// One comment or reply on a video, as the Data API's comment threads give it.
    @frozen
    public struct Comment: Sendable, Hashable {
        public let id: String
        /// The comment this one replies to; nil for a thread's top comment.
        public let parent: String?
        public let author: String
        public let text: String
        public let published: IETF.RFC.`3339`.DateTime?
        public let likes: UInt?
        public let channel: Channel

        public init(
            id: String,
            parent: String?,
            author: String,
            text: String,
            published: IETF.RFC.`3339`.DateTime?,
            likes: UInt?,
            channel: Channel
        ) {
            self.id = id
            self.parent = parent
            self.author = author
            self.text = text
            self.published = published
            self.likes = likes
            self.channel = channel
        }
    }
}

extension Google.YouTube {
    // UNFROZEN: a Data API record; more of its fields may be read.
    public struct Video: Sendable, Hashable {
        public let id: String
        public let upload: String
        public let privacy: String
        public let reason: String?

        public init(id: String, upload: String, privacy: String, reason: String? = nil) {
            self.id = id
            self.upload = upload
            self.privacy = privacy
            self.reason = reason
        }
    }
}

extension Google.YouTube.Video {
    public var address: String { "https://youtu.be/" + id }
}

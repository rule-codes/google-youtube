extension Google.YouTube {
    // UNFROZEN: a Data API record; more of its fields may be read.
    public struct Channel: Sendable, Hashable {
        public let id: String
        public let title: String

        public init(id: String, title: String) {
            self.id = id
            self.title = title
        }
    }
}

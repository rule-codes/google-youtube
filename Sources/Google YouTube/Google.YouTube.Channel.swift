extension Google.YouTube {
    @frozen
    public struct Channel: Sendable, Hashable {
        public let id: String
        public let title: String

        public init(id: String, title: String) {
            self.id = id
            self.title = title
        }
    }
}

extension Google.YouTube.Client {
    @frozen
    public struct Tokens: Sendable, Hashable {
        public let access: String
        public let refresh: String?

        public init(access: String, refresh: String? = nil) {
            self.access = access
            self.refresh = refresh
        }
    }
}

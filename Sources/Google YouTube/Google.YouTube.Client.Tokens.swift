extension Google.YouTube.Client {
    // UNFROZEN: an OAuth token answer that may gain fields, such as an expiry.
    public struct Tokens: Sendable, Hashable {
        public let access: String
        public let refresh: String?

        public init(access: String, refresh: String? = nil) {
            self.access = access
            self.refresh = refresh
        }
    }
}

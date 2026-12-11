extension Google.YouTube.Client {
    @frozen
    public struct Upload: Sendable, Hashable {
        public let address: String
        public let size: Int

        public init(address: String, size: Int) {
            self.address = address
            self.size = size
        }
    }
}

extension Google.YouTube.Client.Upload {
    // UNFROZEN: the states of an upload may grow.
    public enum Progress: Sendable, Hashable {
        case received(Int)
        case done(Google.YouTube.Video)
    }
}

extension Google.YouTube.Comment {
    /// Whether a comment was written by the channel that owns the video.
    @frozen
    public enum Channel: Sendable, Hashable {
        case owner
        case other
    }
}

public import HTTP
public import HTTP_Client

extension Google.YouTube.Client {
    // UNFROZEN: errors gain cases as the client grows.
    public enum Error: Swift.Error, Sendable, Equatable {
        case unreachable(HTTP.Client.Error)
        case refused(status: Int, reason: String)
        case unreadable(String)
    }
}

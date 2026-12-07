public import HTTP
public import HTTP_Client

extension Google.YouTube.Client {
    @frozen
    public enum Error: Swift.Error, Sendable, Equatable {
        case unreachable(HTTP.Client.Error)
        case refused(status: Int, reason: String)
        case unreadable(String)
    }
}

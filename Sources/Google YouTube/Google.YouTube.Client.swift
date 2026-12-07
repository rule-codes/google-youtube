public import HTTP
public import HTTP_Client

extension Google.YouTube {
    @frozen
    public struct Client: Sendable {
        public let client: HTTP.Client
        public let credential: Credential

        public init(client: HTTP.Client, credential: Credential) {
            self.client = client
            self.credential = credential
        }
    }
}

extension Google.YouTube.Client {
    public static let consent = "https://accounts.google.com/o/oauth2/v2/auth"
    public static let token = "https://oauth2.googleapis.com/token"
    public static let api = "https://www.googleapis.com/youtube/v3"
    public static let uploads = "https://www.googleapis.com/upload/youtube/v3/videos"
    public static let scope = "https://www.googleapis.com/auth/youtube.force-ssl"
    public static let step = 262_144
}

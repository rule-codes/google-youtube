import Byte
import IETF_RFC_8259
import IETF_RFC_9110

extension Google.YouTube.Client {
    public func consent(state: String, redirect: String) -> String {
        Self.consent + "?"
            + Self.form([
                ("client_id", credential.id), ("redirect_uri", redirect), ("response_type", "code"), ("scope", Self.scope),
                ("access_type", "offline"), ("prompt", "consent"), ("include_granted_scopes", "false"), ("state", state),
            ])
    }

    public func tokens(code: String, redirect: String) async throws(Error) -> Tokens {
        try await tokens([("grant_type", "authorization_code"), ("code", code), ("redirect_uri", redirect)])
    }

    public func tokens(refresh: String) async throws(Error) -> Tokens {
        try await tokens([("grant_type", "refresh_token"), ("refresh_token", refresh)])
    }

    func tokens(_ fields: [(String, String)]) async throws(Error) -> Tokens {
        let body = Self.form(fields + [("client_id", credential.id), ("client_secret", credential.secret)])
        let answer = try accepted(
            try await answer(.post, Self.token, headers: [("Content-Type", "application/x-www-form-urlencoded")], content: body.utf8.map { Byte($0) })
        )
        let members = try Self.members(answer.bytes)
        guard let access = members["access_token"]?.string else { throw .unreadable("access_token") }
        return Tokens(access: access, refresh: members["refresh_token"]?.string)
    }
}

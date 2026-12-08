public import IETF_RFC_3986

extension Google.YouTube.Video {
    /// The id of the video an address shows: `youtu.be/<id>`, `youtube.com/watch?v=<id>`, `/shorts/<id>` or
    /// `/live/<id>`; nil for any other address.
    public static func id(in address: IETF.RFC.`3986`.URI) -> String? {
        guard var host = address.host?.registeredNameValue?.lowercased() else { return nil }
        if host.hasPrefix("www.") { host.removeFirst(4) }
        let parts = (address.path?.segments ?? []).filter { !$0.isEmpty }
        switch host {
        case "youtu.be":
            return parts.first
        case "youtube.com", "m.youtube.com":
            if parts.first == "shorts" || parts.first == "live" { return parts.dropFirst().first }
            return address.query?.first(for: "v")
        default:
            return nil
        }
    }
}

import IETF_RFC_8259

extension Google.YouTube.Video {
    // UNFROZEN: the upload details may gain fields, such as tags.
    public struct Details: Sendable, Hashable {
        public let title: String
        public let description: String
        public let category: String
        public let language: String?

        public init(title: String, description: String, category: String = "27", language: String? = nil) {
            self.title = title
            self.description = description
            self.category = category
            self.language = language
        }
    }
}

extension Google.YouTube.Video.Details {
    func bytes(privacy: String) -> [UInt8] {
        var snippet: [(key: String, value: IETF.RFC.`8259`.Value)] = [
            ("title", .string(title)), ("description", .string(description)), ("categoryId", .string(category)),
        ]
        if let language {
            snippet.append(("defaultLanguage", .string(language)))
            snippet.append(("defaultAudioLanguage", .string(language)))
        }
        return IETF.RFC.`8259`.Encode.encode(
            .object(
                .init([
                    ("snippet", .object(.init(snippet))),
                    ("status", .object(.init([("privacyStatus", .string(privacy)), ("selfDeclaredMadeForKids", .bool(false)), ("embeddable", .bool(true))]))),
                ])
            )
        )
    }
}

import Byte
import HTTP
import HTTP_Client
import IETF_RFC_3986
import IETF_RFC_8259
import IETF_RFC_9110

extension Google.YouTube.Client {
    struct Answer {
        let status: Int
        let headers: [(name: String, value: String)]
        let bytes: [UInt8]

        func header(_ name: String) -> String? {
            headers.first { $0.name == name }?.value
        }
    }

    func answer(
        _ method: IETF.RFC.`9110`.Method,
        _ address: String,
        bearer: String? = nil,
        headers extra: [(String, String)] = [],
        content: [Byte]? = nil
    ) async throws(Error) -> Answer {
        var fields = [("Accept", "application/json")] + extra
        if let bearer { fields.append(("Authorization", "Bearer " + bearer)) }
        let request = IETF.RFC.`9110`.Message.Request(
            method: method,
            target: .resource(IETF.RFC.`3986`.URI(unchecked: address)),
            headers: .init(fields.map { IETF.RFC.`9110`.Field(name: .init(unchecked: $0.0), value: .init(unchecked: $0.1)) }),
            content: content
        )
        let response: IETF.RFC.`9110`.Message.Response<[Byte]>
        do throws(HTTP.Client.Error) {
            response = try await client.send(request)
        } catch {
            throw .unreachable(error)
        }
        return Answer(
            status: Int(response.status.code),
            headers: response.headers.map { (name: $0.name.description.lowercased(), value: $0.value.description) },
            bytes: (response.content ?? []).map(\.bitPattern)
        )
    }

    func accepted(_ answer: Answer) throws(Error) -> Answer {
        guard (200..<300).contains(answer.status) else { throw .refused(status: answer.status, reason: Self.reason(answer.bytes)) }
        return answer
    }

    static func members(_ bytes: [UInt8], _ name: String = "") throws(Error) -> IETF.RFC.`8259`.Object {
        guard let value = try? IETF.RFC.`8259`.Decode.parse(bytes.map(Byte.init(bitPattern:))), let object = value.object else {
            throw .unreadable(name)
        }
        return object
    }

    static func reason(_ bytes: [UInt8]) -> String {
        guard let object = try? members(bytes), let error = object["error"] else { return "" }
        if let text = error.string {
            return [text, object["error_description"]?.string].compactMap { $0 }.joined(separator: ": ")
        }
        let reason = error["errors"]?.array?.first?["reason"]?.string
        return [reason, error["message"]?.string].compactMap { $0 }.joined(separator: ": ")
    }

    static func escaped(_ text: String) -> String {
        var result = ""
        for byte in text.utf8 {
            switch byte {
            case UInt8(ascii: "a")...UInt8(ascii: "z"), UInt8(ascii: "A")...UInt8(ascii: "Z"), UInt8(ascii: "0")...UInt8(ascii: "9"),
                UInt8(ascii: "-"), UInt8(ascii: "."), UInt8(ascii: "_"), UInt8(ascii: "~"):
                result.unicodeScalars.append(Unicode.Scalar(byte))
            default:
                let digits = Array("0123456789ABCDEF".unicodeScalars)
                result.unicodeScalars.append("%")
                result.unicodeScalars.append(digits[Int(byte >> 4)])
                result.unicodeScalars.append(digits[Int(byte & 15)])
            }
        }
        return result
    }

    static func form(_ fields: [(String, String)]) -> String {
        fields.map { escaped($0.0) + "=" + escaped($0.1) }.joined(separator: "&")
    }
}

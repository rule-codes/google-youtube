public import Byte
import IETF_RFC_8259
import IETF_RFC_9110

extension Google.YouTube.Client {
    public func start(_ details: Google.YouTube.Video.Details, size: Int, type: String = "video/mp4", access: String) async throws(Error) -> Upload {
        let answer = try accepted(
            try await answer(
                .post,
                Self.uploads + "?uploadType=resumable&part=snippet,status",
                bearer: access,
                headers: [
                    ("Content-Type", "application/json; charset=UTF-8"), ("X-Upload-Content-Length", "\(size)"), ("X-Upload-Content-Type", type),
                ],
                content: details.bytes(privacy: "private").map { Byte($0) }
            )
        )
        guard let address = answer.header("location") else { throw .unreadable("location") }
        return Upload(address: address, size: size)
    }

    public func send(_ bytes: [Byte], at offset: Int, of upload: Upload) async throws(Error) -> Upload.Progress {
        try await progress(
            try await answer(
                .put,
                upload.address,
                headers: [("Content-Type", "video/*"), ("Content-Range", "bytes \(offset)-\(offset + bytes.count - 1)/\(upload.size)")],
                content: bytes
            )
        )
    }

    public func progress(of upload: Upload) async throws(Error) -> Upload.Progress {
        try await progress(try await answer(.put, upload.address, headers: [("Content-Range", "bytes */\(upload.size)")], content: []))
    }

    func progress(_ answer: Answer) async throws(Error) -> Upload.Progress {
        if answer.status == 308 {
            guard let range = answer.header("range") else { return .received(0) }
            guard let last = range.split(separator: "-").last.flatMap({ Int($0) }) else { throw .unreadable("range") }
            return .received(last + 1)
        }
        let done = try accepted(answer)
        guard let value = try? IETF.RFC.`8259`.Decode.parse(done.bytes.map(Byte.init(bitPattern:))) else { throw .unreadable("") }
        return .done(try Self.video(value))
    }
}

# google-youtube

Use this package when a program works with YouTube's Data API. For a channel's owner, `Google.YouTube.Client` builds the address where the owner gives consent, exchanges the code for tokens, uploads a file in parts, and makes the video public; it goes out on an `HTTP.Client` you give it and keeps nothing between calls. For anyone with an API key, `Google.YouTube.Comment.Page` gives the address of one page of a video's comments and reads the page the API answers, so the program fetches and stores pages with its own transport.

## Laws

- `consent(state:redirect:)` asks for offline access with the consent prompt, so Google answers the code's exchange with a refresh token.
- `tokens(code:redirect:)` and `tokens(refresh:)` ask Google's token endpoint with the client's id and secret in the body.
- `start(_:size:type:access:)` opens a resumable upload of a private video. `send(_:at:of:)` sends one part; every part but the last is a multiple of `step` bytes. Its answer is the count of bytes YouTube holds, or the video once the last byte is in. `progress(of:)` asks the same without sending.
- `video(_:access:)` gives nil only when YouTube lists no video with that id.
- `publish(_:access:)` sets the video's privacy to public and says it is not made for kids.
- An answer outside 2xx is `Error.refused` with the status and Google's own reason when it gave one.
- `Google.YouTube.Video.id(in:)` reads the video's id from `youtu.be/<id>`, `youtube.com/watch?v=<id>`, `/shorts/<id>` and `/live/<id>`, with or without `www.` or `m.`; any other address gives nil.
- `Comment.Page.address(of:key:after:)` asks for 100 threads, most relevant first, as plain text; `after` is the previous page's `next`.
- `Comment.Page(_:)` lists each thread's top comment, then its replies, and leaves out a comment without text. A comment's `channel` is `.owner` when its author is the channel that owns the video. A `publishedAt` that is no RFC 3339 time gives a nil `published`.

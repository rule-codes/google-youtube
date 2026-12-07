# google-youtube

Use this package when a program uploads a video to YouTube by itself. It builds the address where the channel's owner gives consent, exchanges the code for tokens, uploads a file in parts, and makes the video public. It goes out on an `HTTP.Client` you give it and keeps nothing between calls.

## Laws

- `consent(state:redirect:)` asks for offline access with the consent prompt, so Google answers the code's exchange with a refresh token.
- `tokens(code:redirect:)` and `tokens(refresh:)` ask Google's token endpoint with the client's id and secret in the body.
- `start(_:size:type:access:)` opens a resumable upload of a private video. `send(_:at:of:)` sends one part; every part but the last is a multiple of `step` bytes. Its answer is the count of bytes YouTube holds, or the video once the last byte is in. `progress(of:)` asks the same without sending.
- `video(_:access:)` gives nil only when YouTube lists no video with that id.
- `publish(_:access:)` sets the video's privacy to public and says it is not made for kids.
- An answer outside 2xx is `Error.refused` with the status and Google's own reason when it gave one.

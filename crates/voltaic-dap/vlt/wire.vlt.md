# Framed messages

A Debug Adapter Protocol message is a JSON object behind a `Content-Length` header and
a blank line, the framing the Language Server Protocol also uses. This module reads one
message and writes one message, and knows nothing about what a message means. Every
failure is a `String` naming what could not be read or written, because
[`serve`](serve.vlt.md) reports it to the person who ran `voltaic dap`.

```voltaic
import std.io.{BufRead, Write}

import serde_json.Value
```

`read_message` reads header lines until the blank line that ends them, keeping the
length, then reads exactly that many bytes and parses them. `Ok None` is the stream
closing cleanly between two messages, which is how a session ends. Headers other than
`Content-Length` are skipped.

```voltaic
pub read_message : &mut dyn BufRead -> Result (Option Value) String
read_message input =
  length : Option usize = None
  closed = false
  loop
    mut line = String.new!
    count    = (input.read_line (&mut line)).map_err (e -> format "cannot read a message header: {e}")
    trimmed  = line.trim_end!
    | count == 0                                          =
      closed = true
      break
    | trimmed.is_empty! and length.is_some!               =
      break
    | trimmed.strip_prefix "Content-Length:" is Some rest =
      parsed : Result usize _ = rest.trim!.parse!
      size = parsed.map_err (_ -> format "the header `{trimmed}` does not give a length")
      length = Some size
  | closed              = Ok None
  | length is Some size =
    body : Vec u8 = (std.iter.repeat_n 0 size).collect!
    ((input.read_exact (&mut body)).map_err (e -> format "cannot read a message body of {size} bytes: {e}"))?
    parsed : Result Value _ = serde_json.from_slice $ &body
    value = parsed.map_err (e -> format "a message body is not JSON: {e}")
    Ok $ Some value
  | _                   = Err $ "a message arrived with no Content-Length header".to_string!
```

`write_message` frames a value the same way and flushes, so a message is never left
in a buffer while the other side waits for it.

```voltaic
pub write_message : &mut dyn Write -> &Value -> Result () String
write_message output message =
  text   = message.to_string!
  size   = text.len!
  framed = format "Content-Length: {size}\r\n\r\n{text}"
  ((output.write_all framed.as_bytes!).map_err (e -> format "cannot write a message: {e}"))?
  (output.flush!.map_err (e -> format "cannot flush a message: {e}"))?
  Ok ()
```

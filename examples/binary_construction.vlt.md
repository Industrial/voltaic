# Building bytes from fields

`<<…>>` in an expression builds bytes from fields, the inverse of a binary pattern. The
fields pack as a pattern reads them: grouped into runs whose widths add up to whole bytes,
each run big-endian, so a field may cross a byte boundary. With no tail the result is a
fixed array, `[u8; N]`; a last element with no width is the tail, whose bytes are
appended, and the result is a `Vec u8`.

A literal too wide for its field is refused where it is written. A computed value is
masked to its width: `ihl` below is `0x15`, and only its low four bits, `5`, reach the
header.

```voltaic
header : u8 -> u16 -> u16 -> [u8; 8]
header ihl total fragment = <<4:4, ihl:4, 0:8, total:16, 0x1C46:16, 2:3, fragment:13>>

framed : u8 -> &[u8] -> Vec u8
framed kind payload = <<kind:8, (payload.len ()):24, payload>>
```

`show` reads the bytes back with a binary pattern of the same layout.

```voltaic
show : &[u8] -> ()
show bytes =
  | bytes is <<version:4, ihl:4, _:8, total:16, ..>> = println! \-> "version {version}, {ihl} words, {total} bytes"
  | _                                                = println! \-> "too short"
  | bytes is <<_:48, flags:3, fragment:13, ..>> = println! \-> "flags {flags}, fragment {fragment}"
  | _                                           = println! \-> "too short"
  ()

main : ()
main =
  built = header 0x15 84 0x1ABC
  println! \-> "{built | 02x?}"
  show $ &built
  frame = framed 7 $ &[0xde, 0xad, 0xbe, 0xef]
  println! \-> "{frame | 02x?}"
  | frame.as_slice () is <<kind:8, size:24, body @ ..>> = println! \-> "kind {kind}, {size} bytes: {body | 02x?}"
  | _                                                   = println! \-> "no frame"
  ()
```

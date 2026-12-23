# Little-endian fields

`length:16/le` reads or writes a field least significant byte first, as most x86 file
formats, USB descriptors and media containers store their integers.
[Doc 130](<../docs/130 - 132 - Little-Endian Binary Fields.md>) is the design.

Big-endian is the default, so `/be` is accepted and never required. A little-endian field
is whole bytes and starts on a byte boundary: it is its own run, read with
`from_le_bytes` over exactly its own bytes. A width that is not an integer's (24 bits
here) is padded at the high end. A little-endian literal is still a pattern:
`0x4D42:16/le` is the two byte literals `0x42, 0x4D`, in the order they sit in the file.

`show` matches the head of a BMP file, the magic `BM` and then little-endian sizes, and a
frame whose 24-bit length is little-endian and whose sequence number is big-endian.

```voltaic
show : &[u8] -> ()
show bytes =
  | bytes is <<0x4D42:16/le, size:32/le, _:32, offset:32/le, ..>> = println! \-> "BMP, {size} bytes, pixels at {offset}"
  | bytes is <<kind:8, length:24/le, sequence:16/be, ..>>         = println! \-> "frame {kind}, {length} bytes, sequence {sequence}"
  | _                                                             = println! \-> "too short"
```

The same layout, built: a construction packs a field as a pattern reads it.

```voltaic
bmp : u32 -> u32 -> [u8; 14]
bmp size offset = <<0x4D42:16/le, size:32/le, 0:32, offset:32/le>>

frame : u8 -> u32 -> u16 -> &[u8] -> Vec u8
frame kind length sequence body = <<kind:8, length:24/le, sequence:16/be, body>>

main : ()
main =
  head = bmp 70 54
  println! \-> "{head | 02x?}"
  show $ &head
  sent = frame 7 0x010203 0x0A0B $ &[0xff]
  println! \-> "{sent | 02x?}"
  show $ &sent
  show $ &[0x42]
  ()
```

# An unaligned little-endian field in a construction

A construction packs a little-endian field as a pattern reads it, so the same rule holds:
whole bytes, on a byte boundary.

```voltaic
packed : u8 -> u16 -> [u8; 2]
packed kind n = <<kind:4, n:12/le>>

main : ()
main =
  println! \-> "{(packed 1 2) | ?}"
  ()
```

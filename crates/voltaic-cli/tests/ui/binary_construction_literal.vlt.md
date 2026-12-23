# A literal too wide for its field

A literal field is checked where it is written. `300` needs nine bits, so it is refused in
an eight-bit field, where a computed value would be masked to its width instead.

```voltaic
header : u8 -> [u8; 2]
header kind = <<kind:8, 300:8>>

main : ()
main =
  println! \-> "{(header 1) | ?}"
  ()
```

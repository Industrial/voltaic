# An unaligned little-endian field in a pattern

A little-endian field is read with `from_le_bytes` over its own bytes, so it is whole
bytes and starts on a byte boundary. Twelve bits four bits into a byte have no
little-endian reading that is not a guess.

```voltaic
length : &[u8] -> u16
length bytes =
  | bytes is <<_:4, n:12/le, ..>> =
    n
  | _ =
    0

main : ()
main =
  println! \-> "{(length (&[0x45, 0x01]))}"
  ()
```

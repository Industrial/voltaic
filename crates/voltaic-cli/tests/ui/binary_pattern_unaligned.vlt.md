# An unaligned binary pattern

The fields of a binary pattern are read in runs of whole bytes. Four bits and three bits
end seven bits into the first byte, so the pattern is refused rather than guessing what
the eighth bit means.

```voltaic
version : &[u8] -> u8
version bytes =
  | bytes is <<v:4, ihl:3, ..>> =
    v + ihl
  | _ =
    0

main : ()
main =
  println! \-> "{(version (&[0x45]))}"
  ()
```

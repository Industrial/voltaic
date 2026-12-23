# An unaligned binary construction

A binary construction packs its fields in runs of whole bytes, as a binary pattern reads
them. Four bits and three bits end seven bits into the first byte, so the construction is
refused rather than padding the eighth bit.

```voltaic
header : u8 -> u8 -> [u8; 1]
header version ihl = <<version:4, ihl:3>>

main : ()
main =
  println! \-> "{(header 4 5) | ?}"
  ()
```

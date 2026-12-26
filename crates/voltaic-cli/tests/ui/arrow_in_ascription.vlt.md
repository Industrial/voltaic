# An arrow as a local binding's type

A parenthesised arrow is a function type in a parameter, a result, a field and inside
another type ([doc 141 §6.1](<../../../../docs/141 - Names, Records and Declarations.md#61-the-40-spelling>),
`run/arrow_positions.vlt.md`). A local binding's ascription is not yet one of those
positions in the window, so an arrow that is the whole of one is still `VLT0136`; the
pointer is written `Vec (u8 -> u8)`-style inside another type, or as `fn(u8) -> u8`.

```voltaic
bump : u8 -> u8
bump n = n + 1

main =
  f : (u8 -> u8) = bump
  print "{f 1}"
```

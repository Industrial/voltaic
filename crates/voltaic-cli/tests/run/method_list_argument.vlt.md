# method_list_argument

#638. A spaced list of two or more items after `recv.method` is the
method's argument, as it already was after a leading-dot method (#15 Q2).
It used to be read as an index and fail with `VLT0101` at the comma, on one
line and under a chain. One bracketed expression is still an index, so
`v [0]` below is `v[0]`.

```voltaic
main =
  s          = "  &*name"
  a          = s.trim!.trim_start_matches (['&', '*'])
  b          = s.trim!.trim_start_matches (['&', '*'])
  v : Vec u8 = Vec.new!
  v.extend ([1, 2, 3])
  first = v[0]
  print "{a} {b} {v | ?} {first}"
```

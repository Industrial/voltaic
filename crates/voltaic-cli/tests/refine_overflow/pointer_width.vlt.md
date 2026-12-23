# pointer_width

#626: `usize` has no fixed width (doc 134 §3.2 rule 4). Over 64 bits
`x << 8 >> 8` loses nothing under `n < 60000`; on a 16-bit target it does.

```voltaic
roundtrip : usize -> usize
roundtrip (x where (x << 8) >> 8 == x) = x

call : usize -> usize
call n =
  | n < 60000 = roundtrip n
  | _         = 0

main : ()
main =
  println! \-> "{(call 7)}"
  ()
```

# Bit operations over bit-vectors

A predicate with a bit operation or a `wrapping_` method is solved over bit-vectors at its
parameters' width. `pack` needs both nibbles to fit in four bits, which the guard in
`packed` states. `bump` needs `x + 1` not to wrap, and over eight bits `x < 255` says
exactly that.

```voltaic
pack : u8 -> u8 -> u8
pack (high where high & 0xF0 == 0) (low where low & 0xF0 == 0) = high << 4 | low

packed : u8 -> u8 -> u8
packed high low =
  | high & 0xF0 == 0 && low & 0xF0 == 0 = pack high low
  | _                                   = 0

bump : u8 -> u8
bump (x where x.wrapping_add 1 > x) = x + 1

next : u8 -> u8
next x =
  | x < 255 = bump x
  | _       = x

main : ()
main =
  println! \-> "{(packed 3 10)} {(next 41)} {(next 255)}"
  ()
```

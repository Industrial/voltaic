# Wrapping arithmetic at pointer width

A predicate with a `wrapping_` method on a `usize` is solved over bit-vectors at the
target's pointer width. `bump` needs `x.wrapping_add 1 > x`, that adding one does not
wrap, and the guard `x < 255` in `next` is enough to prove it.

```voltaic
bump : usize -> usize
bump (x where x.wrapping_add 1 > x) = x + 1

next : usize -> usize
next x =
  | x < 255 = bump x
  | _       = x

main : ()
main =
  println! \-> "{(next 41)} {(next 255)}"
  ()
```

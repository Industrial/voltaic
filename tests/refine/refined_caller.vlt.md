# A refined caller

A caller's own refinement is a hypothesis inside it, so the obligation moves to the
caller's callers.

```voltaic
head : &[i64] -> i64
head (xs where len > 0) = xs[0]

first : &[i64] -> i64
first (xs where len >= 1) = head xs

main : ()
main =
  ys = [3]
  println! \-> "{(first (&ys))}"
  ()
```

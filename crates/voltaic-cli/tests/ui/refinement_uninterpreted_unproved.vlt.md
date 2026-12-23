# An uninterpreted function the call does not establish

VLT0803: a function named in a predicate is never unfolded. `capacity ys` is 6, so `fill
ys 1` would hold at run time, but the solver knows only that `capacity` is a function, and
nothing here states its value.

```voltaic
capacity : &[i64] -> usize
capacity xs = xs.len () + 4

fill : &[i64] -> usize -> usize
fill xs (n where n <= capacity xs) = capacity xs - n

main : ()
main =
  ys = [1, 2]
  println! \-> "{(fill (&ys) 1)}"
  ()
```

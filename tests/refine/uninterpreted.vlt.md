# An uninterpreted function

A function named in a predicate is an uninterpreted symbol. The guard `n <= capacity xs`
is the hypothesis `fill` needs, so the subtraction in `fill` cannot underflow; the solver
never reads `capacity`'s body, only that the same function of the same argument is the
same number.

```voltaic
capacity : &[i64] -> usize
capacity xs = xs.len () + 4

fill : &[i64] -> usize -> usize
fill xs (n where n <= capacity xs) = capacity xs - n

grow : &[i64] -> usize -> usize
grow xs n =
  | n <= capacity xs = fill xs n
  | _                = 0

main : ()
main =
  ys = [1, 2]
  println! \-> "{(grow (&ys) 3)} {(grow (&ys) 9)}"
  ()
```

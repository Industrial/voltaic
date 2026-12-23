# An early return

An early return leaves the rest of the block knowing its condition failed.

```voltaic
head : &[i64] -> i64
head (xs where len > 0) = xs[0]

first_or_zero : &[i64] -> i64
first_or_zero xs =
  | xs.len () == 0 =
    return 0
  head xs

main : ()
main =
  ys = [7, 8]
  empty : [i64; 0] = []
  println! \-> "{(first_or_zero (&ys))} {(first_or_zero (&empty))}"
  ()
```

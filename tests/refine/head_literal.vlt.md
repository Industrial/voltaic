# The head of a literal

`head` on a known-non-empty literal compiles.

```voltaic
head : &[i64] -> i64
head (xs where len > 0) = xs[0]

main : ()
main =
  ys = [4, 5, 6]
  println! \-> "{(head (&ys))}"
  ()
```

# An unproved refinement

VLT0803: `head []` does not compile. The diagnostic names the call site and the predicate
it does not establish (doc 95 §3, target 2).

```voltaic
head : &[i64] -> i64
head (xs where xs.len > 0) = xs[0]

main : ()
main =
  empty : [i64; 0] = []
  first = head (&empty)
  println! \-> "{first}"
  ()
```

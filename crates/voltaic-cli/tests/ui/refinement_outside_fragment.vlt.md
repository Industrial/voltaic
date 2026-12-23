# A predicate outside the decidable fragment

VLT0801: a predicate outside the decidable fragment is refused before any solver runs,
naming the subterm and the rule (doc 95 §3, target 4).

```voltaic
get : &[i64] -> usize -> usize -> i64
get xs i (j where i * j < xs.len) = xs[i * j]

main : ()
main =
  ()
```

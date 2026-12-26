# assign_pattern

#511, run (doc 140 §5.1). A tuple of names in an inner scope, every one of them bound
outside, is a destructuring assignment, `(low, high) = (high, low);`, legal Rust since 1.59.
At the same depth the same pattern binds new names.

```voltaic
main =
  low  = 7
  high = 2
  | low > high =
    (low, high) = (high, low)
  (a, b) = (low, high)
  print "{low} {high} {a} {b}"
```

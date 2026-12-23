# requires_weakened

#155: a precondition that loses a conjunct asks less of every caller, so
it is not breaking. `requires_weakened.before` is the version with `i > 0`.

```voltaic
pub get : &[i64] -> usize -> i64
get xs (i where i < xs.len) = xs[i]
```

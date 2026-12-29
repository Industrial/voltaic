# requires_weakened

#155: a precondition that loses a conjunct asks less of every caller, so
it is not breaking. The recorded interface in `before/` is that of the version with `i > 0`.

```voltaic
pub get : &[i64] -> usize -> i64
get xs (i where i < xs.len) = xs[i]
```

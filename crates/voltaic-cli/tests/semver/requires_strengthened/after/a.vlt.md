# requires_strengthened

#155: a precondition that grows a conjunct asks more of every caller, so
it is breaking. The recorded interface in `before/` is that of the version without `i > 0`.

```voltaic
pub get : &[i64] -> usize -> i64
get xs (i where i < xs.len and i > 0) = xs[i]
```

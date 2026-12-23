# sub

`prior` calls `get` with `i - 1` after proving only `i < xs.len ()`. For an unsigned `i` of `0` the subtraction underflows, so the obligation is refused.

```voltaic
get : &[u8] -> usize -> u8
get (xs where i < len) i = xs[i]

prior : &[u8] -> usize -> u8
prior xs i =
  | i < xs.len () = get xs $ i - 1
  | _             = 0
```

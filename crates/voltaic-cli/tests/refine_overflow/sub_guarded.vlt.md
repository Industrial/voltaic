# sub_guarded

The guarded form of `sub.vlt.md`: the row adds `i > 0`, so `i - 1` cannot underflow and the call to `get` is discharged.

```voltaic
get : &[u8] -> usize -> u8
get (xs where i < len) i = xs[i]

prior : &[u8] -> usize -> u8
prior xs i =
  | i > 0 && i < xs.len () = get xs $ i - 1
  | _                      = 0
```

# add_guarded

The guarded form of `add.vlt.md`: the row's condition is `i < xs.len () && i + 1 < xs.len ()`, whose first conjunct rules out overflow, so the call to `get` is discharged.

```voltaic
get : &[u8] -> usize -> u8
get (xs where i < len) i = xs[i]

next : &[u8] -> usize -> u8
next xs i =
  | i < xs.len () && i + 1 < xs.len () = get xs $ i + 1
  | _                                  = 0
```

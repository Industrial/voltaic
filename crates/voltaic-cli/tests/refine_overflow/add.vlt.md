# add

`get` requires `i < len`. `next` calls it with `i + 1` after proving only that `i + 1 < xs.len ()`: the sum might overflow `usize`, so the obligation is not discharged by arithmetic that wraps.

```voltaic
get : &[u8] -> usize -> u8
get (xs where i < len) i = xs[i]

next : &[u8] -> usize -> u8
next xs i =
  | i + 1 < xs.len () = get xs i
  | _                 = 0
```

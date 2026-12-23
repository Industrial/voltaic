# proved_own

`after` requires `i + 1 < xs.len`. `third` proves `xs.len () > 3` and calls it with `2`, so the obligation and the one inside `after` are discharged.

```voltaic
get : &[u8] -> usize -> u8
get (xs where i < len) i = xs[i]

after : &[u8] -> usize -> u8
after xs (i where i + 1 < xs.len) = get xs i

third : &[u8] -> u8
third xs =
  | xs.len () > 3 = after xs 2
  | _             = 0
```

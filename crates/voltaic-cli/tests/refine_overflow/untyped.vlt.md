# untyped

`stepped` bumps a counter with `at += 1` and then tests `at + 1 < 100` before calling `limit`. The counter's type is not written, and the overflow check still has to find one.

```voltaic
get : &[u8] -> usize -> u8
get (xs where i < len) i = xs[i]

limit : usize -> usize
limit (n where n < 100) = n

stepped : usize -> usize
stepped start =
  mut at = start
  at += 1
  | at + 1 < 100 = limit at
  | _            = 0
```

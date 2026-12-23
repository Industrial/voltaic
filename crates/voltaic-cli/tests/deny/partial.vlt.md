# partial

Functions that may not finish: `countdown` recurses on `n - 1`, which is not structural, `spins` loops on a counter, and `caller` carries `diverge` from `countdown`. The deny test checks that the gate refuses them and names the call.

```voltaic
countdown : u64 -> u64
countdown n =
  | n == 0 = 0
  | _      = countdown $ n - 1

spins : u64 -> u64
spins n =
  mut i = 0
  loop
    | i == n =
      break
    i += 1
  i

caller : u64 -> u64
caller n = countdown n
```

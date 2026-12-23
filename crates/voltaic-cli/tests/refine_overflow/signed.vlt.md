# signed

A signed refinement: `positive` requires `n > 0`, and `bump` calls it with `n + 1` after `n > 0`, which can overflow an `i32`.

```voltaic
positive : i32 -> i32
positive (n where n > 0) = n

bump : i32 -> i32
bump n =
  | n > 0 = positive $ n + 1
  | _     = 1
```

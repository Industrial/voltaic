# A ladder with a row that falls through

The second row does not exit, so the rest of the body runs after it too and cannot move
under a `| _ =` row.

```voltaic
bumped : u32 -> u32
bumped n =
  m = n
  | n == 0 =
    return 1
  | n == 1 =
    m += 10
  m + 1
```

# A chained equality

`==` and `!=` do not chain. Only `<`/`<=` or `>`/`>=` run together.

```voltaic
same : u32 -> u32 -> u32 -> bool
same a b c = a == b == c
```

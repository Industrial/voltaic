# graded

`graded` is a two-row ladder returning `1` or `0`; `voltaic explain` reports how each row's literal was typed.

```voltaic
graded : u64 -> u64
graded n =
  | n > 9 = 1
  | _     = 0
```

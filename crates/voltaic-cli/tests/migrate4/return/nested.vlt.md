# A `return` nested in a row that more of the body follows

The inner ladder is not the last statement of its row, and the outer row falls through, so
neither ladder is in tail position (doc 141's shape C).

```voltaic
graded : u32 -> u32
graded n =
  out = 0
  | n > 10 =
    | n > 20 =
      return 2
    out = 1
  out + n
```

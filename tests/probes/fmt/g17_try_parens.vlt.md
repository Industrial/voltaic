# Parentheses around a `?` through the formatter

`voltaic fmt` must keep the parentheses in `((x)?).m ()`.

```voltaic
-- leaf: v9
-- gap: G17
pub lengths : Option String -> Option usize
lengths x =
  n = x? .len ()
  Some n
```

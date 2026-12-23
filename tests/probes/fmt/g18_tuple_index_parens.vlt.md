# Parentheses around a tuple index through the formatter

`voltaic fmt` must keep the parentheses in `(t.0).0`.

```voltaic
-- leaf: v9
-- gap: G18
pub inner : ((u32, u32), u32) -> u32
inner t = t.0.0
```

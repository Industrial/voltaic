# A lambda over the unit pattern

A lambda whose parameter is the unit pattern, `\() -> e`.

```voltaic
-- leaf: v9
-- gap: G20
pub ones : Vec () -> Vec u32
ones xs = (xs.into_iter ().map (\() -> 1)).collect ()
```

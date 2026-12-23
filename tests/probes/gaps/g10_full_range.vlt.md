# `..` as an argument

`..` as an argument.

```voltaic
-- leaf: v9
-- gap: G10
pub drain_all : Vec u32 -> Vec u32
drain_all v =
  mut w = v
  (w.drain (..)).collect ()
```

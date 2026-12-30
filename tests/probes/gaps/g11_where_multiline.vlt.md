# `where` after a multi-line body

`where` after a multi-line body.

```voltaic
-- leaf: v9
-- gap: G11
pub ratio : u64 -> u64 -> Option u64
ratio num den =
  | den == 0 = None
  | _        = Some scaled
  where
    scaled = num * 100 / den
```

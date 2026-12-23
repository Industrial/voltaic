# A public associated const with a doc

An associated const in an inherent instance keeps `pub` and its doc.

```voltaic
-- leaf: v9
-- gap: G25
pub data Limits
  pub max u32
```

The default ceiling.

```voltaic
pub const CEILING Limits : u32 = 10
```

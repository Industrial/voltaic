# Struct update with `...base`

Struct update through doc 03 §9.1's `...base` spread.

```voltaic
-- leaf: v9
-- gap: G10
pub data P
  pub x u32
  pub y u32

pub moved : P -> P
moved p = P {
  x = 1,
  ...p
}
```

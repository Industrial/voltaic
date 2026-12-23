# A ranged integer

Ranged integers. `Percent` is a `#[repr(transparent)]` newtype over `u8`, a literal
becomes one in a `const` block, and `get` reads the field, so this compiles to the same IR
as the same arithmetic on two `u8`s.

```voltaic
data Percent = 0..=100

mix : Percent -> u32
mix p =
  half : Percent = 50
  u32::from (p.get ()) + u32::from (half.get ())
```

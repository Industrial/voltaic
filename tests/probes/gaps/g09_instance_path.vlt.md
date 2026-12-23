# An instance of a trait named by path

An instance of a trait named by path.

```voltaic
-- leaf: v9
-- gap: G9
data Pt
  x u32

instance std::fmt::Display Pt
  fmt : &Self -> &mut std::fmt::Formatter<'_> -> std::fmt::Result
  fmt it f = write! \-> f \-> "pt"
```

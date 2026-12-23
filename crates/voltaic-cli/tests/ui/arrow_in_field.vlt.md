# An arrow in a field type

An arrow type is written only as a parameter's type. In a field Rust has no spelling for
it, so `VLT0136` refuses it.

```voltaic
data Holder
  run (u8 -> u8)
```

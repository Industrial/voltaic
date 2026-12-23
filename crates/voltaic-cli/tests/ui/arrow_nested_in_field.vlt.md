# A nested arrow in a field type

An arrow nested inside a type argument of a field, `Option (u8 -> u8)`, has no Rust
spelling: `VLT0136`.

```voltaic
data Holder
  run (Option (u8 -> u8))
```

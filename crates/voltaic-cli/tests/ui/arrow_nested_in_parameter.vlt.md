# A nested arrow in a parameter type

An arrow nested inside a parameter's type argument, `Vec (u8 -> u8)`, has no Rust
spelling: `VLT0136`.

```voltaic
apply_all : Vec (u8 -> u8) -> u8 -> u8
apply_all fs x = x
```

# A public data after the derive

The export-attribute shape again, with `pub data R` after the derive. `inner_attribute_derive.rs` checks that visibility does not change how the parser reads what follows the attribute.

```voltaic
@!voltaic::export pyo3 module = m

@derive Debug
pub data R u8
```

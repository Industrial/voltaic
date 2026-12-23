# An export attribute, a blank line, a derive

An inner `@!voltaic::export` attribute, a blank line, then `@derive Debug` on `data P`. `inner_attribute_derive.rs` checks that the parser reads the `data` declaration after them instead of reporting `VLT0103`.

```voltaic
@!voltaic::export pyo3 module = m

@derive Debug
data P u8
```

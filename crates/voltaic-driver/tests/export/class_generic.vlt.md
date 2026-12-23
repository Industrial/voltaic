# An exported generic class

`Pair` is generic, so it has no concrete type to give Python. `export.rs` checks the refusal `VLT0906` ([doc 119](<../../../../docs/119 - 121 - Python Bindings.md>)).

```voltaic
@!voltaic::export pyo3 module = shapes

@voltaic::export pyo3
pub data Pair
  left  t
  right t
```

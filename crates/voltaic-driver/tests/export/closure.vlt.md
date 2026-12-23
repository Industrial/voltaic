# An exported function that takes a function

`apply` takes `i64 -> i64`. `export.rs` checks the refusal `VLT0903`, which says it is a function ([doc 119](<../../../../docs/119 - 121 - Python Bindings.md>)).

```voltaic
@!voltaic::export pyo3 module = scorer

@voltaic::export pyo3
pub apply : (i64 -> i64) -> i64
apply f = f 1_i64
```

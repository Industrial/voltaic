# An exported function that is not public

`score` has no `pub`. `export.rs` checks the refusal `VLT0905`, "must be `pub`" ([doc 119](<../../../../docs/119 - 121 - Python Bindings.md>)).

```voltaic
@!voltaic::export pyo3 module = scorer

@voltaic::export pyo3
score : u32 -> u32
score n = n
```

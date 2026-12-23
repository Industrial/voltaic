# An export with no module

`score` is exported but the file never names the python module. `export.rs` checks the refusal ([doc 119](<../../../../docs/119 - 121 - Python Bindings.md>)).

```voltaic
@voltaic::export pyo3
pub score : u32 -> u32
score n = n
```

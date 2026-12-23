# A module that names the python module

`other` declares the python module, which is only allowed in the crate's root file. `export.rs` checks the refusal `VLT0905` ([doc 119](<../../../../../docs/119 - 121 - Python Bindings.md>)).

```voltaic
@!voltaic::export pyo3 module = other

@voltaic::export pyo3
pub score : u32 -> u32
score n = n
```

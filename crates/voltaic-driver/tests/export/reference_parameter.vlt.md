# An exported function with a reference parameter

`total` takes `&Vec i64`. `export.rs` checks the refusal that names the parameter `hits` ([doc 119](<../../../../docs/119 - 121 - Python Bindings.md>)).

```voltaic
@!voltaic::export pyo3 module = scorer

@voltaic::export pyo3
pub total : &Vec i64 -> i64
total hits = 0_i64
```

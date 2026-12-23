# An exported function over an unexported type

`shift` takes a `Point` that is not exported. `export.rs` checks the refusal `VLT0903` for the parameter `p` ([doc 119](<../../../../docs/119 - 121 - Python Bindings.md>)).

```voltaic
@!voltaic::export pyo3 module = scorer

data Point
  x f64
  y f64

@voltaic::export pyo3
pub shift : Point -> f64
shift p = p.x
```

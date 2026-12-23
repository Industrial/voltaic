# An exporting module

A `Point` class and a `norm` function exported to Python from a module other than the root. `export_across.rs` checks they reach the glue through the sidecar ([doc 119](<../../../../../docs/119 - 121 - Python Bindings.md>)).

```voltaic
@derive Debug Clone
@voltaic::export pyo3
pub data Point
  x f64
  y f64

@voltaic::export pyo3
pub norm : Point -> f64
norm p = p.x * p.x + p.y * p.y
```

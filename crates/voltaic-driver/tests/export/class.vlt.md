# An exported class and a result

A `Point` class with an error type `Fault` beside it. `export.rs` checks that the glue comes out as exact text ([doc 119](<../../../../docs/119 - 121 - Python Bindings.md>)).

```voltaic
@!voltaic::export pyo3 module = shapes

data Fault
  message String

@derive Debug Clone
@voltaic::export pyo3
pub data Point
  x f64
  y f64

@voltaic::export pyo3
pub shift : Point -> f64 -> Point
shift p by = Point {
  x = p.x + by,
  y = p.y,
}

@voltaic::export pyo3
pub halve : f64 -> Result f64 Fault
halve x = Ok $ x / 2.0
```

# The Python smoke fixture

One function, one class and one raised error, exported with `@voltaic::export pyo3`, then
built and imported from real Python by `scripts/python-smoke.sh`. [Doc
119](<../../docs/119 - 121 - Python Bindings.md>) is the design.

```voltaic
@!voltaic::export pyo3 module = smoke

@voltaic::export pyo3
pub add : i64 -> i64 -> i64
add a b = a + b

@derive Debug Clone
@voltaic::export pyo3
pub data Point
  x f64
  y f64

@voltaic::export pyo3
pub norm : Point -> f64
norm p = p.x * p.x + p.y * p.y

@voltaic::export pyo3
pub checked : i64 -> Result i64 pyo3::PyErr
checked n =
  | n < 0 = Err $ pyo3::exceptions::PyValueError::new_err "negative"
  | _     = Ok n
```

# A generic class exported to Python

A generic `data` cannot be exported as a Python class, since a Python class has no type to
give its parameter: `VLT0906`.

```voltaic
@!voltaic::export pyo3 module = shapes

@voltaic::export pyo3
pub data Pair
  left  t
  right t
```

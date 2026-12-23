# A private function exported to Python

A function exported to Python must be `pub`, because the generated module is a child of
the one it is declared in: `VLT0905`.

```voltaic
@!voltaic::export pyo3 module = scorer

@voltaic::export pyo3
score : u32 -> u32
score n = n
```

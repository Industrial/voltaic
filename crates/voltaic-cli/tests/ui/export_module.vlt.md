# A Python export with no module name

A crate that exports to Python must name its module with `@!voltaic::export pyo3 module =
name`. This one never does: `VLT0904`.

```voltaic
@voltaic::export pyo3
pub score : u32 -> u32
score n = n
```

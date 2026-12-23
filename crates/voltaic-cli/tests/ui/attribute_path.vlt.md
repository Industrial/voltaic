# A malformed attribute path

An attribute path broken by a stray character does not parse as an attribute, and the
declaration under it is reported as it then reads.

```voltaic
@voltaic:8export pyo3
pub data P
  x i32
```

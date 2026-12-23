# A parameter type Python cannot take

A parameter of type `&Vec i64` cannot be taken from Python, which passes no references of
that kind: `VLT0903`.

```voltaic
@!voltaic::export pyo3 module = scorer

@voltaic::export pyo3
pub total : &Vec i64 -> i64
total hits = 0_i64
```

# A borrowed error exported to Python

An exported function's error becomes a raised exception, and a borrowed `&str` cannot be
named as one: `VLT0907`.

```voltaic
@!voltaic::export pyo3 module = scorer

@voltaic::export pyo3
pub parse : &str -> Result i64 &str
parse text = Ok 1_i64
```

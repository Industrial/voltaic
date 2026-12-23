# scorer

A scorer exported to Python: signed and unsigned functions, and the
composite types a Python caller can pass.

```voltaic
@!voltaic::export pyo3 module = scorer

data Point
  x f64
  y f64

norm : f64 -> f64 -> f64
norm a b = a * a + b * b

@voltaic::export pyo3
pub score : f64 -> Vec i64 -> Option String
score weight hits =
  | hits.is_empty () = None
  | _                = Some $ format! \-> "{weight}"

@voltaic::export pyo3
pub label : &str -> (i64, bool) -> String
label name pair = name.to_string ()

@voltaic::export pyo3
pub hypot a = norm a a

@voltaic::export pyo3
pub answer : ()
answer = ()
```

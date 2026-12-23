# A result inside another type

`parse` returns `Option (Result i64 Fault)`. `export.rs` checks the refusal `VLT0903`, which says the result is nested ([doc 119](<../../../../docs/119 - 121 - Python Bindings.md>)).

```voltaic
@!voltaic::export pyo3 module = scorer

data Fault
  message String

@voltaic::export pyo3
pub parse : &str -> Option (Result i64 Fault)
parse text = None
```

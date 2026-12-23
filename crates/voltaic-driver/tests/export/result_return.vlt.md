# A result with a str error

`parse` returns `Result i64 &str`. `export.rs` checks the refusal `VLT0907` ([doc 119](<../../../../docs/119 - 121 - Python Bindings.md>)).

```voltaic
@!voltaic::export pyo3 module = scorer

@voltaic::export pyo3
pub parse : &str -> Result i64 &str
parse text = Ok 1_i64
```

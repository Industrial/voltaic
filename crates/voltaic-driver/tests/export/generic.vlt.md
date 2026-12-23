# An exported polymorphic function

`first` takes a `Vec t`. `export.rs` checks the refusal `VLT0903` for the parameter `items` ([doc 119](<../../../../docs/119 - 121 - Python Bindings.md>)).

```voltaic
@!voltaic::export pyo3 module = scorer

@voltaic::export pyo3
pub first : Vec t -> Option t
first items = None
```

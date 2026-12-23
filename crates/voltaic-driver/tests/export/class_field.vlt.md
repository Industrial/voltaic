# An exported class with a field Python cannot hold

`Shape` has an `edges` field of type `&[u8]`. `export.rs` checks the refusal that names the field ([doc 119](<../../../../docs/119 - 121 - Python Bindings.md>)).

```voltaic
@!voltaic::export pyo3 module = shapes

@voltaic::export pyo3
pub data Shape
  name  String
  edges &[u8]
```

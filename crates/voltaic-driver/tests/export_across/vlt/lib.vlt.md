# A crate root that exports

The root declares the python module `across` and the module `shapes`, and exports `double`. `export_across.rs` compiles it with its sibling and checks the glue names what `shapes` exports ([doc 119](<../../../../../docs/119 - 121 - Python Bindings.md>)).

```voltaic
@!voltaic::export pyo3 module = across

module shapes

@voltaic::export pyo3
pub double : i64 -> i64
double n = n * 2
```

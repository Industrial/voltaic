# lib

The `shapes` crate of the REPL project: `area` halves the product of its sides, using `units::double`.

```voltaic
pub area : i32 -> i32 -> i32
area w h = units::double (w * h) / 2
```

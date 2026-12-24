# Labels on a tuple constructor

A label names a field, and a tuple constructor's fields have no names
([doc 141 §2.1](<../../../../docs/141 - Names, Records and Declarations.md#21-the-40-spelling>)),
so `Meters value: 3.0` is `VLT0146`. It is built by position, `Meters 3.0`.

```voltaic
data Meters = Meters f64

main =
  m = Meters value: 3.0
  print "{m.0}"
```

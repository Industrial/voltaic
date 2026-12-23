# from_join

#45: a `?` that raises a dependency's error into a dependency's error type.
`probe::classify` fails with `probe::Shape`. probe implements
`From<Shape> for ProbeError`, so `checked` is fine; `Refused` has no `From`
at all, and both types belong to probe, so this crate cannot add one either.

```voltaic
import probe::{ProbeError, Refused}

checked : u8 -> Result u8 ProbeError
checked n =
  m = (probe::classify n)?
  Ok m

refused : u8 -> Result u8 Refused
refused n =
  m = (probe::classify n)?
  Ok m
```

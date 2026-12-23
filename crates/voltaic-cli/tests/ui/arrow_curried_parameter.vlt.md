# An arrow inside a curried parameter

A parameter whose type is a curried arrow, `u8 -> u8 -> u8`, has no Rust spelling, so it
is refused with `VLT0136`.

```voltaic
fold_with : (u8 -> u8 -> u8) -> u8
fold_with f = 1
```

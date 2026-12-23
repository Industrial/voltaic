# Typed

A program for `macros.rs`, which solves it with Lattice and checks the case its name gives: typed. The test concerns how Lattice types a macro's arguments.

```voltaic
module typed

scaled : i32 -> i32
scaled n = n * 2

formatted n =
  m = scaled n
  format! \-> "n is {m}"

joined n =
  _ = scaled n
  concat! \-> "a" \-> "b"

spelled n =
  _ = scaled n
  stringify! \-> n

listed n = vec! \-> scaled n \-> 2
```

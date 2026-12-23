# Wrapped data mixed rejected

A program for `kinds.rs`, which solves it with Lattice and checks the case its name gives: wrapped data mixed rejected. The test concerns the first-order fragment of higher-kinded classes ([doc 103](<../../../../docs/103 - 105 - Specialised Classes.md>)).

```voltaic
data Mixed
  first  (f u8)
  second f

data Twice
  first  (f u8)
  second (f u8 u8)
```

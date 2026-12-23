# Wrapped data accepted

A program for `kinds.rs`, which solves it with Lattice and checks the case its name gives: wrapped data accepted. The test concerns the first-order fragment of higher-kinded classes ([doc 103](<../../../../docs/103 - 105 - Specialised Classes.md>)).

```voltaic
data User
  name  (f String)
  email (f String)
  age   u8
```

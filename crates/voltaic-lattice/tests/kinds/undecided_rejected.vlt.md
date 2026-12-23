# Undecided rejected

A program for `kinds.rs`, which solves it with Lattice and checks the case its name gives: undecided rejected. The test concerns the first-order fragment of higher-kinded classes ([doc 103](<../../../../docs/103 - 105 - Specialised Classes.md>)).

```voltaic
class Shape p
  single : a -> p a
  double : a -> c -> p a c
```

# Beyond rejected

A program for `kinds.rs`, which solves it with Lattice and checks the case its name gives: beyond rejected. The test concerns the first-order fragment of higher-kinded classes ([doc 103](<../../../../docs/103 - 105 - Specialised Classes.md>)).

```voltaic
class Trifunctor p
  trimap : (a -> b) -> p a a a -> p b b b
```

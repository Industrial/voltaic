# Arity two misapplied

A program for `kinds.rs`, which solves it with Lattice and checks the case its name gives: arity two misapplied. The test concerns the first-order fragment of higher-kinded classes ([doc 103](<../../../../docs/103 - 105 - Specialised Classes.md>)).

```voltaic
class Bifunctor p
  bimap : (a -> b) -> (c -> d) -> p a c -> p b d

kept : Bifunctor p => p a -> u8
kept _x = 0
```

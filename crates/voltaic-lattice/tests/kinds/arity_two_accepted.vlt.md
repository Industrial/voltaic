# Arity two accepted

A program for `kinds.rs`, which solves it with Lattice and checks the case its name gives: arity two accepted. The test concerns the first-order fragment of higher-kinded classes ([doc 103](<../../../../docs/103 - 105 - Specialised Classes.md>)).

```voltaic
class Bifunctor p
  bimap : (a -> b) -> (c -> d) -> p a c -> p b d

swapped : Bifunctor p => p u8 char -> p char u8
swapped x = bimap (\n -> char::from n) (\c -> c as u8) x
```

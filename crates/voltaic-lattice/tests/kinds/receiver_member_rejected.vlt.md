# Receiver member rejected

A program for `kinds.rs`, which solves it with Lattice and checks the case its name gives: receiver member rejected. The test concerns the first-order fragment of higher-kinded classes ([doc 103](<../../../../docs/103 - 105 - Specialised Classes.md>)).

```voltaic
class Container m
  wrap : a -> m a
  peek : &Self -> m u8
```

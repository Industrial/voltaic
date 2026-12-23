# Bare rejected

A program for `kinds.rs`, which solves it with Lattice and checks the case its name gives: bare rejected. The test concerns the first-order fragment of higher-kinded classes ([doc 103](<../../../../docs/103 - 105 - Specialised Classes.md>)).

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

unwrapped : Monad m => m -> m u8
unwrapped held = held
```

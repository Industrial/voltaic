# Impl fn once

A program for `kinds.rs`, which solves it with Lattice and checks the case its name gives: impl fn once. The test concerns the first-order fragment of higher-kinded classes ([doc 103](<../../../../docs/103 - 105 - Specialised Classes.md>)).

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

then : Monad m => m a -> (impl FnOnce (a -> m b)) -> m b
then ma next = bind ma next
```

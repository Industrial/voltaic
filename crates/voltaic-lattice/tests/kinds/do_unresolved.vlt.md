# Do unresolved

A program for `kinds.rs`, which solves it with Lattice and checks the case its name gives: do unresolved. The test concerns the first-order fragment of higher-kinded classes ([doc 103](<../../../../docs/103 - 105 - Specialised Classes.md>)).

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

both : Monad m => m a -> m b -> m (a, b)
both ma mb = do
  a <- ma
  b <- mb
  pure (a, b)

loose xs = do
  a <- xs.first ()
  pure a

vague x y = both x y
```

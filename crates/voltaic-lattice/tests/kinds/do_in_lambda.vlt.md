# Do in lambda

A program for `kinds.rs`, which solves it with Lattice and checks the case its name gives: do in lambda. The test concerns the first-order fragment of higher-kinded classes ([doc 103](<../../../../docs/103 - 105 - Specialised Classes.md>)).

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

summed : Option u8 -> Vec (Option u8) -> Vec (Option u8)
summed y xs =
  add = \x -> do
    a <- x
    b <- y
    Some $ a + b
  (xs.into_iter ().map add).collect ()
```

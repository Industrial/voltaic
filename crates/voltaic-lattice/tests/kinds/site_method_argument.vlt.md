# Site method argument

A program for `kinds.rs`, which solves it with Lattice and checks the case its name gives: site method argument. The test concerns the first-order fragment of higher-kinded classes ([doc 103](<../../../../docs/103 - 105 - Specialised Classes.md>)).

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

both : Monad m => m a -> m b -> m (a, b)
both ma mb = do
  a <- ma
  b <- mb
  pure (a, b)

either : Option u8 -> Option char -> Option (u8, char) -> Option (u8, char)
either x y fallback = fallback.or (~both x y)
```

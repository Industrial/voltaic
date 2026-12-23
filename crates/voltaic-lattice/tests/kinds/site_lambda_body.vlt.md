# Site lambda body

A program for `kinds.rs`, which solves it with Lattice and checks the case its name gives: site lambda body. The test concerns the first-order fragment of higher-kinded classes ([doc 103](<../../../../docs/103 - 105 - Specialised Classes.md>)).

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

paired : Vec (Option u8) -> Option char -> Vec (Option (u8, char))
paired xs y = (xs.into_iter ().map (\x -> both x y)).collect ()
```

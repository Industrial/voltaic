# Site binding value

A program for `kinds.rs`, which solves it with Lattice and checks the case its name gives: site binding value. The test concerns the first-order fragment of higher-kinded classes ([doc 103](<../../../../docs/103 - 105 - Specialised Classes.md>)).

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

present : Option u8 -> Option char -> bool
present x y =
  pair  = both x y
  again = both pair pair
  again.is_some ()
```

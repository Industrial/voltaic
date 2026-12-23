# Call site result

A program for `kinds.rs`, which solves it with Lattice and checks the case its name gives: call site result. The test concerns the first-order fragment of higher-kinded classes ([doc 103](<../../../../docs/103 - 105 - Specialised Classes.md>)).

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad (Result e)
  pure a = Ok a

  bind m f = f m?

both : Monad m => m a -> m b -> m (a, b)
both ma mb = do
  a <- ma
  b <- mb
  pure (a, b)

parsed : Result u8 String -> Result char String -> Result (u8, char) String
parsed x y = both x y

opened : Result u8 std::io::Error -> Result u8 std::io::Error -> Result (u8, u8) std::io::Error
opened x y = both x y
```

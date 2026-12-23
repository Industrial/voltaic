# error_type

A real contradiction through a copy still warns: the arguments fix the
copy's `E` to `String`, and the ascription says `u8`.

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

wrong : Result u8 String -> Result char String -> Result (u8, char) u8
wrong x y = both x y
```

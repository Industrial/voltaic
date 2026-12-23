# instance_argument_clash

Doc 103 §3.3: the copy at `Result a` would keep the instance's `a` as a
generic beside `both`'s own `a`, and milestone 1 renames neither.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad (Result a)
  pure x = Ok x

  bind m f = f m?

both : Monad m => m a -> m b -> m (a, b)
both ma mb = do
  x <- ma
  y <- mb
  pure (x, y)

parsed : Result u8 String -> Result char String -> Result (u8, char) String
parsed x y = both x y
```

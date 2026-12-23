# missing_pure

Doc 103 §4.3: `pure` is inlined from the instance, and this instance writes
none, so the copy of `both` at `Option` has nothing to put in its last row.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  bind m f = f m?

both : Monad m => m a -> m b -> m (a, b)
both ma mb = do
  x <- ma
  y <- mb
  pure (x, y)

paired : Option (u8, u8)
paired = both (Some 1) $ Some 2
```

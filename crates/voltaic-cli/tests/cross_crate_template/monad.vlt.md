# monad

Doc 103 §6.6: a higher-kinded class, its instance and a template in crate
`monads`, published in this file's `.vlt.sig`. Another crate copies the
template from that sidecar, never from this file.

```voltaic
pub class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

pub both : Monad m => m a -> m b -> m (a, b)
both ma mb = do
  a <- ma
  b <- mb
  pure (a, b)
```

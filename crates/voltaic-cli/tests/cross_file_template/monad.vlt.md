# monad

Doc 103 §6.6: a higher-kinded class, its instance and a template, published
in this file's `.vlt.sig` and copied by the files that import the template.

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

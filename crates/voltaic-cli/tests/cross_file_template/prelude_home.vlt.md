# prelude_home

Industrial/voltaic#850: a template over the prelude's `Monad`. This file
declares no class, so what it publishes in its `.vlt.sig` is the prelude's
class and instances beside the template, and a file that imports the
template copies it as if the class were written here.

```voltaic
pub both : Monad m => m a -> m b -> m (a, b)
both ma mb = do
  a <- ma
  b <- mb
  pure (a, b)
```

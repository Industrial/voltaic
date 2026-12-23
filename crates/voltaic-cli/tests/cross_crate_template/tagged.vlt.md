# tagged

The home of `tagged`, a template that calls `tag`, a helper beside it that
is not published with it. Its sidecar records that, because the crate that
imports it sees only the sidecar.

```voltaic
pub class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

tag : u8 -> u8
tag n = n + 1

pub tagged : Monad m => m u8 -> m u8
tagged ma = do
  a <- ma
  pure $ tag a
```

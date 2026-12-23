# A pure that uses its argument twice

`pure a = Some (a, a)`. `lowering.rs` checks the refusal `VLT0131`, which counts the two uses.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some (a, a)

  bind m f = f m?
```

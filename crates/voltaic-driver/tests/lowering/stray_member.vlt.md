# An instance with an unknown member

The class declares `fmap` as well as `pure` and `bind`. `lowering.rs` checks the refusal `VLT0131`, which says `fmap` is not `bind` or `pure`.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b
  fmap : (a -> b) -> m a -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

  fmap f m = m.map f
```

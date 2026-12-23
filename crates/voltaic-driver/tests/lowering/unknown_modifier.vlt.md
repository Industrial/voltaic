# A closure modifier that is not repeated

`@voltaic::lowering closure sideways`. `lowering.rs` checks the refusal `VLT0131`.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering closure sideways
instance Monad Option
  pure a = Some a

  bind m f = m.and_then f
```

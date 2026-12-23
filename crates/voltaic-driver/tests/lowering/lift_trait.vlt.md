# A lift on a future instance

`statement lift` on a `Future` instance, whose `pure` is already a future. `lowering.rs` checks the refusal `VLT0131`.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement lift = std::future::ready
instance Monad Future
  pure a = std::future::ready a

  bind m f = f m.await
```

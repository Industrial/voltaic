# A lift with no path

`@voltaic::lowering statement lift` names no function. `lowering.rs` checks the refusal `VLT0131`.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement lift
instance Monad Task
  pure a = Task::from_future $ core::future::ready a

  bind m f = f m.await
```

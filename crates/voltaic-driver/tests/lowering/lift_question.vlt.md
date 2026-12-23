# A lift whose bind is not awaited

A `statement lift` instance for `Task` whose `bind` does not await. `lowering.rs` checks the refusal `VLT0131`.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement lift = Task::from_future
instance Monad Task
  pure a = Task::from_future $ core::future::ready a

  bind m f = f m?
```

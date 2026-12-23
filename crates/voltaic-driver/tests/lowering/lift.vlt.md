# A lift with its path

`statement lift = Task::from_future` on a `Monad Task` instance. `lowering.rs` checks it is read with the path kept exactly as written.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement lift = Task::from_future
instance Monad Task
  pure a = Task::from_future $ core::future::ready a

  bind m f = f m.await
```

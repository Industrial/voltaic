# A parameter form with no access

`@voltaic::lowering parameter` without saying how the state is passed. `lowering.rs` checks the refusal `VLT0131`.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering parameter
instance Monad Option
  pure a = Some a

  bind m f = f m?
```

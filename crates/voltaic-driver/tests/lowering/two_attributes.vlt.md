# Two lowering attributes

Both `statement` and `closure` on one instance. `lowering.rs` checks the refusal `VLT0131` on the second.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
@voltaic::lowering closure
instance Monad Option
  pure a = Some a

  bind m f = f m?
```

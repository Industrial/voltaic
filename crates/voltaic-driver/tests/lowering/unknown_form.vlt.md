# An unknown lowering form

`@voltaic::lowering reader`. `lowering.rs` checks the refusal `VLT0131`, which says `reader` is not a lowering form.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering reader
instance Monad Option
  pure a = Some a

  bind m f = f m?
```

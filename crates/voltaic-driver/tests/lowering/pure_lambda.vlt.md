# A pure that is a lambda application

`pure a` is `(\x -> Some x) a`, which is not a plain expression. `lowering.rs` checks the refusal `VLT0131`.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = (\x -> Some x) a

  bind m f = f m?
```

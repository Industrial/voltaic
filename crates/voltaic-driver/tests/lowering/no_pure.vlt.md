# An instance with no pure

A \`Monad\` class and an instance for \`Option\` that defines `bind` only. `lowering.rs` checks that it is read: `pure` is optional.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering closure
instance Monad Option
  bind m f = m.and_then f
```

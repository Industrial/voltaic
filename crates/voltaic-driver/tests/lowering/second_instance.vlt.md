# Two instances for one constructor

A \`Monad\` class and an instance for \`Option\`, written twice. `lowering.rs` checks that the second is refused and the first read.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

@voltaic::lowering closure
instance Monad Option
  pure a = Some a

  bind m f = m.and_then f
```

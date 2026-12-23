# A higher-kinded instance

A `Monad` instance for `Option` with a lowering attribute. `settle_members.rs` checks what `settle_members` lends to a member of a `* -> *` class.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

@voltaic::lowering closure
instance Monad (Result e)
  pure a = Ok a

  bind m f = m.and_then f

@voltaic::lowering closure repeated
instance Monad Iterator
  pure a = std::iter::once a

  bind m f = m.flat_map f

@voltaic::lowering parameter mut
instance Monad (Counter s)
  pure a = a

  bind m f = f m

@voltaic::lowering parameter mut Result
instance Monad (Parse s e)
  pure a = Ok a

  bind m f = f m?
```

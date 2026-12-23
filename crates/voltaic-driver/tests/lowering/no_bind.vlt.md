# An instance with no bind

A \`Monad\` class and an instance for \`Option\` that defines `pure` only. `lowering.rs` checks the refusal `VLT0131`, which says it has no `bind`.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a
```

# commented_instance

Doc 103 §3.4: a higher-kinded class has no Rust counterpart, so it is
erased, and this comment moves to the next item that is emitted.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

-- Option binds with `?`, so its `do` rows become `let` statements.
@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

-- Result binds through `.and_then`, and keeps `e` as the copy's generic.
@voltaic::lowering closure
instance Monad (Result e)
  pure a = Ok a

  bind m f = m.and_then f

doubled : u32 -> u32
doubled n = n * 2

main : ()
main =
  println! \-> "{(doubled 21)}"
  ()
```

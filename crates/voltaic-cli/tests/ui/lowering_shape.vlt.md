# A `bind` that does not fit its lowering

`statement` lowering reads exactly `bind m f = f m?`, the one body whose meaning is `let x
= m?;`. This `bind` is the closure shape, `.and_then f m`, under a `statement` attribute:
the two disagree about how the bind is written, and milestone 1 refuses rather than
picking one.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a
  bind m f = .and_then f m

main : ()
main =
  println! \-> "unreachable"
  ()
```

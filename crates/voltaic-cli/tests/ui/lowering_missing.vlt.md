# An instance with no lowering

An instance of a higher-kinded class is a lowering oracle, and its
`#[voltaic::lowering(..)]` attribute picks how its bind is written in Rust — as `?`
statements or as a `.method` closure chain. This instance has no attribute, so nothing
says which, and `VLT0131` refuses it.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

instance Monad Option
  pure a = Some a
  bind m f = f m?

main : ()
main =
  println! \-> "unreachable"
  ()
```

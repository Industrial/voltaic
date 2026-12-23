# A constructor applied to two arguments

A higher-kinded class's parameter has kind `* -> *`, so it is applied to exactly one
argument. `m<a, b>` applies it to two, and Rust has no single spelling for that across
`Option`, `Result e` and a user's type, so `VLT0129` refuses it rather than guessing which
argument is the element.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a
  bind m f = f m?

kept : Monad m => m a b -> m a b
kept x = x

main : ()
main =
  println! \-> "unreachable"
  ()
```

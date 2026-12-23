# A `parameter` lowering with no access

`parameter` lowering passes the state by `&mut` or by `&`, and the attribute says which.
Without the word there is no telling whether the instance is a state or a reader.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering parameter
instance Monad (State s)
  pure a = a
  bind m f = f m

main : ()
main =
  println! \-> "unreachable"
  ()
```

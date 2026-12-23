# A resumable `do` drawing from itself

A resumable `do` may draw from another resumable function, whose state enum its own state
then holds. Drawing from itself would be an enum that contains itself, so it is refused
rather than left to rustc's "recursive type has infinite size" on generated names.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering resumable derives "Clone Debug"
instance Monad Countdown
  pure a = a

  bind m f = f m

countdown : u64 -> Countdown u64
countdown n = do
  rest <- countdown $ n - 1
  pure $ rest + 1

main : ()
main = ()
```

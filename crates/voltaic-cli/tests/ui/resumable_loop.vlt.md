# A bind inside a loop in a resumable `do`

A resumable `do`'s states are a finite list, one per bind, so a bind inside `loop` is
refused (`VLT0187`); a `for` over a collection is admitted instead, because the state
holds the collection and an index.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering resumable
instance Monad Step
  pure a = a

  bind m f = f m

double : u64 -> u64
double n = n * 2

spin : u64 -> Step u64
spin n = do
  mut total : u64 = 0
  loop
    x <- double n
    total += x
    | total > 100 =
      break
  pure total
```

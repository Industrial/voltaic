# A resumable `do` of the wrong shape

A resumable `do` lowers to an enum and a `step` method, so its binds sit in the block, an
`if` branch or a `for` body. A bind in a binding's value has no variant to resume at, and
is `VLT0186`, as is a second function whose `do` would be a second enum of the same name.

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

mapped : u64 -> Step u64
mapped n = do
  a <- double n
  b =
    | a > 1 =
      c <- double a
      c
    | _     = 0
  pure (a + b)

later : u64 -> Step u64
later n = do
  a <- double n
  pure a

again : u64 -> Step u64
again n = do
  a <- double n
  pure (a + 1)
```

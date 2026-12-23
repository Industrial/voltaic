# A resumable state field of unknown type

A value live across a bind is a field of the state enum, and a field's type is written in
the Rust, so Lattice must solve it. `seen` is an empty `Vec` whose element nothing fixes,
so it is `VLT0188`: ascribe it.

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

count : u64 -> Step usize
count n = do
  seen = Vec::new ()
  a <- double n
  pure (seen.len () + a as usize)
```

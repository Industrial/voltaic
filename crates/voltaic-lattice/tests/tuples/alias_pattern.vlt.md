# Alias pattern

A program for `tuples.rs`, which solves it with Lattice and checks the case its name gives: alias pattern. The test concerns how a tuple expression and a written tuple type meet.

```voltaic
import voltaic_diag::Span

class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

widen : usize -> usize -> Span
widen start end = (start, end + 1)

left start end =
  (l, _) = widen start end
  l
```

# Pattern written

A program for `tuples.rs`, which solves it with Lattice and checks the case its name gives: pattern written. The test concerns how a tuple expression and a written tuple type meet.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

pair : u32 -> (u32, bool)
pair n = (n, true)

right : u32 -> bool
right n =
  (_, b) = pair n
  b

wrong : u32 -> u32
wrong n =
  (_, b) = pair n
  b
```

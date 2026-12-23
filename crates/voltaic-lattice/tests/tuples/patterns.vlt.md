# Patterns

A program for `tuples.rs`, which solves it with Lattice and checks the case its name gives: patterns. The test concerns how a tuple expression and a written tuple type meet.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

inc : u32 -> u32
inc n = n + 1

pair : u32 -> (u32, bool)
pair n = (n, true)

nest : u32 -> ((u32, bool), char)
nest n = ((n, true), 'c')

destructure n =
  (a, b) = pair n
  b

cased n =
  (_, flag) = pair n
  flag

deep n =
  ((a, _), c) = nest n
  (inc a, c)

named n =
  (whole @ (a, _)) = pair n
  (whole, a)

rest n =
  (a, ..) = pair n
  a
```

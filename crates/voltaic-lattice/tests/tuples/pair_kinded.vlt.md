# Pair kinded

A program for `tuples.rs`, which solves it with Lattice and checks the case its name gives: pair kinded. The test concerns how a tuple expression and a written tuple type meet.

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

pair a b = (inc a, inc b)

nested a = ((inc a, true), 'c')

main : ()
main =
  println! \-> "{pair 1 2 | ?}"
  ()
```

# tuple_access

Issue #200: taking a tuple apart gives Lattice the element types.

`p.N` on a tuple is its N-th element, and a tuple pattern binds each name
to its element, nested and under `name@` too. None of the definitions below
after `nest` writes a signature; before #200 every one of them stopped at
VLT0128.

The higher-kinded class is here because only Lattice's wider walk binds
local names and walks `case`, so it is what reaches the patterns. Field
access needs no such help.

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
pair n = (n, n > 2)

nest : u32 -> ((u32, bool), char)
nest n = ((n, true), 'c')

first n = (pair n).0

flag n =
  p = pair n
  p.1

swapped n =
  (a, b) = pair n
  (b, inc a)

cased n =
  (_, big) = pair n
  big

deep n =
  ((a, _), c) = nest n
  (inc a, c)

named n =
  (whole @ (a, _)) = pair n
  (whole, a)

main : ()
main =
  println! \-> "{first 4} {flag 1} {flag 3}"
  println! \-> "{swapped 5 | ?} {cased 7}"
  println! \-> "{deep 9 | ?} {named 2 | ?}"
  ()
```

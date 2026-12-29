# local_function

Issue #87: a template called in a `where` function. Lattice now walks a
local function with its own signature, so `a` and `b` are typed and fix
the constructor.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

both : Monad m => m a -> m b -> m (a, b)
both ma mb = do
  a <- ma
  b <- mb
  pure (a, b)

paired : Option u8 -> Option char -> Option (u8, char)
paired x y = joined x y
  where
    joined : Option u8 -> Option char -> Option (u8, char)
    joined a b = ~both a b

main : ()
main =
  println! \-> "{(paired (Some 1) (Some 'x')) | ?}"
  ()
```

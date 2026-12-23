# comprehension_element

Issue #87: a template called in a comprehension's element. Lattice now
walks the comprehension, so the call has a site; the drawn `x` is unknown,
and the captured `y : Option<char>` is what fixes the constructor.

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

paired : Vec (Option u8) -> Option char -> Vec (Option (u8, char))
paired xs y = [both x y | x in xs] : Vec (Option (u8, char))

main : ()
main =
  println! \-> "{(paired (vec! \-> Some 1 \-> None) (Some 'x')) | ?}"
  ()
```

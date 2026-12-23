# section_operand

Issue #87: a template called in a section's operand. Lattice now walks
the section, so the call has a site, and `a` and `b` fix the constructor.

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

same : Vec (Option (u8, char)) -> Option u8 -> Option char -> bool
same xs a b = xs.into_iter ().any (== both a b)

main : ()
main =
  println! \-> "{(same (vec! \-> Some (1, 'x') \-> None) (Some 1) (Some 'x'))}"
  ()
```

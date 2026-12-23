# lambda_body

Plan 105 leaf-sites: a template called in a lambda body, mapped over a
`Vec` of `Option`s. Lattice does not type `.map`, so `x` is unknown; the
captured `y : Option<char>` is what fixes the constructor.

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
paired xs y = (xs.into_iter ().map (\x -> both x y)).collect ()

main : ()
main =
  println! \-> "{(paired (vec! \-> Some 1 \-> None) (Some 'x')) | ?}"
  ()
```

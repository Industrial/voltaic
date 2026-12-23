# binding_value

Plan 105 leaf-sites: a template called in a plain binding value, and again
over the name that binding introduces. Both calls are at `Option`, so they
share one copy.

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

present : Option u8 -> Option char -> bool
present x y =
  pair  = both x y
  again = both pair pair
  again.is_some ()

main : ()
main =
  println! \-> "{(present (Some 1) (Some 'x'))}"
  ()
```

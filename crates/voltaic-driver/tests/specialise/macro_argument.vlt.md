# macro_argument

Plan 105 leaf-sites: a template called inside a macro's arguments, one of
them an interpolated part of `println!`'s string.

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

report : Option u8 -> Option char -> ()
report x y =
  println! \-> "{(both x y) | ?}"
  assert! \-> (both x y).is_some ()
  ()

main : ()
main =
  report (Some 1) $ Some 'x'
  ()
```

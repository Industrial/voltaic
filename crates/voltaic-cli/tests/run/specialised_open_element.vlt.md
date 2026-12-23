# specialised_open_element

Issue #61 item 1, run: a template call grounded on the constructor alone.
`Some 1` leaves its element type open, and `Ok 1` leaves the error type
open as well, yet each call fixes which instance the copy lowers through.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

@voltaic::lowering statement
instance Monad (Result e)
  pure a = Ok a

  bind m f = f m?

both : Monad m => m a -> m b -> m (a, b)
both ma mb = do
  a <- ma
  b <- mb
  pure (a, b)

errored : String -> String
errored e = e

main : ()
main =
  pair = both (Some 1) $ Some 2
  println! \-> "{pair | ?}"
  println! \-> "{(both (Some 3) (Some 'x')) | ?}"
  println! \-> "{(both (Some 1u8) (Some 2u8)) | ?}"
  done = (both (Ok 5) $ Ok 6).map_err errored
  println! \-> "{done | ?}"
  ()
```

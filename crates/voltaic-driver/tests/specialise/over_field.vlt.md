# over_field

Issue #87: a template called in the function `over` applies. Lattice now
walks `over`, and gives the lambda's parameter the selected field's type,
so `x : Option<u8>` alone fixes the constructor.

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

@derive Debug
data Slot
  held (Option u8)

kept : Monad m => m a -> m b -> m a
kept ma mb = do
  a <- ma
  _ <- mb
  pure a

refill : &mut Slot -> ()
refill s =
  over (.held) (\x -> kept x x) s
  ()

main : ()
main =
  mut s = Slot {
    held = Some 1,
  }
  refill $ &mut s
  println! \-> "{s | ?}"
  ()
```

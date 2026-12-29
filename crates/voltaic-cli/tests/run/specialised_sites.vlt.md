# specialised_sites

Issue #87, run: a template called in a comprehension, a section, a `where`
function and an assignment through a field (the function `over` applied until #536
removed it). Each call is lowered to the copy
and prints what the template would.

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

kept : Monad m => m a -> m b -> m a
kept ma mb = do
  a <- ma
  _ <- mb
  pure a

@derive Debug
data Slot
  held (Option u8)

paired : Vec (Option u8) -> Option char -> Vec (Option (u8, char))
paired xs y = [both x y | x in xs] : Vec (Option (u8, char))

same : Vec (Option (u8, char)) -> Option u8 -> Option char -> bool
same xs a b = xs.into_iter ().any (== both a b)

joined : Option u8 -> Option char -> Option (u8, char)
joined x y = inner x y
  where
    inner : Option u8 -> Option char -> Option (u8, char)
    inner a b = ~both a b

refill : &mut Slot -> ()
refill s =
  s.held = kept s.held s.held
  ()

main : ()
main =
  println! \-> "{(paired (vec! \-> Some 1 \-> None) (Some 'x')) | ?}"
  println! \-> "{(same (vec! \-> Some (1, 'x') \-> None) (Some 1) (Some 'x'))}"
  println! \-> "{(joined (Some 2) None) | ?}"
  mut s = Slot {
    held = Some 3,
  }
  refill $ &mut s
  println! \-> "{s | ?}"
  ()
```

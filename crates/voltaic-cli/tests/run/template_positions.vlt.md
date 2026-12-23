# template_positions

Plan 105 leaf-sites, run. A template called from four ordinary positions:
a binding's value, a `println!` argument, a lambda body and a `case` arm.
Every call is at `Option`, so all four reach the one `__vlt_both_option`.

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

bound : Option u8 -> Option char -> bool
bound x y =
  pair = both x y
  pair.is_some ()

printed : Option u8 -> Option char -> ()
printed x y =
  println! \-> "{(both x y) | ?}"
  ()

mapped : Vec (Option u8) -> Option char -> Vec (Option (u8, char))
mapped xs y = (xs.into_iter ().map (\x -> both x y)).collect ()

chosen : bool -> Option u8 -> Option char -> Option (u8, char)
chosen flag x y =
  | flag is true  = both x y
  | flag is false = None

main : ()
main =
  println! \-> "{(bound (Some 1) (Some 'x'))} {(bound None (Some 'x'))}"
  printed (Some 2) $ Some 'y'
  println! \-> "{(mapped (vec! \-> Some 3 \-> None) (Some 'z')) | ?}"
  println! \-> "{(chosen true (Some 4) (Some 'w')) | ?} {(chosen false (Some 4) (Some 'w')) | ?}"
  ()
```

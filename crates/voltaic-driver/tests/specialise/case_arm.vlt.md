# case_arm

Plan 105 leaf-sites: a template called in a `case` arm, and a plain `do`
in another `case` arm. The `do`'s rows say nothing Lattice can read, so its
constructor comes from the declared return through the arms, and because it
is not the body's tail it lowers to a `try` block.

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

chosen : bool -> Option u8 -> Option char -> Option (u8, char)
chosen flag x y =
  | flag is true  = both x y
  | flag is false = None

picked : bool -> Vec u8 -> Option u8
picked flag xs =
  | flag is true  =
    do
      a <- xs.first ().copied ()
      Some a
  | flag is false = None

main : ()
main =
  println! \-> "{(chosen true (Some 1) (Some 'x')) | ?} {(picked true (vec! \-> 4)) | ?}"
  ()
```

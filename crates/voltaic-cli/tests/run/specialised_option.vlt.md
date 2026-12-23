# specialised_option

Doc 103 §4.1, run rather than read. `instance Monad Option` is a
`statement` instance, so a `do` at a function body's tail becomes
`let p = e?;` rows in that body, and a `do` anywhere else becomes a `try`
block. Both stop at the first `None`, which the second and fourth lines
show: `summed` returns early, and `described` falls to its `None` arm.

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

summed : Option u8 -> Option u8 -> Option u8
summed ma mb = do
  a <- ma
  b <- mb
  pure $ a + b

described : Option u8 -> Option u8 -> String
described ma mb =
  total = do
    a <- ma
    b <- mb
    pure $ a + b
  | total is Some n = format! \-> "sum {n}"
  | total is None   = String::from "nothing"

paired : Option u8 -> Option char -> Option (u8, char)
paired x y = both x y

main : ()
main =
  println! \-> "{(summed (Some 1) (Some 2)) | ?}"
  println! \-> "{(summed (Some 1) None) | ?}"
  println! \-> "{(described (Some 3) (Some 4))}"
  println! \-> "{(described None (Some 4))}"
  println! \-> "{(paired (Some 1) (Some 'x')) | ?}"
  println! \-> "{(paired None (Some 'x')) | ?}"
  ()
```

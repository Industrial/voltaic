# An ambiguous instance for a plain `do`

Outside a template, a plain `do` and a bare `pure` find their instance by constructor
alone. `Option` has an instance of both `Monad` and `Chain` here, so either would answer,
and taking whichever is declared first would make the program's meaning depend on
declaration order. `VLT0130` refuses both sites and names the two classes.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

class Chain m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a
  bind m f = f m?

@voltaic::lowering closure
instance Chain Option
  pure a = Some a
  bind m f = .and_then f m

summed : Option u8 -> Option u8 -> Option u8
summed ma mb = do
  a <- ma
  b <- mb
  Some (a + b)

lifted : u8 -> Option u8
lifted x = pure x

main : ()
main =
  println! \-> "{(summed (Some 1) (Some 2)) | ?} {(lifted 3) | ?}"
  ()
```

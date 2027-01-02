# A class of the file's own shadows the prelude

Industrial/voltaic#850. A file that declares its own `class Monad` gets
nothing from the prelude: not its class and not its instances. This one
gives `Option` an instance and `Result` none, so the `do` over `Result`
has no instance to bind through and `VLT0130` refuses it, exactly as it
did before the prelude existed. That is what keeps a file written against
3.2 compiling unchanged: the prelude never adds a second instance beside
one the author wrote.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

summed : Option u8 -> Option u8 -> Option u8
summed ma mb = do
  a <- ma
  b <- mb
  pure $ a + b

named : Result u8 String -> Result u8 String -> Result u8 String
named x y = do
  a <- x
  b <- y
  Ok $ a + b

main : ()
main =
  println! \-> "{(summed (Some 1) (Some 2)) | ?}"
  println! \-> "{(named (Ok 1) (Ok 2)) | ?}"
  ()
```

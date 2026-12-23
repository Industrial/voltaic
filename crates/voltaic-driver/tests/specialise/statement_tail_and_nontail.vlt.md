# statement_tail_and_nontail

Doc 103 §4.1: a `statement` instance's `do` at a function body's tail,
where the declared return is the constructor, becomes `let p = e?;`
statements in that body. Anywhere else it is a `try` block, which lowers
to an immediately invoked closure with the same statements in it.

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

present : Option u8 -> Option u8 -> bool
present ma mb =
  found = do
    a <- ma
    b <- mb
    pure $ a + b
  found.is_some ()

main : ()
main =
  println! \-> "{(summed (Some 1) (Some 2)) | ?} {(present (Some 1) None)}"
  ()
```

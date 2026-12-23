# bare_row

Doc 80-86 §1.5: a `do` row with no `<-` that is not the last is `>>`. In a
`statement` instance it becomes `g?;`, both where the `do` is spliced into a
copy's body and where it is a `try` block, so a `None` there ends the block
exactly as the closure form's `g.and_then(move |_| …)` does.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

gate : Monad m => m b -> m a -> m a
gate g ma = do
  g
  a <- ma
  pure a

present : Option u8 -> Option u8 -> bool
present g ma =
  found = do
    g
    a <- ma
    pure a
  found.is_some ()

closed : Option u8
closed = None

main : ()
main =
  println! \-> "{(gate closed (Some 1)) | ?} {(present closed (Some 1))}"
  ()
```

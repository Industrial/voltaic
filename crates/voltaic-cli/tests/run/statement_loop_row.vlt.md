# statement_loop_row

Doc 103 §10.4, run under both lowerings. A `do` row that is a `loop` whose
`break` carries a value is an expression like any other row: it binds and
discards that value, so a `None` or an `Err` it breaks with ends the block.
The closure form has always written `loop { … }.and_then(move |_| …)`; the
statement form writes `(loop { … })?;`, at a function's tail and inside a
`try` block alike, and the four lines agree.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad (Result e)
  pure a = Ok a

  bind m f = f m?

@voltaic::lowering closure
instance Monad Option
  pure a = Some a

  bind m f = m.and_then f

gate : Monad m => m b -> m a -> m a
gate g ma = do
  loop
    break g
  a <- ma
  pure a

checked : Result u8 String -> Result u8 String -> bool
checked g ma =
  found : Result u8 String = do
    loop
      break g
    a <- ma
    pure a
  found.is_ok ()

shut : Result u8 String
shut = Err $ String::from "shut"

open : Result u8 String
open = Ok 0

closed : Option u8
closed = None

main : ()
main =
  println! \-> "{(gate shut (Ok 1)) | ?}"
  println! \-> "{(gate open (Ok 1)) | ?}"
  println! \-> "{(gate closed (Some 1)) | ?}"
  println! \-> "{(checked shut (Ok 1))}"
  ()
```

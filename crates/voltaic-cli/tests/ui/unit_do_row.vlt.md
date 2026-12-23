# A unit row in a `do`

Every row of a `do` before the last is bound through the instance's bind, as `row?;` in
statement form and `row.and_then(move |_| …)` in closure form, so a row with no value is
rustc's `E0277` or `E0599` against generated code. Voltaic names the row instead, in both
forms.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a
  bind m f = f m?

@voltaic::lowering closure
instance Monad (Result e)
  pure a = Ok a
  bind m f = m.and_then f

logged : Option u8 -> Option u8
logged x = do
  println! \-> "start"
  a <- x
  pure (a + 1)

checked : Result u8 String -> Result u8 String
checked r = do
  a <- r
  assert! \-> a > 0
  pure a

main : ()
main =
  println! \-> "unreachable"
  ()
```

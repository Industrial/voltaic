# A template's two variables at one constructor

A template with two constructor variables, called at `Result` for both, would give the two
`Result`s one error type `E`, though each is free to differ. Milestone 1 renames neither,
so the pair is `VLT0129`.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad (Result e)
  pure a = Ok a
  bind m f = f m?

zipped : Monad m, Monad n => m a -> n b -> (m a, n b)
zipped ma nb = (ma, nb)

both : Result u8 String -> Result u8 std::num::ParseIntError -> (Result u8 String, Result u8 std::num::ParseIntError)
both x y = zipped x y

main : ()
main =
  println! \-> "{(both (Ok 1) (.parse "2")) | ?}"
  ()
```

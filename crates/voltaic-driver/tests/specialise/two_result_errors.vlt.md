# two_result_errors

Doc 103 §3.3: `instance Monad (Result e)` keeps `e` as a generic of the
copy, so a call at `Result<_, String>` and one at
`Result<_, ParseIntError>` share one `__vlt_both_result`.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad (Result e)
  pure a = Ok a

  bind m f = f m?

both : Monad m => m a -> m b -> m (a, b)
both ma mb = do
  a <- ma
  b <- mb
  pure (a, b)

named : Result u8 String -> Result char String -> Result (u8, char) String
named x y = both x y

parsed : &str -> &str -> Result (u8, u8) std::num::ParseIntError
parsed x y = both (x.parse ()) $ y.parse ()

main : ()
main =
  println! \-> "{(named (Ok 1) (Ok 'x')) | ?}"
  println! \-> "{(parsed "4" "2") | ?}"
  ()
```

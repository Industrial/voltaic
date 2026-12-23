# specialised_result

Doc 103 §3.3, run. `instance Monad (Result e)` keeps `e` as a generic of
the copy, so the call at `Result<_, String>` and the call at
`Result<_, ParseIntError>` share one `__vlt_both_result`. Each error type
still reaches its caller unchanged: the first `Err` is the one returned.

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

parsed : Result u8 std::num::ParseIntError -> Result u8 std::num::ParseIntError -> Result (u8, u8) std::num::ParseIntError
parsed x y = both x y

main : ()
main =
  println! \-> "{(named (Ok 1) (Ok 'x')) | ?}"
  println! \-> "{(named (Err (String::from "first")) (Err (String::from "second"))) | ?}"
  println! \-> "{(parsed (.parse "4") (.parse "2")) | ?}"
  println! \-> "{(.is_err (parsed (.parse "4") (.parse "x")))}"
  ()
```

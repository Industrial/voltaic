# specialised_result_ref

Industrial/voltaic#553: a reference among an instance type's remaining
arguments is an ordinary argument. `Result u8 &str` resolves `Monad (Result e)`
exactly as `Result u8 String` does.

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

named : Result u8 &'static str -> Result char &'static str -> Result (u8, char) &'static str
named x y = both x y

main : ()
main =
  println! \-> "{(named (Ok 1) (Ok 'x')) | ?}"
  println! \-> "{(named (Err "first") (Err "second")) | ?}"
  ()
```

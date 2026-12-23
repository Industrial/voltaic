# specialised_untyped_args

Doc 103 §3.3, run, with arguments Lattice cannot type. `.parse` defers, so
only the ascriptions fix the copy's `A`, `B` and `E`; the copy is generic
over all three, and its variables are instantiated at each call rather than
met as rigid names, so the build prints no `VLT1004`.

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

parsed : &str -> &str -> Result (u8, u8) std::num::ParseIntError
parsed x y = both (x.parse ()) $ y.parse ()

held : &str -> &str -> Result (u8, u16) std::num::ParseIntError
held x y =
  first : Result u8 std::num::ParseIntError   = x.parse ()
  second : Result u16 std::num::ParseIntError = y.parse ()
  both first second

main : ()
main =
  println! \-> "{(parsed "4" "2") | ?}"
  println! \-> "{(held "7" "300") | ?}"
  println! \-> "{(.is_err (parsed "4" "x"))}"
  ()
```

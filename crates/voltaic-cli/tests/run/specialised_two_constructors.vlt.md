# specialised_two_constructors

Doc 103 §10.4, #91, run. `zipped` has two constructor variables, so it is
copied once per pair of constructors: `__vlt_zipped_option_result` and
`__vlt_zipped_result_option`. Inside each copy a `do` binds through the
instance of the constructor it is at, so a `None` short-circuits only the
`Option` half and an `Err` only the `Result` half.

```voltaic
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?

@voltaic::lowering statement
instance Monad (Result e)
  pure a = Ok a

  bind m f = f m?

zipped : Monad m, Monad n => m a -> m b -> n c -> (m (a, b), n c)
zipped ma mb nc =
  left = do
    a <- ma
    b <- mb
    pure (a, b)
  right = do
    c <- nc
    pure c
  (left, right)

forward : Option u8 -> Option char -> Result i32 String -> (Option (u8, char), Result i32 String)
forward x y z = zipped x y z

backward : Result u8 String -> Result u8 String -> Option bool -> (Result (u8, u8) String, Option bool)
backward x y z = zipped x y z

main : ()
main =
  println! \-> "{(forward (Some 1) (Some 'x') (Ok 2)) | ?}"
  println! \-> "{(forward None (Some 'x') (Err (String::from "late"))) | ?}"
  println! \-> "{(backward (Ok 3) (Err (String::from "second")) (Some true)) | ?}"
  println! \-> "{(backward (Ok 3) (Ok 4) None) | ?}"
  ()
```

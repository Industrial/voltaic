# prelude_monad

Industrial/voltaic#850, run. This file declares no class and no instance,
and its plain `do` blocks bind through the prelude's `Monad` and its
`Option` and `Result` instances (`crates/voltaic-driver/vlt/prelude.vlt.md`).
`both` is a template over the prelude's class, copied once at `Option` and
once at `Result`; `summed` and `parsed` are `do` blocks at a function's tail.
Each stops at the first `None` or `Err`.

```voltaic
both : Monad m => m a -> m b -> m (a, b)
both ma mb = do
  a <- ma
  b <- mb
  pure (a, b)

summed : Option u8 -> Option u8 -> Option u8
summed ma mb = do
  a <- ma
  b <- mb
  pure $ a + b

parsed : &str -> &str -> Result u32 std::num::ParseIntError
parsed x y = do
  a <- u32::from_str_radix x 10
  b <- u32::from_str_radix y 10
  pure $ a * b

paired : Option u8 -> Option char -> Option (u8, char)
paired x y = both x y

named : Result u8 String -> Result char String -> Result (u8, char) String
named x y = both x y

main : ()
main =
  println! \-> "{(summed (Some 1) (Some 2)) | ?}"
  println! \-> "{(summed (Some 1) None) | ?}"
  println! \-> "{(parsed "6" "7") | ?}"
  println! \-> "{(.is_err (parsed "6" "x"))}"
  println! \-> "{(paired (Some 1) (Some 'x')) | ?}"
  println! \-> "{(named (Err (String::from "first")) (Ok 'x')) | ?}"
  ()
```

# propagate_by_default

With `#![voltaic::propagate]` a call known to be fallible whose value is used propagates without a `?`: `twice` unwraps `parse a` and carries the error out, and a method that is known to fail (`text.parse ()` in `number`) does the same. A leading `~` (`kept`) keeps the `Result` as a value instead. `main` prints each outcome with `else` fallbacks. See [doc 95 §1.3](<../../../../docs/94 - 96 - Mode Inference.md>) and `#332`.


```voltaic
@!voltaic::propagate

parse : &str -> Result i32 String
parse text =
  | text == "1" = Ok 1
  | _           = Err $ "bad".to_string ()

plus_one : i32 -> i32
plus_one n = n + 1

twice : &str -> Result i32 String
twice a =
  x = parse a
  Ok $ x * 2

number : &str -> Result i32 std::num::ParseIntError
number text =
  n = text.parse ()
  Ok $ plus_one n

kept : &str -> Result i32 String
kept a =
  r = ~parse a
  | r is Ok v = Ok $ v + 100
  | _         = Err $ "kept an error".to_string ()

main : ()
main =
  println! \-> "{(twice "1" else 0)} {(twice "x" else 0)}"
  println! \-> "{(number "41" else 0)} {(number "z" else 0)}"
  println! \-> "{(kept "1" else 0)} {(kept "x" else 0)}"
  ()
```

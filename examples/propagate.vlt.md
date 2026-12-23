# Implicit propagation

The file opens with `@!voltaic::propagate`, so a call to a fallible function whose value
is used propagates its failure without a `?`: in `twice`, `x = parse a` binds the `i32`
and returns early on an `Err`. A method known to fail, such as `str::parse` in `number`,
propagates too. `~` keeps the `Result` as a value, as in `kept`.
[Doc 93 §1.3](<../docs/93 - 95 - Effect Rows.md>) is the design.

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

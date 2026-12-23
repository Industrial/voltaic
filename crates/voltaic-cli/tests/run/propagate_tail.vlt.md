# propagate_tail

Under `#![voltaic::propagate]` a known-fallible call in tail position, inside a function that returns the same kind, is already the function's value and is returned as it is with no `?` added. `forward` and `either` return `Result`, `chosen` returns `Option` and also has an early `return`; `main` prints each combination.


```voltaic
@!voltaic::propagate

parse : &str -> Result i32 String
parse text =
  | text == "1" = Ok 1
  | _           = Err $ "bad".to_string ()

head : &str -> Option u32
head text =
  | text == "a" = Some 7
  | _           = None

forward : &str -> Result i32 String
forward a = parse a

chosen : &str -> &str -> Option u32
chosen pick a =
  | pick == "fixed" =
    return Some 1
  head a

either : bool -> &str -> Result i32 String
either flag a =
  | flag = parse a
  | _    = Ok 5

main : ()
main =
  println! \-> "{(forward "1" else 0)} {(forward "x" else 0)}"
  println! \-> "{(chosen "fixed" "x" else 0)} {(chosen "any" "a" else 0)}"
  println! \-> "{(either true "1" else 0)} {(either true "x" else 0)}"
  println! \-> "{(chosen "any" "x" else 0)} {(either false "x" else 0)}"
  ()
```

# `else`, `.must` and `~`

`e else v` is the value inside `e`, or `v`; `e else x -> body` also binds the error;
`.must` unwraps and panics on failure; and `~e` keeps a fallible value as a value instead
of propagating it. Each lowers by the type of the value on its left, `Result` or `Option`.

```voltaic
port : &str -> Result u16 String
port text =
  | text == "80" = Ok 80
  | _            = Err $ "no port".to_string ()

first : &str -> Option u16
first text =
  | text == "a" = Some 7
  | _           = None

main : ()
main =
  println! \-> "{(port "80" else 1)} {(port "x" else 1)}"
  println! \-> "{(port "x" else e -> e.len () as u16)}"
  println! \-> "{(first "a" else 9)} {(first "b" else 9)}"
  println! \-> "{(port "80").must}"
  bad  = port "x"
  kept = ~bad
  println! \-> "{kept.is_err ()}"
  println! \-> "{(port "x" else 2)}"
  ()
```

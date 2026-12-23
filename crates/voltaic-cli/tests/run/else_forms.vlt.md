# else_forms

#289 wave 7, run. `e else v`, `e else x -> body`, `.must` and `~e` are
the surface of row 95's discharge: each lowers by the row of the value on
its left, and the old `try`, `catch` and `??` still work beside them.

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

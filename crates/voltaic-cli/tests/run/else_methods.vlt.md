# else_methods

#289 wave 7 slice 6b-1, run. A method call on the left of `else` takes its row from
the method: `.parse` is a standard fallible one. `else` inside parentheses in a
binding's value is the infix form, not the binding's own tail.

```voltaic
port : &str -> Result u16 String
port text =
  | text == "80" = Ok 80
  | _            = Err $ "no port".to_string ()

first : &str -> Option u16
first text =
  | text == "a" = Some 7
  | _           = None

parsed : &str -> u16
parsed text = (text.parse () else 0)

main : ()
main =
  println! \-> "{(parsed "12")} {(parsed "x")}"
  total = (port "x" else 1) + (first "b" else 2)
  println! \-> "{total}"
  ()
```

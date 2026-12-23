# One `else` for two layers

VLT0702: one `else` discharges one layer, so a value that can both fail and be absent
needs two.

```voltaic
port : &str -> Result u16 String
port text = Ok 80

first : &str -> Option u16
first text = Some 7

main : ()
main =
  println! \-> "{((port "a" == first "a") else 1)}"
  ()
```

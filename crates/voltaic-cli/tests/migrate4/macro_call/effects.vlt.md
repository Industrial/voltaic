# A printing macro inside a function

`println! \-> …` and `print …` are the same call, so the function's inferred effect row,
`io`, and with it the sidecar, must not change when `migrate4/macro_call` respells it.

```voltaic
greet : &str -> ()
greet name =
  println! \-> "hello {name}"
  ()

main : ()
main =
  greet "ada"
  ()
```

# The retired `(|> name)`

`VLT0116`: the `(|> name)` method reference is retired. `(.name)` with a `)` straight
after the name is the field selector and is not refused, which the second line checks.

```voltaic
main : ()
main =
  method_ref = (|> len)
  selector = (.name)
  println! \-> "{1}"
  ()
```

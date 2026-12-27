# An instance of a `newtype`

`newtype` before `headers` ([doc 141 §10](<../../../../../docs/141 - Names, Records and Declarations.md#10-order-and-commutation-within-this-area>)):
the instance block needs a type declared in the file to sit under. Here the order does not
change the result: `headers` reads a `newtype` as such a type, and moves the instance under
it before or after `newtype` writes it as a `data`.

```voltaic
newtype Meters = Meters f64

instance std::fmt::Display Meters
  fmt : &Self -> &mut std::fmt::Formatter '_ -> std::fmt::Result
  fmt it f = write! \-> f \-> "{it.0} m"

main : ()
main =
  print "{(Meters 1.5)}"
  ()
```

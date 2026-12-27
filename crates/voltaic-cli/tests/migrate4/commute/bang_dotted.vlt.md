# A path ending in a no-argument call

`bang_call` before `dotted` ([doc 141 §10](<../../../../../docs/141 - Names, Records and Declarations.md#10-order-and-commutation-within-this-area>)):
`String::new ()` becomes `String::new!`, and `dotted` writes `String.new!`. Here the order
does not change the result: either way the line ends as `String.new!`.

```voltaic
main : ()
main =
  s = String::new ()
  print "{(s.len ())}"
  ()
```

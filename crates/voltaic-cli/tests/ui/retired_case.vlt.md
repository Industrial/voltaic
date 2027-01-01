# The retired `case`

Voltaic deleted `case … of`. Doc 87 §5.7 makes the ladder the only conditional, and a
pattern row is how it matches: each arm `P -> body` is the row `| e is P = body`, a guard
`P | g ->` is `| e is P and g =`, and `_ ->` is `| _ =`. Two or more rows that all test one
scrutinee are folded by the parser into the node `case` built, so they lower to the same
`match`, and rustc still checks that it is exhaustive.

With the keywords gone `case` and `of` are ordinary names, and the line below would
otherwise read as an application of `case`. So `case` opening an expression whose line
ends in `of` is `VLT0118` and names the replacement. A binding named `case` is untouched,
which the first line of the body pins: it reports nothing.

```voltaic
sign : i64 -> i64
sign n =
  case = n
  case n of
    0 -> 0
    _ -> 1
```

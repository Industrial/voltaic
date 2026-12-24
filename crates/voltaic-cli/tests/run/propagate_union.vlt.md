# propagate_union

#513 (doc 140 §7.2, doc 105 §6): in a file that propagates by default, an unsigned function
gets its inferred error union. `twice` propagates one failure, so its error is `String`;
`load` propagates two, so its error is the generated `LoadError`. Each propagated call's
value is its payload, and its failure joins the function's `fail` row.

```voltaic
@!voltaic::propagate

data RangeError
  = TooLarge u16 "{0} is out of range"

parse : &str -> Result u16 String
parse text =
  | text == "1"   = Ok 1
  | text == "900" = Ok 900
  | _             = Err $ "bad".to_string ()

bounded : u16 -> Result u16 RangeError
bounded n =
  | n > 500 = Err $ TooLarge n
  | _       = Ok n

twice a =
  n = parse a
  Ok $ n * 2

load text =
  n = parse text
  m = bounded n
  Ok $ m + 1

shown : Result u16 LoadError -> String
shown r =
  | r is Ok v  = v.to_string ()
  | r is Err e = e.to_string ()

main =
  print "{(twice "1" else 0)} {(twice "x" else 0)}"
  print "{(shown (load "1"))}"
  print "{(shown (load "x"))}"
  print "{(shown (load "900"))}"
```

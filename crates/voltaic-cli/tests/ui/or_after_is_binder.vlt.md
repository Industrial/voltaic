# `or` after `is` that binds a name

#506: `x is None or b` reads `b` as a second alternative, a pattern that binds, and a test
used as a value cannot bind, so it is `VLT0140`. Its help adds the sentence for an `or` that
was meant as a disjunction: bracket the test
([doc 139 §3.5](<../../../../docs/139 - Voltaic 4 Tokens.md#35-diagnostics>)).

```voltaic
main : ()
main =
  x : Option u8 = None
  b             = true
  t             = x is None or b
  print "{t}"
  ()
```

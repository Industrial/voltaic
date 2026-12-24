# `or` after `is` continues the pattern

#506 (Q8, ruled): after `is`, an `or` takes the next pattern as another alternative, so
`x is None or Some 0` is one test. Here the alternatives run on into `y > 0`, and `>` cannot
follow a pattern: `VLT0170`, whose help brackets the test
([doc 139 §3.1](<../../../../docs/139 - Voltaic 4 Tokens.md#31-the-40-spelling-and-the-grammar>)).

```voltaic
main : ()
main =
  x : Option u8 = None
  y             = 3
  t             = x is None or y > 0
  print "{t}"
  ()
```

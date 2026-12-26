# assign_discard

#511, run (doc 140 §5.1). `_ = e` evaluates `e` and discards it, `let _ = e;`, at any depth.

```voltaic
loud : i64 -> i64
loud n =
  print "evaluated {n}"
  n

main =
  _ = loud 1
  | true =
    _ = loud 2
  ()
```

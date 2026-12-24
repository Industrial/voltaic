# mut_inferred_compound

#518, run (doc 141 §4.2 source 2). A compound assignment, at any depth, makes its binding
`let mut`; here inside a loop, where the count is the binding a 3.x program wrote `mut`.

```voltaic
main =
  n = 0
  i = 0
  loop
    n += 2
    i += 1
    | i == 3 =
      break
  print "{n}"
```

# mut_inferred_capture

#518, run (doc 141 §4.2 source 6). A capture mutated inside a closure makes the binding it
captures `let mut`. The closure is bound, then handed to `for_each` by value, so the
binding `add` is never called through and needs no `mut` of its own.

```voltaic
main =
  total = 0
  add = \x ->
    total += x
  [1, 2, 3].into_iter ().for_each add
  print "{total}"
```

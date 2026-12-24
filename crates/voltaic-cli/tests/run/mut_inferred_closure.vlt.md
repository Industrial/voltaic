# mut_inferred_closure

#518, run (doc 141 §4.2 source 6). A closure that mutates a capture is `FnMut`, and a
binding holding one that is called needs `mut`: `total` is made `let mut` by the `+=` in
the closure, and `add` by being called.

```voltaic
main =
  total = 0
  add   = (x ->
    total += x
    ())
  add 2
  add 3
  print "{total}"
```

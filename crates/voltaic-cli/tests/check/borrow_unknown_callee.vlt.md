# borrow_unknown_callee

#514's fallback (doc 141 §6.5): `measure` is defined in a `rust` block, so Voltaic cannot
see that its parameter is `&Vec<i64>`, and the bare `xs` is passed as written. The verdict
is rustc's `E0308`, on the argument, with a help that names the borrow to write.

```voltaic
rust """
  fn measure(ys: &Vec<i64>) -> usize {{ ys.len() }}
"""

main =
  xs : Vec i64 = vec![3, 4]
  n            = measure xs
  print "{n}"
```

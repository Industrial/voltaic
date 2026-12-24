# borrow_moved_then_used

#514's no-clone rule (doc 141 §6.2): `consume` takes its `Vec` by value, so `consume xs`
moves `xs` and the later `xs.len ()` is rustc's `E0382`. Voltaic does not track moves and
never inserts a clone; the help names the call that took the value, and the two ways to
keep it: a borrow, if the callee can take one, or `@clone`.

```voltaic
consume : Vec i64 -> usize
consume ys = ys.len ()

main =
  xs : Vec i64 = vec![3, 4]
  n            = consume xs
  print "{n} {xs.len ()}"
```

# mut_inferred_borrow

#518, run (doc 141 §4.2 source 4). A `&mut` the binding is lent is a mutating use, whether
written or inferred from the callee's parameter type (#514): `xs` is lent to `grow` bare,
and `ys` is written `ys@unique`, and both become `let mut`.

```voltaic
grow : &mut Vec i32 -> ()
grow zs = zs.push 9

main =
  xs : Vec i32 = Vec::new ()
  grow xs
  ys : Vec i32 = Vec::new ()
  grow (ys@unique)
  print "{xs:?} {ys:?}"
```

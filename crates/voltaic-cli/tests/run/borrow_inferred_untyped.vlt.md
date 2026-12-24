# borrow_inferred_untyped

#514, run (doc 141 §6.1's example). The bindings carry no written type: `xs` is a `vec!`, so
Lattice knows it is a value before any call reads it, and a bare argument to a `&T` or
`&mut T` parameter is unified with the parameter's referent rather than with the reference.
`grow(&mut xs)` makes `xs` `let mut` (#518), `head(&xs)` reaches `&[i64]` by deref
coercion, and the call inside the interpolation is borrowed like any other.

```voltaic
head : &[i64] -> i64
head ys = ys[0]

grow : &mut Vec i64 -> ()
grow ys = ys.push 1

total : &Vec i64 -> i64
total ys = ys.iter ().sum ()

main =
  xs = vec![3, 4]
  grow xs
  first = head xs
  print "{first} {(total xs)} {xs.len ()}"
```

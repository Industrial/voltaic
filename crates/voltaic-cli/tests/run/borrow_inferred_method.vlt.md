# borrow_inferred_method

#514, run (doc 141 §6.2). A method call's arguments are borrowed from the method's
parameter types like a function's: `Tally::add` is this file's, written `&Vec u32`, so
`t.add xs` is `t.add(&xs)` and `xs` is still the caller's afterwards. The receiver is not
an argument here; Rust borrows it itself.

```voltaic
data Tally
  total u32

  add : &mut Self -> &Vec u32 -> ()
  add xs =
    total += xs.len () as u32
    ()

main =
  t = Tally {
    total = 0,
  }
  xs = vec![3, 4, 5]
  t.add xs
  t.add xs
  print "{t.total} {xs.len ()}"
```

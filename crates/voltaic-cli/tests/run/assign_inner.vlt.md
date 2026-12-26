# assign_inner

#511, run (doc 140 §5.1). A plain `=` in an inner scope, a loop body or a guard row's body,
over a name bound outside assigns to that binding: `total` and `i` are changed by the
loop, `last` by the row, and each binding is made `let mut` because the assignment is a
mutating use (#518).

```voltaic
running_total : &[i64] -> Vec i64
running_total xs =
  total = 0
  out   = Vec::new!
  i     = 0
  loop
    | i >= xs.len! =
      break
    total = total + xs[i]
    out.push total
    i = i + 1
  out

main =
  totals = running_total (&[1, 2, 3])
  last   = 0
  | totals.len! > 2 =
    last = 9
  print "{totals:?} {last}"
```

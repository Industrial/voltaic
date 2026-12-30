# Inner-scope `=` read the way 4.0 reads it

The registered `shadow_rename` decides shadow or assignment the way the 4.0 reading does,
now that #511 has landed (#775). `grow` writes `total = total + n` in a loop body over an
outer `total`, which the compiler already builds as an assignment, so the rewrite leaves it:
renaming it would make it a fresh binding and change the program. `fresh` rebinds `total`
with `mut` in a guard row, which binds in either reading, and `mut`'s own rewrite deletes
that `mut` later, so the rewrite renames it, with the uses it reaches.

```voltaic
grow : i64 -> i64
grow n =
  total = 1
  loop
    total = total + n
    | total > 10 =
      break
  total

fresh : i64 -> i64
fresh n =
  total = 1
  | n > 0 =
    mut total_inner = n
    total_inner += 1
    println! \-> "{total_inner}"
  total

main : ()
main = println! \-> "{(grow 2)} {(fresh 3)}"
```

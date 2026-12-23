# An Option parameter

A refined program may take an `Option` parameter: the refinement adds none.

```voltaic
first_or : &[i64] -> Option i64 -> usize -> i64
first_or xs fallback (i where i < xs.len) =
  | fallback == None = xs[i]
  | _                = xs[i]

main : ()
main =
  ys = [10, 20, 30]
  println! \-> "{(first_or (&ys) None 2)}"
  ()
```

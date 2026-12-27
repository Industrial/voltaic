# typo_binding

`VLT1008` (#511, doc 140 §5.5). In an inner scope `=` assigns to a name bound outside it,
so a misspelt name binds a new one instead, and nothing reads it. `cuont` is two edits
from `count`, bound on line 10, so the lint names it and says which name was meant.

```voltaic
tally : &[i64] -> i64
tally xs =
  count = 0
  i     = 0
  loop
    | i >= xs.len! =
      break
    cuont = count + xs[i]
    i     = i + 1
  count
```

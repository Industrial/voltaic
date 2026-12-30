# A guard whose rest rebinds a cursor

The guard's rest would move under a row, one scope deeper, where 4.0 reads `it = xs.iter ()`
as an assignment to the outer `it` rather than a fresh cursor (#775). The program would
still build and count the first element twice, so the rewrite leaves the site.

```voltaic
summed : Vec u32 -> u32
summed xs =
  it = xs.iter ()
  Some first = it.next () else return 0
  it    = xs.iter ()
  total = 0
  loop
    Some x = it.next () else break
    total += x
  total + first
```

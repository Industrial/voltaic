# A value return out of a loop

No ladder row can say it, so the rewrite refuses the file and names the site.

```voltaic
first_even : Vec u32 -> Option u32
first_even items =
  mut it = items.into_iter ()
  loop
    Some x = it.next () else break
    | x % 2 == 0 =
      return Some x
  None
```

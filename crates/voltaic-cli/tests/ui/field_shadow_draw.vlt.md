# A loop draw named like a field

A cursor loop draws each element under a name, and that name may not be a field's.
`VLT0302` names it a draw (#516).

```voltaic
data Bag
  items (Vec u32)
  base  u32

  total : u32
  total =
    mut sum = 0
    mut cursor = items.iter ()
    loop
      Some base = cursor.next () else break
      sum += base
    sum

main : ()
main = ()
```

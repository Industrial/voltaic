# A lambda parameter named like a field

A lambda inside a member is still inside the member, so its parameter may not reuse a
field's name. `VLT0302` names it a lambda parameter (#516).

```voltaic
data Bag
  items (Vec u32)
  base  u32

  shifted : Vec u32
  shifted = (items.iter ().map (\base -> base + 1)).collect ()

main : ()
main = ()
```

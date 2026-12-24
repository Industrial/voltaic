# A binder named `it`

`it` is the receiver of a member, so no binder in it may take the name. A cursor named
`it` was the shape #320 renamed to `each` by hand, and the shape #497 saw `voltaic fmt`
misread. `VLT0302` refuses it (#516).

```voltaic
data Bag
  items (Vec u32)
  base  u32

  total : u32
  total =
    mut sum = base
    mut it = items.iter ()
    loop
      Some x = it.next () else break
      sum += x
    sum

main : ()
main = ()
```

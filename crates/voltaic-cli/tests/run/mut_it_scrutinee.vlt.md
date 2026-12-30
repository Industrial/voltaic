# mut_it_scrutinee

`&mut it.field` as a ladder scrutinee in a member with an explicit `&mut Self`
receiver (#454): the `mut` belongs to the borrow, not to a binder named `it`,
so every `it` in the body still becomes `self`. The row's binder shadows the
field, which is why the field is read through `it`.

```voltaic
data Slot
  a u32
  b (Option u32)

  pub bump : &mut Self -> u32 -> u32
  bump k =
    x = a
    y =
      | &mut b is Some b_local and *b_local > 1 =
        *b_local += k
        *b_local
      | _                                            = 0
    x + y

main =
  s = Slot
    a: 1
    b: Some 2
  print "{s.bump 3}"
  t = Slot a: 1 b: None
  print "{t.bump 3}"
```

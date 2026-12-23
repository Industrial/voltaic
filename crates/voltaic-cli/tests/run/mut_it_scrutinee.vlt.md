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
      | &mut it.b is Some b && *b > 1 =
        *b += k
        *b
      | _                               = 0
    x + y

main : ()
main =
  mut s = Slot {
    a = 1,
    b = Some 2,
  }
  println! \-> "{s.bump 3}"
  mut t = Slot {
    a = 1,
    b = None,
  }
  println! \-> "{t.bump 3}"
  ()
```

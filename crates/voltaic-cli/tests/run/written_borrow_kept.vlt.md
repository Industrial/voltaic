# written_borrow_kept

#585: a receiver member's written result is emitted as written. `first`
states `Option (&Row)`; its body builds `Some row` from a pattern binder,
which Lattice types as `Option Row`, and the `&` must not be lost to that.

```voltaic
@derive Debug
data Row
  id u32

data Table
  = Filled Row
  | Empty

  first : Option (&Row)
  first =
    | it is Filled row = Some row
    | it is Empty      = None

main : ()
main =
  table = Table::Filled (Row {
    id = 7,
  })
  found = table.first ().map (\row -> row.id)
  println! \-> "{found | ?} {(Table::Empty.first ()) | ?}"
  ()
```

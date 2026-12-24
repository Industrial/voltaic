# A linear value consumed on one branch

A value consumed on one branch must be consumed on the other. The second row of the ladder
leaves `tx` held, so that path drops it.

```voltaic
@linear
data Transaction
  id u32

  commit : Self -> u32
  commit =
    Transaction { id = id_local } = it
    id_local

settle : u32 -> u32
settle id =
  tx = Transaction {
    id,
  }
  | id > 3 = tx.commit ()
  | _      = 0

main : ()
main =
  println! \-> "{(settle 1)}"
  ()
```

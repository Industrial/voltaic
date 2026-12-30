# An early `return` while a linear value is held

An early `return` is where transactions leak in practice. The `return` below leaves
`settle` while `tx` is still held.

```voltaic
@linear
data Transaction
  id u32

  commit : Self -> u32
  commit =
    Transaction {
      id = id_local,
    } = it
    id_local

settle : u32 -> u32
settle id =
  tx = Transaction {
    id,
  }
  | id == 0 =
    return 0
  tx.commit!

main : ()
main =
  print "{(settle 1)}"
  ()
```

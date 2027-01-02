# An early exit while a linear value is held

An early exit is where transactions leak in practice. Voltaic 4 has no `return`, so the
early exit is `break 'done` out of the labelled body, and the one below leaves `settle`
while `tx` is still held.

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
settle id = 'done
  tx = Transaction id: id
  | id == 0 =
    break 'done 0
  tx.commit!

main : ()
main =
  print "{(settle 1)}"
  ()
```

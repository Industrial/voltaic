# A linear value in an ordinary field

Storing a linear value in a field of a type that is not linear would leak the obligation
into a value that is free to drop it, so v1 refuses it.

```voltaic
@linear
data Transaction
  id u32

data Batch
  first Transaction
  size  u32

main : ()
main =
  tx = Transaction {
    id = 1,
  }
  batch = Batch {
    first = tx,
    size = 1,
  }
  println! \-> "{batch.size}"
  ()
```

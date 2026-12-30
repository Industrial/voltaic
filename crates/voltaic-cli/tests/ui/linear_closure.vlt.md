# A linear value captured by a closure

A closure cannot promise to consume what it captures, so capturing a linear value is
refused.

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

main : ()
main =
  tx = Transaction {
    id = 1,
  }
  later = n -> n + tx.commit!
  print "{(later 1)}"
  ()
```

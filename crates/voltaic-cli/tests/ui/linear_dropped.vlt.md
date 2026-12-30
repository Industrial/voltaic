# A linear value dropped

A value of a `@linear` type must be consumed on every path. `audit` only borrows the
transaction, so the path that falls off the end of `log` drops it, which Rust allows and
Voltaic refuses.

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

audit : &Transaction -> u32
audit tx = tx.id

log : u32 -> u32
log id =
  tx = Transaction {
    id,
  }
  audit $ &tx

main : ()
main =
  print "{(log 1)}"
  ()
```

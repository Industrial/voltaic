# A linear value in a collection

A collection cannot promise to consume what it holds, so putting a linear value into one
is refused.

```voltaic
@linear
data Transaction
  id u32

main : ()
main =
  tx = Transaction {
    id = 1,
  }
  pending = vec! \-> tx
  println! \-> "{(pending.len ())}"
  ()
```

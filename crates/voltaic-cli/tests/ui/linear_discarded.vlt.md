# A linear value discarded with `_`

`_` binds nothing, so it discards a linear value without consuming it. Rust's
`#[must_use]` would only warn; Voltaic refuses.

```voltaic
@linear
data Transaction
  id u32

begin : u32 -> Transaction
begin id = Transaction {
  id,
}

main : ()
main =
  _ = begin 1
  ()
```

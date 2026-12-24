# A `?` while a linear value is held

Every exit comes after the value is consumed, and a `?` is an exit. The `?` on `parse`
returns early while `tx` is still held, so the path that propagates the failure drops it.
The diagnostic names the `?`.

```voltaic
@linear
data Transaction
  id u32

  commit : Self -> u32
  commit =
    Transaction { id = id_local } = it
    id_local

parse : &str -> Result u32 String
parse text =
  | text.is_empty () = Err $ "empty".to_string ()
  | _                = Ok 7

transfer : u32 -> &str -> Result u32 String
transfer id text =
  tx = Transaction {
    id,
  }
  amount = (parse text)?
  Ok $ amount + tx.commit ()

main : ()
main =
  outcome = transfer 1 "x"
  println! \-> "{outcome | ?}"
  ()
```

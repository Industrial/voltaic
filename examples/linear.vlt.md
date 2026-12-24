# Linear types

`@linear` above a `data` makes every value of the type an obligation: on every path it is
passed by value to a function that takes it, returned, or destructured by a pattern.
Voltaic checks that, since rustc cannot (Rust lets any value drop), and the Rust it writes
is the unmarked program's plus `#[must_use]` on the type. The type's own members `commit`
and `rollback` end the obligation by destructuring the value.
[Doc 90 §11](<../docs/90 - 92 - The Charter Reversal.md>) records the ruling.

```voltaic
@linear
@derive Debug
data Transaction
  id u32

  -- The type's own members end the obligation, by destructuring the value.
  commit : Self -> u32
  commit =
    Transaction {
      id = id_local,
    } = it
    println! \-> "commit {id_local}"
    id_local

  rollback : Self -> ()
  rollback =
    Transaction {
      id = id_local,
    } = it
    println! \-> "rollback {id_local}"
    ()
```

A borrow does not consume: `peek` takes `&Transaction`.

```voltaic
peek : &Transaction -> u32
peek tx = tx.id
```

Returning the value hands the obligation to the caller.

```voltaic
opened : u32 -> Result Transaction String
opened id =
  | id == 0 = Err $ "no account 0".to_string ()
  | _       = Ok $ Transaction {
    id,
  }
```

Every exit comes after the transaction is consumed: the `?` comes before the transaction
exists, the early `return` follows `rollback`, and the tail hands it to `commit`.

```voltaic
transfer : u32 -> u32 -> Result u32 String
transfer id amount =
  tx = (opened id)?
  | amount > 100 =
    tx.rollback ()
    return Err $ "over the limit".to_string ()
  println! \-> "checked {(peek (&tx))}"
  Ok $ tx.commit ()

main : ()
main =
  first  = transfer 1 50
  second = transfer 2 500
  third  = transfer 0 5
  println! \-> "{first | ?}"
  println! \-> "{second | ?}"
  println! \-> "{third | ?}"
  ()
```

# A linear value passed to generic code

Generic code cannot promise to consume what it receives, so passing a linear value to a
generic parameter is refused, naming the parameter.

```voltaic
@linear
data Transaction
  id u32

keep : a -> ()
keep item = ()

main : ()
main =
  tx = Transaction {
    id = 1,
  }
  keep tx
  ()
```

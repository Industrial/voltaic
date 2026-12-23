# io in a const

`loud` prints, so its row carries `io`, and a const cannot perform it.

```voltaic
loud : u32 -> u32
loud n =
  println! \-> "{n}"
  n

const LOUD : u32 = loud 3

main : ()
main =
  println! \-> "{LOUD}"
  ()
```

# Labels out of order

Labels follow the declared order and never move an argument. `to:` written first is
refused, naming the parameter this position is.

```voltaic
transfer : u64 -> u64 -> u64
transfer from to = from + to

main : ()
main =
  sum = transfer to: 2 from: 1
  println! \-> "{sum}"
  ()
```

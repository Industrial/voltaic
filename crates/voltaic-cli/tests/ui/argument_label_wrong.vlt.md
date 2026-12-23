# A label naming no parameter

A label names the parameter at its position. `transfer` has no parameter `from_account`,
so the label is refused, naming the one it has.

```voltaic
transfer : u64 -> u64 -> u64
transfer from to = from + to

main : ()
main =
  sum = transfer from_account: 1 to: 2
  println! \-> "{sum}"
  ()
```

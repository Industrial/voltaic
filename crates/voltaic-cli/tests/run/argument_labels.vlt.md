# argument_labels

#148, run. A call may label its arguments with the callee's parameter names.
Each label is checked against the name the definition binds at that
position and then erased, so the Rust is a plain positional call. Labels
follow the declared order, any subset may be written, and a partial
application is labelled the same way. The arguments are evaluated in the
order written, which the `probe` lines show.

```voltaic
probe : u64 -> u64
probe n =
  println! \-> "probe {n}"
  n

transfer : u64 -> u64 -> u64 -> u64
transfer from to amount = from * 100 + to * 10 + amount

scaled : u64 -> u64 -> u64
scaled factor n = factor * n

main : ()
main =
  every  = transfer from: 1 to: 2 amount: 3
  some   = transfer 4 to: 5 6
  order  = transfer from: (probe 7) to: (probe 8) amount: (probe 9)
  triple = scaled factor: 3
  twelve = triple 4
  println! \-> "{every} {some} {order} {twelve}"
  ()
```

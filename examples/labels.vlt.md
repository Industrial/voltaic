# Labelled arguments

A label is a parameter's name glued to a `:`, as in `transfer from: 1 to: 2 amount: 3`. It
is checked against the definition and then erased, so the Rust is a plain positional call.
Any subset of the arguments may be labelled, and a partial application is labelled the
same way.

```voltaic
transfer : u64 -> u64 -> u64 -> u64
transfer from to amount = from * 100 + to * 10 + amount

scaled : u64 -> u64 -> u64
scaled factor n = factor * n

main : ()
main =
  every  = transfer from: 1 to: 2 amount: 3
  some   = transfer 4 to: 5 6
  triple = scaled factor: 3
  twelve = triple 4
  println! \-> "{every} {some} {twelve}"
  ()
```

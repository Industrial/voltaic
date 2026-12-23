# The retired `for`

Voltaic deleted `for`. Doc 87 §5.6 makes `loop` the only imperative loop: `for x in e` is
`mut it = e.into_iter ()`, then a `loop` whose first statement is `Some x = it.next ()
else break`. The parser folds that shape back into the node `for` built, so the Rust is
the same `for x in e`.

With the keyword gone `for` is an ordinary name, and the line below would otherwise read
as an application of `for`. So `for`, a name and then `in` at the start of a statement is
`VLT0118` and names the replacement. A binding named `for` is untouched, which the first
line of the body pins: it reports nothing.

```voltaic
total : Vec i64 -> i64
total xs =
  for = 0
  for x in xs
    println! \-> "{x}"
  for
```

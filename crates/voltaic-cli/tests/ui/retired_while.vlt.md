# The retired `while`

Voltaic deleted `while`. Doc 87 §5.6 makes `loop` the only imperative loop: `while c` is a
`loop` whose first statement is the row `| not (c) =` and `break`, and `while e is p` is a
`loop` whose first statement is the binding `p = e else break`. The emitter folds both
back to Rust's `while` and `while let`, so the output did not change.

With the keyword gone `while` is an ordinary name, and the line below would otherwise fail
on whichever token stops the expression. So `while` at the start of a statement, followed
by anything but `=`, `:=` or `:`, is `VLT0118` and names the replacement. A binding named
`while` is untouched, which the first line of the body pins: it reports nothing.

```voltaic
countdown : u64 -> u64
countdown n =
  while = n
  mut i = while
  while i > 0
    i -= 1
  i
```

# The retired `if`

Voltaic deleted `if`. Doc 87 §5.7 makes the ladder the only conditional: `if c` is the row
`| c =`, each `else if d` is a further row `| d =`, and `else` is the row `| _ =`. At
statement position the rows stand where the `if` stood; as a value they are indented under
`x =`. The parser folds the rows into the node `if` produced, so the output did not
change.

With the keyword gone `if` is an ordinary name, and the line below would otherwise fail on
whichever token stops the expression. So `if` at the start of a statement or a binding's
value, followed by anything but `=`, `:=` or `:`, is `VLT0118` and names the replacement.
A binding named `if` is untouched, which the first line of the body pins: it reports
nothing.

```voltaic
clamp : u64 -> u64
clamp n =
  if = n
  mut i = if
  if i > 9
    i := 9
  i
```

# The retired `&&`, `||` and prefix `!`

Voltaic 4 writes the logical operators as words, `and`, `or` and `not` (#506). Each symbol
is `VLT0118`, and `voltaic migrate` respells it.

```voltaic
both : bool -> bool -> bool
both a b = a and b

either : bool -> bool -> bool
either a b = a or b

neither : bool -> bool
neither a = not a
```

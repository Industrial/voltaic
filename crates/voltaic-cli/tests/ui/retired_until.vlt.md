# The retired `until`

`until` is deleted. `while` and `until` both became a `loop` whose first statement leaves,
so a negated pattern test, which `until` could not lower, needs no special case.

```voltaic
main : ()
main =
  until .pop queue is Some v
    println! \-> "{v}"
```

# statement_receiver_modes

A mutating use inside a statement makes an unsigned receiver `&mut self`.

Industrial/voltaic#198. `infer_mode` walked a binding's value only when the
binding had an `else` tail, and never walked an `if` condition, so the only
`&mut self` use in `twice` and in `over_three` raised nothing. Both were
emitted with `&self` and rustc rejected them as E0596 at the call to `bump`.
Doc 97 section 10.49 recorded the binding half when `guard` was deleted.

```voltaic
data Counter
  value u32

  bump =
    value += 1
    value

  twice =
    first = it.bump ()
    first + value

  over_three =
    | it.bump () > 2 = true
    | _                = false

main : ()
main =
  mut c = Counter {
    value = 1,
  }
  println! \-> "{(&mut c).twice ()}"
  println! \-> "{(&mut c).over_three ()}"
  ()
```

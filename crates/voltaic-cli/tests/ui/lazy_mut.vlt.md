# A `mut` lazy binding

A local `@lazy` binding is computed once and then read, so `mut` on it is refused.

```voltaic
main : ()
main =
  @lazy
  mut count = 1 + 2
  println! "{count}"
  ()
```

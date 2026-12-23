# A document with nothing to report

A `main` that prints one number. `check.rs` opens it and checks that Lattice publishes no diagnostic and that rustc, which answers after it, confirms the empty verdict.

```voltaic
main : ()
main =
  println! \-> "{1}"
  ()
```

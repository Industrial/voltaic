# conflict

A program rustc rejects: `f` is declared to return `bool` but its body is `n + 1`, a `u64`. The watch test swaps it in for `clean.vlt.md` and expects the diagnostic to name this file.

```voltaic
f : u64 -> bool
f n = n + 1

main : ()
main =
  println! \-> "{(f 1)}"
  ()
```

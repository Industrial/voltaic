# A malformed bound clause

A `=>` on a signature line that is not a bound clause. `T: Into<String>` is the commonest
shape of bound in Rust and the `=>` clause cannot read it, so the help names the
restriction and points at `given <…>`, the verbatim generic list, rather than reporting
the token. [Doc 78](<../../../../docs/78 - 84 - The Binder Escape Hatch.md>) is the
design.

```voltaic
shout : Into<String> t => t -> String
shout x = .into x

main : ()
main =
  println! \-> "{(shout "hi")}"
  ()
```

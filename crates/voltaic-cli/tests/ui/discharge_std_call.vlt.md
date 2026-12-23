# `else` on a standard-library call

VLT0701 on a function of the standard library: Lattice has no signature for
`std::env::var`, so `else` has nothing to read, and the help names `.unwrap_or` and a
written type as the two ways to say it.

```voltaic
main : ()
main =
  home = (std::env::var "HOME" else "none".to_string ())
  println! \-> "{home}"
  ()
```

# A `mut` only the standard library's signatures prove

[#697](<../../../../../docs/142 - 142 - The Turn to Voltaic 4.md#42-per-crate-at-its-crossing-commit>):
the test runs this page beside `std-sig.txt`, a standard-library sidecar cut down to
`str.chars` and `Chars.next`, laid out as `target/voltaic/sigs` beside a `Cargo.lock`. With
that sidecar the inference makes `chars` mutable from `chars.next ()`; without it, as on a
clean clone's bootstrap, it does not, so `mut chars` stays written. `mut out` stays too:
without the sidecar only `Some out` gives `out` a type, and since errors propagate by
default (#513) the walk that proves a `mut` leaves the prelude's constructors untyped in a
file whose functions are all signed.

```voltaic
unescaped : &str -> Option String
unescaped written =
  mut out   = String::with_capacity $ written.len ()
  mut chars = written.chars ()
  loop
    Some ch = chars.next () else break
    | ch != '\\' = out.push ch
    | _          =
      | chars.next () is Some 'n' = out.push '\n'
      | _                         =
        return None
  Some out

main =
  print "{(unescaped "ab").is_some ()}"
```

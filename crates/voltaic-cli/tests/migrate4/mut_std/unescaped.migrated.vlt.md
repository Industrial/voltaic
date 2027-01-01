# A `mut` only the standard library's signatures prove

[#697](<../../../../../docs/142 - 142 - The Turn to Voltaic 4.md#42-per-crate-at-its-crossing-commit>):
the test runs this page beside `std-sig.txt`, a standard-library sidecar cut down to
`std::env::args` and `Args.next`, laid out as `target/voltaic/sigs` beside a `Cargo.lock`.
With that sidecar the inference makes `args` mutable from `args.next ()`; without it, as on
a clean clone's bootstrap, it does not, so `mut args` stays written. The cursor is stepped once before its loop, so
the parser does not fold the loop into a `for`, which has no binding to be `mut`. `mut out` goes: its
`push_str` makes it mutable with or without the sidecar, since a `String::with_capacity`
shows its type
([#518](<../../../../../docs/140 - 141 - What Is Implicit.md#44-the-migrator>)).

```voltaic
joined : usize -> String
joined n =
  out      = String::with_capacity n
  mut args = std::env::args ()
  _        = args.next ()
  loop
    Some arg = args.next () else break
    out.push_str (&arg)
  out

main =
  print "{(joined 8).len () > 0}"
```

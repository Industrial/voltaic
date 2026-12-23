# A macro definition

A macro definition, which Voltaic cannot write: the inline `rust` block is the route.
`docs/GRAMMAR.md` grades it `UNREACHABLE`, and the fixture is asserted to still fail, so a
later spelling for macros would turn it into a pass and the inventory would notice.

```voltaic
macro twice
  ($e:expr) => { $e + $e }

main : ()
main =
  println! \-> "{1}"
  ()
```

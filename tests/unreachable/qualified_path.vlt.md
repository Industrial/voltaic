# A qualified path

A qualified path, `<T as Trait>::f`, which Voltaic cannot write: doc 141 §13 Q1 gives it no
spelling in 4.0, and a `rust` block is the route. `docs/GRAMMAR.md` grades it
`UNREACHABLE`, and the fixture is asserted to still fail, so a later spelling would turn it
into a pass and the inventory would notice.

```voltaic
main =
  n = <u8 as Default>::default!
  print "{n}"
```

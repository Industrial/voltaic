# comprehension_containers

Braces choose the container of a comprehension (#314): `{..}` a BTreeSet,
`{k: v ..}` a BTreeMap, and an ascription overrides the default.

```voltaic
main =
  xs   = [3, 1, 3, 2]
  seen = {c | c in xs}
  print "{(.len seen)}"
  print "{seen | ?}"
  ages = {n: n * 10 | n in xs, n > 1}
  print "{ages | ?}"
  hashed = {c | c in xs} : std::collections::HashSet i32
  print "{(.len hashed)}"
```

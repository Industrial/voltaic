# An inner shadow after a `return` guard

`shadow_rename` before `return` ([doc 141 §7.2](<../../../../../docs/141 - Names, Records and Declarations.md#72-return-culled-by-the-owners-ruling-of-2026-12-28>)):
the `return` rewrite moves the rest of the body under the row that lets it run, one scope
deeper. `mut label` shadows the outer `label` at the same depth, which binds in either
reading, so `shadow_rename` run first has nothing to rename, and the moved `mut label`
keeps its `mut`, which `mut`'s own gate then keeps, since unmarked it would assign. Run
after `return`, `shadow_rename` reads the moved binding as an inner shadow and renames it.
A plain `label = n * 2` in its place is left for a hand edit by `return` itself, in either
order (#775).

```voltaic
pick : Option u32 -> u32
pick found =
  label = 1
  Some n = found else return label
  mut label = n * 2
  label += 1
  label

main : ()
main =
  print "{(pick (Some 3))} {(pick None)}"
  ()
```

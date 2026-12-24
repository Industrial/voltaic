# `main` ending in a value returns it

The tail rule of [doc 139 §5.1](<../../../../docs/139 - Voltaic 4 Tokens.md#51-the-40-spelling-and-the-tail-rule>)
returns the value of a body's last line when that line is an expression, with no
exception for `main`. `found x` gives back an `Option`, so this `main` returns one, and
it is rustc that refuses it (`E0277`, `main` must return a type that implements
`Termination`), reported against `main`. Writing `_ = found x` makes the last line a
statement. The design's example is `map.insert k v`; a function of this file's own
stands in for it so the case needs no standard-library signatures.

```voltaic
found : i32 -> Option i32
found n = Some n

main =
  x = 1
  found x
```

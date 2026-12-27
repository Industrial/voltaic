# A `with` binding beside a lambda

`lambda` before `with` ([doc 141 §10](<../../../../../docs/141 - Names, Records and Declarations.md#10-order-and-commutation-within-this-area>)):
`with v = o.map` becomes a lambda, and `with` writes it in the 4.0 spelling, so `lambda`,
which drops the backslash of `\x ->` in `bump`, has nothing of `with`'s to drop after it.

```voltaic
scale : Option i32 -> Option i32
scale o =
  with v = o.map
  v * 2

bump : Option i32 -> Option i32
bump o = o.map (\x -> x + 1)

main : ()
main =
  print "{(scale (Some 2)):?} {(bump (Some 2)):?}"
  ()
```

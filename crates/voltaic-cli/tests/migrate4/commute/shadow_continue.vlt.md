# An inner shadow after a `continue` guard

`shadow_rename` before `continue` ([doc 141 §7.1](<../../../../../docs/141 - Names, Records and Declarations.md#71-continue-culled-q19>)):
the loop body binds a new `label` with `mut` over the outer one, which binds in either
reading, and `mut`'s own rewrite later deletes the `mut`, after which it would assign, so
the shadow is renamed. Here the order does not change the result: either way the inner
`label` is renamed and the rest of the body moves under the guard. A bare `label = n` would
already assign to the outer `label` in 4.0's reading, and is left as it is (#775).

```voltaic
labels : Vec u32 -> u32
labels items =
  label     = 0
  mut total = 0
  mut it = items.into_iter ()
  loop
    Some n = it.next () else break
    | n == 3 = continue
    mut label = n
    total += label
  total + label

main : ()
main =
  print "{(labels ([1, 2, 3, 4].to_vec ()))}"
  ()
```

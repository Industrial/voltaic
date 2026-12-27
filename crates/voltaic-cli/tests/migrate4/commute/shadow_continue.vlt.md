# An inner shadow after a `continue` guard

`shadow_rename` before `continue` ([doc 141 §7.1](<../../../../../docs/141 - Names, Records and Declarations.md#71-continue-culled-q19>)):
moving the loop body one scope deeper puts `label = n` over an outer `label`, which 4.0
reads as an assignment, so the shadow is renamed first. Here the order does not change the
result: either way the inner `label` is renamed and the rest of the body moves under the
guard.

```voltaic
labels : Vec u32 -> u32
labels items =
  label     = 0
  mut total = 0
  mut it = items.into_iter ()
  loop
    Some n = it.next () else break
    | n == 3 = continue
    label = n
    total += label
  total + label

main : ()
main =
  print "{(labels ([1, 2, 3, 4].to_vec ()))}"
  ()
```

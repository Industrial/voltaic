# A `continue` guard written with `!`

`words` before `continue` ([doc 141 §10](<../../../../../docs/141 - Names, Records and Declarations.md#10-order-and-commutation-within-this-area>)):
the restructured guard is to be written with `not`. Here the order does not change the
result: either way the guard that `continue` writes ends with `not` in place of `!`.

```voltaic
evens : Vec u32 -> u32
evens items =
  mut total = 0
  mut it = items.into_iter ()
  loop
    Some n = it.next () else break
    | !(n % 2 == 0) = continue
    total += n
  total

main : ()
main =
  print "{(evens ([1, 2, 3, 4].to_vec ()))}"
  ()
```

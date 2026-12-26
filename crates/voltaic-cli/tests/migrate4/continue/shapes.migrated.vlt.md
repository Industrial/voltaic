# The `continue` shapes

Shape A twice in a row, the first with a `$` in its value, shape B with a row that breaks
and a row that continues after a statement, an arm whose whole body is `continue` (B′),
and one shape C site, nested inside an arm, which the rewrite leaves for a hand edit.

```voltaic
guards : Vec (Option u32) -> u32
guards items =
  mut total = 0
  mut it = items.into_iter ()
  loop
    Some item = it.next () else break
    | (item.or $ None) is Some value =
      | value.checked_mul 2 is Some doubled =
        total += doubled
  total

ladder : Vec u32 -> u32
ladder items =
  mut total = 0
  mut it = items.into_iter ()
  loop
    Some n = it.next () else break
    | n == 99    =
      break
    | n % 2 == 0 =
      total += 100
      ()
    | _ =
      | n == 7 = ()
      | _ =
        total += n
  total

nested : Vec u32 -> u32
nested items =
  mut total = 0
  mut it = items.into_iter ()
  loop
    Some n = it.next () else break
    | n > 10 =
      | n > 20 =
        continue
      total += 1000
    total += n
  total

main : ()
main =
  options = [Some 1, None, Some 3].to_vec ()
  numbers = [1, 2, 7, 5, 99, 3].to_vec ()
  sizes   = [1, 15, 25].to_vec ()
  println! \-> "{(guards options)} {(ladder numbers)} {(nested sizes)}"
  ()
```

# loop_without_continue

#526, run. Voltaic 4 has no `continue`: a loop body that skips the rest of an iteration
puts the rest under the condition that lets it run
([doc 141 §7.1](<../../../../docs/141 - Names, Records and Declarations.md#71-continue-culled-q19>)).
Each loop below prints once per iteration that reaches its end, so a skipped iteration
shows as a missing line: shape A, a pattern test as a ladder row with the rest under it;
shape B, a ladder whose rows exit with the rest as its `| _ =` row; and shape B′, a row
whose whole body was `continue`, now `()`.

```voltaic
shape_a : Vec (Option u32) -> ()
shape_a items =
  mut it = items.into_iter ()
  loop
    Some item = it.next () else break
    | item is Some value =
      | value.checked_mul 2 is Some doubled = print "a {doubled}"

shape_b : Vec u32 -> ()
shape_b items =
  mut it = items.into_iter ()
  loop
    Some n = it.next () else break
    | n == 99    =
      break
    | n % 2 == 0 =
      print "b skips {n}"
      ()
    | _          = print "b {n}"

shape_b_prime : Vec u32 -> ()
shape_b_prime items =
  mut it = items.into_iter ()
  loop
    Some n = it.next () else break
    | n == 7 = ()
    | _      = print "b' {n}"

main =
  options = [Some 1, None, Some 3].to_vec ()
  shape_a options
  numbers = [1, 2, 5, 99, 3].to_vec ()
  shape_b numbers
  sevens = [7, 8, 7, 9].to_vec ()
  shape_b_prime sevens
```

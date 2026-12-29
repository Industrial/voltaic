# A `continue` that is the last thing its iteration runs

Shape C sites whose `continue` nothing in the iteration follows: a row of the loop body's last
ladder whose other rows fall through, the same row with `| _ =` already, and a row of a ladder
nested in such a row. Each `continue` is written `()`. The last loop's `continue` has more of
the iteration after its ladder, so it is left for a hand edit.

```voltaic
kept : Vec i64 -> i64
kept xs =
  total = 0
  mut it = xs.into_iter ()
  loop
    Some x = it.next () else break
    | x < 0  =
      continue
    | x > 10 = total += 10
    | _      = total += x
  total

nested : Vec i64 -> i64
nested xs =
  total = 0
  mut it = xs.into_iter ()
  loop
    Some x = it.next () else break
    | x % 2 == 0 =
      | x > 4 =
        continue
      | _     = total += x
    | _          = total -= 1
  total

left : Vec i64 -> i64
left xs =
  total = 0
  mut it = xs.into_iter ()
  loop
    Some x = it.next () else break
    | x > 0 =
      | x > 4 =
        continue
      total += 1
    total += x
  total

main =
  xs = vec 1 (-2) 3 12 6 8
  a  = kept $ xs.clone ()
  b  = nested $ xs.clone ()
  print "{a} {b} {(left xs)}"
```

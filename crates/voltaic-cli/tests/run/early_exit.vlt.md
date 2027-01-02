# early_exit

Voltaic 4 has no `return` (#526), and each early exit is written another way, as
[doc 141 §7.2](<../../../../docs/141 - Names, Records and Declarations.md#72-return-culled-by-the-owners-ruling-of-2026-12-28>)
records. A guard that falls back is a ladder row on its pattern test with the fallback under
`| _ =`; a ladder whose rows exit takes the rest of the body as its `| _ =` row; a value found
inside a loop leaves it with `break v`, the loop being the function's last expression; and an
exit from deeper still is `break 'done v` out of the body labelled `f x = 'done`. `return` is a
name again, so a local may be called it.

```voltaic
doubled_head : Vec u32 -> u32
doubled_head xs =
  | xs.first! is Some head = *head * 2
  | _                      = 0

clamped : u32 -> u32
clamped n =
  | n > 100 = 100
  | n == 0  = 1
  | _       =
    m = n + 1
    m * 2

first_over : Vec u32 -> u32 -> Option u32
first_over xs floor =
  it = xs.into_iter!
  loop
    Some x = it.next! else break None
    | x > floor =
      break Some x

scan : Vec (Vec u32) -> u32
scan rows = 'done
  outer = rows.into_iter!
  loop
    Some row = outer.next! else break
    inner = row.into_iter!
    loop
      Some x = inner.next! else break
      | x == 7 =
        break 'done x * 10
  0

main =
  print "{(doubled_head (vec 4 5))} {(doubled_head Vec.new!)}"
  print "{(clamped 500)} {(clamped 0)} {(clamped 9)}"
  print "{((first_over (vec 1 8 3) 5).unwrap_or 0)} {((first_over (vec 1 2) 5).unwrap_or 0)}"
  print "{(scan (vec (vec 1 2) (vec 3 7)))} {(scan (vec (vec 1)))}"
  return = clamped 3
  print "{return}"
```

# An inner shadow beside an inner `:=`

`shadow_rename` before `reassign` ([doc 142 §3.3](<../../../../../docs/142 - 142 - The Turn to Voltaic 4.md#33-commutation-table>)):
`grow` assigns the outer `best` from the loop body with `:=` and, in the guard below,
binds a new `best` over it. Renamed first, the inner binding keeps its 3.x meaning when
`:=` becomes `=`. In the other order `reassign` writes `best = n * 3` in the loop first,
and `shadow_rename` then reads that assignment as one more inner binding to rename.

```voltaic
grow : i64 -> i64
grow n =
  mut best = 1
  loop
    best := n * 3
    | best > 10 =
      break
  | n > 0 =
    best = n * 2
    print "{best}"
  best

main : ()
main =
  print "{(grow 3)}"
  ()
```

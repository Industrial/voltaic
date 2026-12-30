# An inner shadow beside an inner `:=`

`shadow_rename` before `reassign` ([doc 142 §3.3](<../../../../../docs/142 - 142 - The Turn to Voltaic 4.md#33-commutation-table>)):
`grow` assigns the outer `best` from the loop body with `:=` and, in the guard below,
binds a new `best` over it with `mut`, which binds in either reading, so it is renamed.
Since `shadow_rename` reads an inner `=` the way 4.0 does (#775), the `best = n * 3`
`reassign` writes is an assignment to it as well, and is left as it is, so the two orders
now write the same text; one run in the reverse order is still refused by the ledger.

```voltaic
grow : i64 -> i64
grow n =
  mut best = 1
  loop
    best := n * 3
    | best > 10 =
      break
  | n > 0 =
    mut best = n * 2
    print "{best}"
  best

main : ()
main =
  print "{(grow 3)}"
  ()
```

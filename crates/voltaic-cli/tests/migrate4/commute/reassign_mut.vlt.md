# An inner `:=` that keeps a `mut`

`reassign` before `mut` ([doc 142 §3.3](<../../../../../docs/142 - 142 - The Turn to Voltaic 4.md#33-commutation-table>)):
the inner assignment is the use that keeps `last` mutable. Here the order does not change
the result: the inference reads `:=` and `=` alike as that use, so `mut` deletes the same
written `mut`s, which it supplies, before or after `reassign`.

```voltaic
last_of : &[i64] -> i64
last_of xs =
  mut last = 0
  mut i    = 0
  loop
    | i >= xs.len () =
      break
    last := xs[i]
    i += 1
  last

main : ()
main =
  print "{(last_of (&[1, 2, 3]))}"
  ()
```

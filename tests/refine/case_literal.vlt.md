# A skipped literal arm

A skipped literal arm says the scrutinee is not that literal.

```voltaic
share : i64 -> i64 -> i64
share total (parts where parts != 0) = total / parts

per_head : i64 -> i64 -> i64
per_head total n =
  | n is 0 = 0
  | _      = share total n

main : ()
main =
  println! \-> "{(per_head 12 0)} {(per_head 12 4)}"
  ()
```

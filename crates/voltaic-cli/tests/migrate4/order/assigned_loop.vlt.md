# An assignment that reads as a shadow once it is respelled

`shadow_rename` before `reassign` ([doc 142 §3.1](<../../../../../docs/142 - 142 - The Turn to Voltaic 4.md#31-the-default-pass>)):
the loop assigns the outer `x` with `:=`, and there is no shadow to rename, so in order
`shadow_rename` changes nothing and `reassign` writes `x = n`, and `f` still returns `n`.
Run the other way, `reassign` writes `x = n` first and `shadow_rename` reads it as a 3.x
shadow, renames it `x_inner`, and `f` returns 1. The migrator refuses that second run,
naming both rewrites, rather than writing it.

```voltaic
f : i64 -> i64
f n =
  mut x = 1
  loop
    x := n
    break
  x

main : ()
main =
  print "{(f 5)}"
  ()
```

# A written `&mut` whose binding stays `mut`

`borrow` before `mut` ([doc 142 §3.3](<../../../../../docs/142 - 142 - The Turn to Voltaic 4.md#33-commutation-table>)):
`grow $ &mut ys` is the use that keeps `ys` mutable. Run after `borrow`, `mut` reads the
inferred `&mut` as the mutating use it is, and the binding keeps its `mut`.

```voltaic
grow : &mut Vec i64 -> ()
grow ys = ys.push 1

main : ()
main =
  mut ys : Vec i64 = Vec::new ()
  grow $ &mut ys
  print "{(ys.len ())}"
  ()
```

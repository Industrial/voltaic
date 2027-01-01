# A written `&mut` and the `mut` of its binding

`borrow` before `mut` ([doc 142 §3.3](<../../../../../docs/142 - 142 - The Turn to Voltaic 4.md#33-commutation-table>)):
`grow $ &mut ys` is the use that keeps `ys` mutable. Run after `borrow`, `mut` reads the
binders #514 records as lent `&mut`, by the owner's ruling of 2027-01-01 on #518, and deletes
the `mut` as it does when it runs first, so the two orders write the same text.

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

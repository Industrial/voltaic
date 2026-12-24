# `&` the `borrow` rewrite deletes, and one it keeps

[Doc 141 §6.4](<../../../../../docs/140 - 141 - What Is Implicit.md#64-the-migrator>): the
`&` and `&mut` written before arguments to parameters of this file typed `&[i64]` and
`&mut Vec i64` go, with the parentheses they leave redundant, because #514 infers each from
the parameter type. `size (&ys)` keeps its `&`: `size` takes a type variable, which the
inference never borrows for.

```voltaic
head : &[i64] -> i64
head ys = ys[0]

grow : &mut Vec i64 -> ()
grow ys = ys.push 1

size : &a -> usize
size _ = 1

main =
  mut ys : Vec i64 = Vec::new ()
  grow $ &mut ys
  print "{(head (&ys))} {(size (&ys))}"
```

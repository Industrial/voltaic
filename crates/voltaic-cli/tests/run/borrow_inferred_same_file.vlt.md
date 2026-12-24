# borrow_inferred_same_file

#514, run (doc 141 §6.2). An argument written bare to a parameter of this file typed `&T`
or `&mut T` is borrowed from the parameter type: `head(&ys)`, `grow(&mut ys)`, and `ys`
becomes `let mut` from the borrow it is lent (#518). The bindings are typed, which is what
settles their type before the call does.

```voltaic
head : &[i64] -> i64
head ys = ys[0]

grow : &mut Vec i64 -> ()
grow ys = ys.push 1

main =
  ys : Vec i64 = Vec::new ()
  grow ys
  print "{(head ys)} {ys.len ()}"
```

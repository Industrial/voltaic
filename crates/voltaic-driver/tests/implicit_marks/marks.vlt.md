# marks

What the language server's inlay hints show (doc 141 §2), one of each: `grow` borrows `xs`
`&mut` and `head` borrows it `&` (#514), `xs` and `n` are made `mut` (#518), and the closure
`adder` returns is made `move` (#519). `kept` is written `mut` and gets no hint.

```voltaic
head : &Vec i32 -> i32
head ys = ys[0]

grow : &mut Vec i32 -> ()
grow ys = ys.push 1

adder : i32 -> impl Fn(i32) -> i32
adder k = (x -> x + k)

main =
  xs : Vec i32 = Vec::new ()
  grow xs
  n = head xs
  n += 1
  mut kept = 0
  kept += 1
  print "{n} {kept}"
```

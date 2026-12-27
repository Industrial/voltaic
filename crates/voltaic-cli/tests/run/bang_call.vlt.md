# bang_call

#509, run. A `!` glued after a name, a path, a `.member` or a closing `)` is a call with
no arguments: [doc 139 §6.1](<../../../../docs/139 - Voltaic 4 Tokens.md#61-the-40-spelling-and-the-lexing-rule>).
It ends the call, so `assert_eq c.count! 3` passes two arguments, which `c.count ()` in
that place could not say. A field holding a closure is called through brackets,
`(s.on_click)!`, an index after a `.member`'s call needs none, and a bare function's call
is indexed through brackets.

```voltaic
data Counter
  count u64

  bump : &mut Self -> ()
  bump =
    count += 1
    ()

  current : &Self -> u64
  current = count

data Button
  on_click (fn() -> u64)

answer : u64
answer = 42

items : Vec u64
items = vec 5 6 7

main : ()
main =
  mut c = Counter {
    count = 0,
  }
  c.bump!
  c.bump!
  assert_eq c.current! 2
  print "count {c.current!}"
  xs          = vec 1 2 3
  total : u64 = xs.iter!.copied!.sum!
  print "{total}"
  s = Button {
    on_click = \-> 7,
  }
  print "{(s.on_click)!}"
  print "{answer!}"
  empty = String::new!
  print "{empty.len!}"
  first = (items!)[0]
  print "{first}"
  cells = std::cell::RefCell::new $ vec 1 2
  cells.borrow_mut![0] := 9
  print "{cells.borrow![0]}"
  ()
```

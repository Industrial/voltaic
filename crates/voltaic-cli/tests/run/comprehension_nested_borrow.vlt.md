# comprehension_nested_borrow

#657. Nested generators may draw from the same borrowed local. Only the
inner closures are `move`, to carry the names drawn outside them; the
outermost borrows, so the local is still there for the inner source and
for whatever follows the comprehension.

```voltaic
main : ()
main =
  xs    = [1, 2, 3] : Vec u32
  pairs = [(a, b) | a in xs.iter (), b in xs.iter (), a < b]
  print "{pairs | ?}"
  sums = [**a + *b | (a, _) in pairs.iter (), b in xs.iter ()]
  print "{sums.len ()}"
  seen = {a * b | a in xs.iter (), b in xs.iter ()}
  print "{seen | ?}"
  spread = par [a * 10 + b | a in xs.clone (), b in xs.iter ()]
  print "{spread | ?}"
  print "{xs.len ()} {pairs.len ()}"
  ()
```

# mut_inferred_method

#518, run (doc 141 §4.2 source 5). A method that takes `&mut self` makes its receiver's
binding `let mut`: `Vec::push` from the collections' table, and `Iterator::next` from the
std trait rows of #681, through a cursor a 3.x program wrote `mut it = …`. The cursor is
stepped once before its loop, so the parser does not fold the loop into a `for`, which has no
binding to be `mut` (the parser folds a cursor written without `mut` since the migrator's
cursor rewrite, doc 140 §4.4).

```voltaic
count_words : &str -> usize
count_words text =
  it = text.split_whitespace ()
  n  = it.next ().map_or 0 (_ -> 1)
  loop
    Some _ = it.next () else break
    n += 1
  n

main =
  xs = Vec::new ()
  xs.push 3
  xs.push 4
  print "{(count_words "a b c")} {xs.len ()}"
```

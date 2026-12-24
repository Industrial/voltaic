# mut_inferred_method

#518, run (doc 141 §4.2 source 5). A method that takes `&mut self` makes its receiver's
binding `let mut`: `Vec::push` from the collections' table, and `Iterator::next` from the
std trait rows of #681, through a cursor a 3.x program wrote `mut it = …`.

```voltaic
count_words : &str -> usize
count_words text =
  n  = 0
  it = text.split_whitespace ()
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

# `mut` the `mut` rewrite deletes, and one it keeps

[Doc 141 §4.4](<../../../../../docs/140 - 141 - What Is Implicit.md#44-the-migrator>): the
`mut` on a count raised by `+=` goes, because #518 infers it from its use. `mut spare`
stays: nothing mutates it, so the inference would not write it, and deleting it would change
the Rust. `mut xs` goes too: `Vec::new` shows its type without the standard library's
signatures, which a clean clone's bootstrap does not have
([#697](<../../../../../docs/142 - 142 - The Turn to Voltaic 4.md#42-per-crate-at-its-crossing-commit>)),
so its `push` makes it mutable on that bootstrap too. Both cursors' `mut it` go: the parser folds a
cursor and its `loop` into one `for` with or without the `mut`, so the Rust has no binding for
it to change, and a second cursor of the same name at the same depth binds it anew. The cursor `words` in `longest` keeps its `mut`: its name is bound outside the
loop's block, where `words = e` without `mut` could be an assignment to it, so the parser does
not fold that loop without the `mut`, and deleting it would change the Rust.

```voltaic
count_words : &str -> usize
count_words text =
  mut n = 0

  mut it = text.split_whitespace ()
  loop
    Some _ = it.next () else break
    n += 1
  mut it = text.split ','
  loop
    Some _ = it.next () else break
    n += 1
  n

longest : &str -> usize
longest words =
  best = 0
  | not words.is_empty () =
    mut words = words.split_whitespace ()
    loop
      Some w = words.next () else break
      best := best.max (w.len ())
    ()
  best

main =
  mut xs = Vec::new ()
  xs.push 3
  mut spare = 1
  print "{(count_words "a b")} {(longest "a bcd")} {xs.len ()} {spare}"
```

# `mut` the `mut` rewrite deletes, and one it keeps

[Doc 141 §4.4](<../../../../../docs/140 - 141 - What Is Implicit.md#44-the-migrator>): the
`mut` on a count raised by `+=` goes, because #518 infers it from its use. `mut spare`
stays: nothing mutates it, so the inference would not write it, and deleting it would change
the Rust. `mut xs` stays as well: `Vec::push` makes it mutable only through the standard
library's signatures, which a clean clone's bootstrap does not have
([#697](<../../../../../docs/142 - 142 - The Turn to Voltaic 4.md#42-per-crate-at-its-crossing-commit>)). `mut it` stays too, though the compiler infers it
from `Iterator::next`: the migrator's own inference does not see the cursor's type, a gap
this fixture pins until it is closed.

```voltaic
count_words : &str -> usize
count_words text =
  mut n = 0

  mut it = text.split_whitespace ()
  loop
    Some _ = it.next () else break
    n += 1
  n

main =
  mut xs = Vec::new ()
  xs.push 3
  mut spare = 1
  print "{(count_words "a b")} {xs.len ()} {spare}"
```

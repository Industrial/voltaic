# `()` tails the `unit_tail` rewrite deletes, and a signature it keeps

[Doc 139 §5.4](<../../../../../docs/139 - Voltaic 4 Tokens.md#54-the-migrator-rewrite-migrate4unit_tail>):
the `()` after a binding, after `print` and after a call in a function that returns `()`
go, and so do the `: ()` signatures above equations with no parameters. `fill : ()` stays:
`fill` ends in `counts.insert`, which returns the `Option` it displaced, so without the
signature `fill` would return that `Option` and its Rust would change.

```voltaic
import std::collections::HashMap

remember : &mut HashMap (&str) i32 -> ()
remember counts =
  counts.insert "a" 1
  ()

fill : ()
fill =
  mut counts : HashMap (&str) i32 = HashMap::new ()
  counts.insert "b" 2
  ()

quiet : ()
quiet =
  x = 1
  ()

main : ()
main =
  mut counts : HashMap (&str) i32 = HashMap::new ()
  remember $ &mut counts
  fill ()
  quiet ()
  print "{(counts.len ())}"
  ()
```

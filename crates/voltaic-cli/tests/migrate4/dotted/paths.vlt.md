# Paths in the 3.x spelling

What `migrate4/dotted` respells: an import with a group, a module chain inside a string
hole, an associated function call, a variant in a pattern, a type in a
signature, a standard library path through modules and a type, and an associated
constant. The `::` inside the `rust` block and the one in the string's text are Rust or
prose, and stay.

```voltaic
import std::collections::{BTreeMap, BTreeSet}

module inner
  pub module deeper
    pub deep : u32
    deep = 7

data Shape
  = Circle u32
  | Square u32

area : Shape -> u32
area s =
  | s is Shape::Circle r = r * r * 3
  | s is Shape::Square n = n * n

named : &std::path::Path -> usize
named p = p.as_os_str ().len ()

rust
  fn helper() -> u32 { std::cmp::max(1, 2) }

main : ()
main =
  print "{inner::deeper::deep} and std::fs in prose"
  c = String::from "three"
  print "{c} {area $ Shape::Circle 2}"
  m : BTreeMap u32 u32 = BTreeMap::new ()
  s : BTreeSet u32     = BTreeSet::new ()
  print "{m.len ()} {s.len ()} {u8::MAX}"
  lock = std::sync::Mutex::new 5
  p    = std::path::Path::new "x"
  print "{lock.lock ().is_ok ()} {named p} {helper ()}"
  ()
```

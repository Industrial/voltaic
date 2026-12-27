# dotted_paths

#512, run. `.` reaches modules, types and associated items as well as fields and methods
([doc 141 §1](<../../../../docs/141 - Names, Records and Declarations.md#1-512--dotted-paths>)):
a chain of modules, a type's associated function and constant, a variant in a pattern, a
standard library path through modules and a type, and a unit struct whose associated
function and method are told apart by whether the member takes a receiver.

```voltaic
import std.collections.BTreeMap as Sorted

module inner
  pub module deeper
    pub deep : u32
    deep = 7

data Counter
  value u32

Counter.start : u32 -> Self
Counter.start n = Counter {
  value = n,
}

data Shape
  = Circle u32
  | Square u32

area : Shape -> u32
area s =
  | s is Shape.Circle r = r * r * 3
  | s is Shape.Square n = n * n

data Marker = Marker

Marker.make : Self
Marker.make = Marker

describe (it Marker) = "a marker"

main =
  print "{inner.deeper.deep}"
  c = Counter.start 3
  print "{c.value}"
  print "{area $ Shape.Circle 2} {area $ Shape.Square 3}"
  mut m : Sorted String u32 = Sorted.new!
  m.insert "one".to_string! 1
  print "{m.len!}"
  print "{u8.MAX}"
  v = Vec.new! : Vec u32
  print "{v.is_empty!}"
  lock = std.sync.Mutex.new 5
  print "{lock.lock!.is_ok!}"
  print "{Marker.make!.describe!} and {Marker.describe!}"
  print "{std.cmp.max 2 9}"
```

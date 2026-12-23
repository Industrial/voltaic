# members_std_receiver

A member that calls a `&mut self` method of the standard library on a field needs `&mut Self`, and Lattice infers it from the field's declared type (#647). `size`, `has` and `note` only read, so they stay `&Self`: `peek` and `noted` call them through a shared reference, which rustc would refuse otherwise.

```voltaic
import std::cell::Cell
import std::collections::HashMap

data Stack
  items (Vec i32)

  add : i32 -> ()
  add x =
    items.push x
    ()

  twice : i32 -> ()
  twice x =
    items.push $ x * 2
    ()

  pop : Option i32
  pop = items.pop ()

  clear : ()
  clear =
    items.clear ()
    ()

  sorted : ()
  sorted =
    items.sort ()
    ()

  size : usize
  size = items.len ()

data Log
  count (Cell u32)

  push : u32 -> ()
  push n =
    count.set $ count.get () + n
    ()

data Shelf
  stock (HashMap String u32)
  label String
  held  (Option u32)
  rows  (Vec (Vec u32))
  inner Stack
  log   Log

  put : &str -> u32 -> ()
  put name n =
    stock.insert (name.to_string ()) n
    ()

  has : &str -> bool
  has name = stock.contains_key name

  tag : &str -> ()
  tag suffix =
    label.push_str suffix
    ()

  claim : Option u32
  claim = held.take ()

  widen : u32 -> ()
  widen n =
    rows[0].push n
    ()

  deep : i32 -> ()
  deep x =
    inner.items.push x
    ()

  each : &[u32] -> ()
  each more =
    more.iter ().for_each (\n -> rows[0].push (*n))
    ()

  note : u32 -> ()
  note n =
    log.push n
    ()

peek : &Stack -> usize
peek s = s.size ()

noted : &Shelf -> bool
noted s =
  s.note 2
  s.has "bolt"

main : ()
main =
  mut s = Stack {
    items = Vec::new (),
  }
  s.add 3
  s.add 1
  s.add 2
  s.twice 2
  s.sorted ()
  top = s.pop ()
  print "{top | ?} {peek (&s)}"
  s.clear ()
  print "{peek (&s)}"
  mut shelf = Shelf {
    stock = HashMap::new (),
    label = "shelf".to_string (),
    held = Some 7,
    rows = vec! \-> Vec::new (),
    inner = s,
    log = Log {
      count = Cell::new 0,
    },
  }
  shelf.put "bolt" 5
  shelf.tag "-a"
  shelf.widen 1
  shelf.deep 9
  shelf.each $ &[2, 3]
  first = shelf.claim ()
  again = shelf.claim ()
  print "{noted (&shelf)} {shelf.label} {first | ?} {again | ?} {shelf.rows[0] | ?} {peek (&shelf.inner)} {shelf.log.count.get ()}"
  ()
```

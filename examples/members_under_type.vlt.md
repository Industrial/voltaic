# Members under their type

A line with a top-level `=` inside a `data` block is a member, and the type's fields are in
scope in it as bare names: `area = side * side`. Members lower to the receiver equations
of `members_receiver_twin.vlt.md`, which emits the same Rust.
[Doc 96](<../docs/96 - 98 - Structural Classes.md>) is the design.

```voltaic
data Square
  side f64

  area = side * side

  perimeter = 4.0 * side

data Counter
  value u32

  current = value

  bump =
    value += 1
    ()

  plus n = value + n

main : ()
main =
  s = Square {
    side = 2.0,
  }
  println! \-> "{s.area ()} {s.perimeter ()}"
  println! \-> "{s.area ()}"
  mut c = Counter {
    value = 1,
  }
  c.bump ()
  println! \-> "{c.current ()} {c.plus 5}"
  ()
```

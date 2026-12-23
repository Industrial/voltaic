# Members as receiver equations

The same program as `members_under_type.vlt.md`, with each member written as a receiver
equation; both emit the same Rust.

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

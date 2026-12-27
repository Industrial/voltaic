# A record built like a labelled call

[Doc 141 §2](<../../../../docs/141 - Names, Records and Declarations.md#2-515--a-record-is-built-like-a-labelled-call>)
spells a construction as the constructor followed by `label: value` for every field. On
one line each value is one operand; beneath the constructor each line is one field, and
a value that is itself a construction may open a block of its own. Fields may come in any
order and are evaluated in the order written, which `noted` proves by printing as it
goes. The spread `...base` is last, and a variant is built the same way. `x: x` is the
shorthand, and the Rust keeps it as Rust's own `Point { x, y }`.

```voltaic
@derive Debug Clone Copy
data Point
  x i32
  y i32

@derive Debug
data Line
  from Point
  to   Point

@derive Debug
data Shape
  = Circle
    radius f64
  | Square
    side f64

area : &Shape -> f64
area s =
  | s is Circle { radius } = radius * radius
  | s is Square { side }   = side * side

noted : &str -> i32 -> i32
noted name v =
  print "{name} = {v}"
  v

main =
  p = Point x: 10 y: 20
  x = 3
  y = 4
  q = Point x: x y: y
  r = Point
    y: noted "y" 2
    x: noted "x" 1
  s    = Point y: 7 ...q
  near = Line from: (Point x: 0 y: 0) to: (Point x: 1 y: 1)
  far = Line
    from: Point
      x: 5
      y: p.y + 1
    to: Point x: 8 y: 9
  c = Shape::Circle radius: 2.5
  d = Square side: 1.5
  print "{p:?} {q:?} {r:?} {s:?}"
  print "{near:?}"
  print "{far:?}"
  print "{c:?} {d:?}"
  print "{p.x} {near.from.x} {(area (&c))} {(area (&d))}"
  print "{far.to.y}"
```

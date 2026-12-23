# Fields by juxtaposition

A field is declared as `name Type`, with no `:`, one per line under the `data` head, which
leaves `:` free for ascription. The braced form with `:` is `VLT0118`, and
`voltaic migrate` respells it.
[Doc 87 §4.1](<../docs/87 - Voltaic 2 Surface Design.md>) is the design.

`Point` is a record with no constructor head and no braces. Its constructor takes the
type's own name.

```voltaic
data Point
  x f64
  y f64
```

A single unnamed field is a tuple struct.

```voltaic
data Tag String
```

A constructor's payload is juxtaposed the same way: `Circle f64`.

```voltaic
data Shape
  = Circle f64
  | Square f64
```

A bare name in a literal is a field pun: `src` is `src = src`.

```voltaic
data Cursor
  src String
  pos usize

opened : String -> Cursor
opened src = Cursor {
  src,
  pos = 0,
}

area : &Shape -> f64
area s =
  | s is Shape::Circle r = 3.0 * r * r
  | s is Shape::Square w = w * w

labelled : &Tag -> usize
labelled t = (&t.0).len ()

main : ()
main =
  p = Point {
    x = 1.5,
    y = 2.5,
  }
  c = opened $ String::from "ab"
  t = Tag $ String::from "xyz"
  println! \-> "{p.x} {p.y}"
  println! \-> "{c.src} {c.pos}"
  println! \-> "{(labelled (&t))}"
  println! \-> "{(area (&Shape::Circle 2.0))} {(area (&Shape::Square 3.0))}"
  ()
```

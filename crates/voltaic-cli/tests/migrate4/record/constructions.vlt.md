# Braced constructions the `record` rewrite relabels

Each construction below is spelled with braces, as 3.x wrote it. The rewrite gives each
the labelled form of [doc 141 §2](<../../../../../docs/141 - Names, Records and Declarations.md#2-515--a-record-is-built-like-a-labelled-call>),
and the Rust it emits does not change.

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

twice : i32 -> i32
twice n = n * 2

length : Line -> i32
length l = l.to.x - l.from.x

span : &Point -> i32
span p = p.x + p.y

main : ()
main =
  x = 3
  y = 4
  p = Point {
    x = 10,
    y = 20,
  }
  q = Point {
    x,
    y,
  }
  s = Point {
    y = 7,
    ...q
  }
  near = Line {
    from = Point {
      x = 0,
      y = 0,
    },
    to = Point {
      x = 1,
      y = 1,
    },
  }
  far = Line {
    from = Point {
      x = twice 5,
      y = 6,
    },
    to = Point {
      x = 8,
      y = p.y,
    },
  }
  n = length (Line {
    from = p,
    to = q,
  })
  c = Shape::Circle {
    radius = 2.5,
  }
  w = span $ &Point {
    x = 2,
    y = 3,
  }
  maybe = Some (Point {
    x = 1,
    y = 2,
  })
  print "{p:?} {s:?} {near:?} {far:?} {n} {c:?} {w} {maybe:?}"
  ()
```

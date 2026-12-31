# The retired braced record

A record is built with labels in Voltaic 4 (#515). `voltaic migrate` writes a construction
whose values are each one operand on one line, and a longer one with a field per line
beneath its head.

```voltaic
data Point
  x i32
  y i32

data Line
  from  Point
  to    Point
  label String

origin : Point
origin = Point {
  x = 0,
  y = 0,
}

line : Line
line = Line {
  from = Point {
    x = 0,
    y = 0,
  },
  to = Point {
    x = 1,
    y = 1,
  },
  label = String.from "the diagonal",
}

main : ()
main = print "{origin.x} {line.to.y} {line.label}"
```

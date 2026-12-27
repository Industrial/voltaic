# A braced pattern beside a labelled construction

A construction is a call and a pattern is a shape
([doc 141 §2.1](<../../../../docs/141 - Names, Records and Declarations.md#21-the-40-spelling>)):
the record is built with labels, and taken apart with the braces it always had, where
the names inside are binders.

```voltaic
@derive Debug Clone Copy
data Point
  x i32
  y i32

describe : Point -> String
describe p =
  | p is Point { x = 0, y } = format! \-> "on the y axis at {y}"
  | p is Point { x, y = 0 } = format! \-> "on the x axis at {x}"
  | _                       = "elsewhere".to_string ()

main =
  print "{(describe (Point x: 0 y: 5))}"
  print "{(describe (Point x: 4 y: 0))}"
  Point {
    x,
    y,
  } = Point y: 2 x: 1
  print "{x} {y}"
```

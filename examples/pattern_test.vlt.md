# The pattern test as a value

`scrutinee is Pattern` is a `bool` wherever a `bool` may stand, and lowers to
`matches!(scrutinee, Pattern)`. Outside a ladder row the pattern binds no name; inside one
it does, as `describe` shows.
[Doc 133](<../docs/133 - 135 - The Pattern Test as a Value.md>) is the design.

```voltaic
data Shape
  = Circle u32
  | Square u32
  | Dot

round : &Shape -> bool
round s = s is Shape::Circle _ or Shape::Dot

squares : &[Shape] -> usize
squares xs = (xs.iter ().filter (\s -> *s is Square _)).count ()

describe : &Shape -> &'static str
describe s =
  | s is Shape::Circle r && *r > 2 = "a big circle"
  | s is Shape::Circle _           = "a circle"
  | _                              = "something else"

main : ()
main =
  head   = Some 3
  shapes = [Shape::Circle 1, Shape::Square 2, Shape::Dot]
  small  = head is Some (0..=5) && shapes.len () == 3
  either = head is None || shapes[2] is Shape::Dot
  absent = !(head is None)
  tight  = 1 + 2 is 3
  print "{small} {either} {absent} {tight}"
  print "{round (&shapes[0])} {squares (&shapes)}"
  print "{describe (&Shape::Circle 5)}, {describe (&shapes[0])}, {describe (&shapes[2])}"
  ()
```

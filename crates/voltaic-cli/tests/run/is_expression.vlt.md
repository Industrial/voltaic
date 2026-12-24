# is_expression

#595: `e is P` is a `bool` wherever a `bool` may stand, and lowers to
`matches!(e, P)`. Each line below is one of the positions the ticket names.

```voltaic
data Shape
  = Circle u32
  | Square u32
  | Dot

round : &Shape -> bool
round s = s is Shape::Circle _ or Shape::Dot

count : &[Shape] -> usize
count shapes = (shapes.iter ().filter (\s -> *s is Shape::Square _)).count ()

show : bool -> &'static str
show true  = "yes"
show false = "no"

describe : &Shape -> &'static str
describe s =
  | s is Shape::Circle r && *r > 2 = "a big circle"
  | s is Shape::Circle _           = "a circle"
  | _                              = "something else"

main : ()
main =
  head    = Some 3
  shapes  = [Shape::Circle 1, Shape::Square 2, Shape::Dot]
  small   = head is Some (0..=5) && shapes.len () == 3
  either  = head is None || shapes[2] is Shape::Dot
  negated = !(head is None)
  same    = head is Some 3 == (shapes[2] is Shape::Dot)
  tight   = 1 + 2 is 3
  println! \-> "{small} {either} {negated} {same} {tight}"
  println! \-> "{(show (shapes[1] is Shape::Square 2))} {(show (round (&shapes[0])))} {(count (&shapes))}"
  println! \-> "{(describe (&Shape::Circle 5))}, {(describe (&shapes[0]))}, {(describe (&shapes[2]))}"
  ()
```

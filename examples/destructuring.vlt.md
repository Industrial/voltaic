# Destructuring

Tuple, slice, record, as-patterns and rest patterns, in bindings, rows and parameters. They
lower to the same Rust patterns; the parser tells them apart, a `(` being a group or a
tuple by its comma and `..` meaning four things by position. The program prints from each,
and a middle rest that bound the wrong elements prints a different number.
[Doc 29](<../docs/29 - 33 - Destructuring.md>) is the design.

```voltaic
data Point
  x     i32
  y     i32
  label String

data Shape
  = Circle
    radius i32
  | Rect
    w i32
    h i32
```

A tuple binding. Both names are used.

```voltaic
sum_pair : (i32, i32) -> i32
sum_pair p =
  (a, b) = p
  a + b
```

Tuples nest.

```voltaic
inner_sum : (i32, (i32, i32)) -> i32
inner_sum p =
  (a, (b, c)) = p
  a + b + c
```

A middle rest over an array of five, so `first` and `last` are the ends.

```voltaic
ends : [i32; 5] -> i32
ends row =
  [first, .., last] = row
  first * 10 + last
```

A named rest binds the slice after the head, four elements.

```voltaic
tail_len : [i32; 5] -> usize
tail_len row =
  [_head, rest @ ..] = row
  rest.len ()
```

A record pattern writes a field with `=`, as the literal that builds it does, and a bare
field name binds it. `..` stands for the other fields. Matching a `&Point` borrows each
field, so the bindings are `&i32` and `*` reads them.

```voltaic
origin_label : &Point -> i32
origin_label p =
  | p is Point { x = 0, y, .. } = *y
  | p is Point { x, y = 0, .. } = *x
  | p is Point { x, y, .. }     = *x + *y
```

A pun binds a field that is not `Copy` by reference, so `label` reaches the caller without
a clone.

```voltaic
label_of : &Point -> &String
label_of p =
  Point {
    label,
    ..
  } = p
  label
```

A record pattern on an enum variant tests the variant as well as destructuring it.

```voltaic
area : &Shape -> i32
area s =
  | s is Circle { radius } = 3 * *radius * *radius
  | s is Rect { w, h }     = *w * *h
```

`name @ pattern` binds the whole value beside the names inside the pattern.

```voltaic
describe : &Shape -> i32
describe s =
  | s is whole @ Rect { w, h } = *w + *h + area whole
  | s is other                 = area other
```

A pattern in a parameter is parenthesised.

```voltaic
first_of : (i32, i32) -> i32
first_of (a, _) = a
```

A pattern in an `is` condition, nested inside `Some`.

```voltaic
has_origin : &Option Point -> bool
has_origin o =
  | o is Some (Point { x = 0, y = 0, .. }) =
    return true
  false

main : ()
main =
  println! \-> "{(sum_pair (3, 4))}"
  println! \-> "{(inner_sum (1, (2, 3)))}"
  println! \-> "{(ends ([1, 2, 3, 4, 5]))}"
  println! \-> "{(tail_len ([9, 2, 3, 4, 5]))}"
  p = Point {
    x = 0,
    y = 7,
    label = "o".to_string (),
  }
  println! \-> "{(origin_label (&p))}"
  println! \-> "{(label_of (&p))}"
  println! \-> "{(area (&Circle { radius = 2 }))}"
  println! \-> "{(area (&Rect { w = 3, h = 4 }))}"
  println! \-> "{(describe (&Rect { w = 3, h = 4 }))}"
  println! \-> "{(first_of (8, 9))}"
  println! \-> "{(has_origin (&None))}"
  ()
```

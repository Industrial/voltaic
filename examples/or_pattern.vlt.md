# Or-patterns

`1 or 2` in a pattern matches either alternative, and lowers to Rust's `1 | 2`. An
or-pattern nests inside a tuple pattern as any other pattern does.

```voltaic
small : i32 -> bool
small (1 or 2 or 3) = true
small _             = false

mixed : i32 -> bool
mixed (1 or 2 or 3) = true
mixed _             = false

inside : (i32, i32) -> bool
inside (1 or 2, _) = true
inside _           = false

main : ()
main =
  println! \-> "{(small 2)}"
  println! \-> "{(small 9)}"
  println! \-> "{(mixed 3)}"
  println! \-> "{(inside (2, 0))}"
  println! \-> "{(inside (5, 0))}"
  ()
```

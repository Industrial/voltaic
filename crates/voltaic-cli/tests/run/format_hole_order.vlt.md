# format_hole_order

#666. A format string may mix `{}` holes, filled by the `\->` arguments
that follow, with holes that hold an expression. The arguments reach Rust
in the order the holes are written. They used to be grouped, every computed
hole first, so `"{} {x + 1}" \-> a` printed `x + 1` and then `a`.

```voltaic
main : ()
main =
  x = 5
  a = 7
  println! \-> "{} {x + 1}" \-> a
  println! \-> "{x + 1} {} {x * 2} {:>3}|" \-> a \-> x
  s = format! \-> "{a}: {} then {a - 1} then {:?}" \-> "left" \-> "right"
  println! \-> "{s}"
  println! \-> "{} {1} {x + 1}" \-> a \-> x
  ()
```

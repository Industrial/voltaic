# format_hole_order

#666. A format string may mix `{}` holes, filled by the `\->` arguments
that follow, with holes that hold an expression. The arguments reach Rust
in the order the holes are written. They used to be grouped, every computed
hole first, so `"{} {x + 1}" \-> a` printed `x + 1` and then `a`.

```voltaic
main =
  x = 5
  a = 7
  print "{} {x + 1}" a
  print "{x + 1} {} {x * 2} {:>3}|" a x
  s = format "{a}: {} then {a - 1} then {:?}" "left" "right"
  print "{s}"
  print "{} {1} {x + 1}" a x
```

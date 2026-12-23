# `@lazy` on a declaration

A `data` declaration is not a binding, so `@lazy` above it is refused rather than passed
through to rustc as `#[lazy]`.

```voltaic
@lazy
data Point
  x i32
  y i32

main : ()
main =
  p = Point {
    x = 1,
    y = 2,
  }
  println! "{p.x} {p.y}"
  ()
```

# const_fn_inferred

#521 (doc 140 §10.1): a private function that is pure, total and built only from the
const-safe list is emitted `const fn`. `square` and `area` are, and `SCALED` proves it:
a `const` may only call a `const fn`, so rustc builds this file only if both were inferred.
`area` calls `square`, which the fixed point chose first.

```voltaic
square : u32 -> u32
square n = n * n

area : u32 -> u32 -> u32
area w h =
  | w == h = square w
  | _      = w * h

const SCALED : u32 = area 4 4

main =
  print "{SCALED} {(area 2 3)}"
```

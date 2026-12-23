# A label on a foreign function

A label is a checked claim, never a silent one. `max` is imported, so its parameter names
are not in this file, and a method call has no names Voltaic can see. Both labels are
refused rather than erased unchecked.

```voltaic
import std::cmp::max

main : ()
main =
  bigger = max v1: 2 3
  larger = bigger.max other: 4
  println! \-> "{larger}"
  ()
```

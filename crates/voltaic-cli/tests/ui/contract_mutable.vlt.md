# A postcondition naming a mutable parameter

VLT0801: a postcondition has no pre-state (`old`), so it may not name a parameter the
function can change: `total` would mean two values.

```voltaic
topped : &mut u64 -> u64 -> u64 where result <= total
topped total extra =
  *total += extra
  extra

main : ()
main =
  mut sum = 1
  println! \-> "{(topped (&mut sum) 2)}"
  ()
```

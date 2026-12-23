# false_promise

Industrial/voltaic#58: a deliberately false refinement. `result < limit`
does not hold when `x == limit`. Z3 refuses it (VLT0803), so it is built
with `--no-refine --kani`, which exports the promise unproved, and Kani must
then refute it over the generated Rust. This is the export's negative case.

```voltaic
pub clamp : u64 -> u64 -> u64 where result < limit
clamp limit (x where x < 1000) =
  | x <= limit = x
  | _          = limit

main : ()
main =
  println! \-> "{(clamp 5 7)}"
  ()
```

# two_clauses

VLT0812: Kani's contract is one per function, so an exported function must
be one clause.

```voltaic
pub step : u32 -> u32 -> u32
step 0 _ = 0
step n (limit where limit > 0) = n % limit

main : ()
main =
  println! \-> "{(step 7 3)}"
  ()
```

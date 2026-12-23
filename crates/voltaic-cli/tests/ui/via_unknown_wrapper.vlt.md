# A via-derive through an unknown wrapper

A wrapper that is not declared in the file, and is not `std::cmp::Reverse`, cannot be seen
to have a reference form.

```voltaic
@derive PartialEq via Elsewhere
data Score u32

main : ()
main =
  println! \-> "{(Score 1).0}"
  ()
```

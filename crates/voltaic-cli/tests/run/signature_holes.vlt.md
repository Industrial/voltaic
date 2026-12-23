# signature_holes

Industrial/voltaic#46: a `_` in a written signature, in a result or a
parameter position, is a hole Lattice fills from the body and the emitter
writes as the type it solved. `(u32, _, _)` stands in for a three-parameter
effect type, where only the first parameter is the
author's to write.

```voltaic
load : u32 -> (u32, String, u8)
load n = (n + 1, String::from "none", 0)

twice : u32 -> (u32, _, _)
twice n = load $ n + 1

first : (u32, String, u8) -> _
first t = t

bumped : _ -> u32
bumped n = n + (1 : u32)

main : ()
main =
  t = first $ twice $ bumped 1
  println! \-> "{t | ?}"
  ()
```

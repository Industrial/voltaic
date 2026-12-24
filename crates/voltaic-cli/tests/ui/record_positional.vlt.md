# A positional value in a labelled construction

Every field of a construction is labelled
([doc 141 §2.6](<../../../../docs/141 - Names, Records and Declarations.md#26-diagnostics>)).
On one line a field's value is one operand, so `y: f 2` reads `2` as a field with no
label, and that is `VLT0146`: bracket the call, or put the field on a line of its own.

```voltaic
data Point
  x i32
  y i32

twice : i32 -> i32
twice n = n * 2

main =
  p = Point x: 1 y: twice 2
  print "{p.x}"
```

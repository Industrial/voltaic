# A function over an open record

A function over an open record costs what a function written once per record costs. `span`
lowers to a generic over a generated field-access trait with one impl per record; the
`.rs` half writes the same function twice, by hand, once for each record. `total` compiles
to the same optimised IR.

```voltaic
data Segment
  start u32
  end   u32

data Window
  start u32
  end   u32
  title u32

span : &{ start u32 end u32 .. } -> u32
span r = r.end - r.start

total : u32 -> u32
total n = span (&Segment {
  start = n,
  end = n + 4,
}) + span (&Window {
  start = n,
  end = n + 9,
  title = 0,
})
```

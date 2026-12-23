# An unfilled typed hole

`?name` is a typed hole, a question for the language server, whose code action lists what
fits it. A build has nothing to write for one, so it refuses it with `VLT0726`, naming the
type Lattice solved for the hole.

```voltaic
data Order
  total u64
  lines usize

price : Order -> u64
price o = o.total

label : u64 -> String
label n = format! \-> "{n}"

summary : Order -> u64 -> String
summary order fee =
  base : u64 = 3
  label (fee + ?amount)
```

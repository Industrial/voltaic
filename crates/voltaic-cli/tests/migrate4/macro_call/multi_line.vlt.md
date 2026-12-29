# Macro calls whose last argument runs onto the lines below

An indented block under `vec! \->` becomes `vec $` with the block beneath, and a braced
construction that starts on the call's line and ends below it is bracketed like any argument
that is not an atom. Both build the same `vec!`.

```voltaic
data Job
  src u8
  out u8

jobs : u8 -> Vec Job
jobs a = vec! \-> Job {
  src = a,
  out = a,
}

sums : i32 -> Vec i32
sums a =
  total = vec! \->
    first = a * 10
    first + 1
  total
```

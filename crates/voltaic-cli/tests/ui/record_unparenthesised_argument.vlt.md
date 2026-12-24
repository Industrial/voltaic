# A construction passed without brackets

A label belongs to the head of its application
([doc 141 §2.1](<../../../../docs/141 - Names, Records and Declarations.md#21-the-40-spelling>)),
so `area Rect w: 3 h: 4` gives `w:` and `h:` to `area`, which has no such parameters.
The construction wanted brackets, and `VLT0146` says so rather than reporting a wrong
label on `area`.

```voltaic
data Rect
  w i32
  h i32

area : Rect -> i32
area r = r.w * r.h

main =
  a = area Rect w: 3 h: 4
  print "{a}"
```

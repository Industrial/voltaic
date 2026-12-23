# A measure that does not recurse structurally

VLT0801: a measure may recurse only on a direct sub-term of the value it matches. `depth
(Push _ rest)` recursing on `shrink rest` is not one, so nothing guarantees its equations
terminate, and it is refused before any solver runs.

```voltaic
data Stack
  = Empty
  | Push i64 (Box Stack)

shrink : &Stack -> &Stack
shrink s = s

@voltaic::measure
depth : &Stack -> i64
depth Empty = 0
depth (Push _ rest) = 1 + depth (shrink rest)

top : &Stack -> i64
top (s where depth s > 0) =
  | s is Push x _ = *x
  | _             = 0

main : ()
main = ()
```

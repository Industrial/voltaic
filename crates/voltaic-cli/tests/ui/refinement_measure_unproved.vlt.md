# A measure the call does not establish

VLT0803: a measure's equations are instantiated where a value is built, so `depth Empty`
is known to be 0 and `top` of an empty stack is refuted rather than assumed.

```voltaic
data Stack
  = Empty
  | Push i64 (Box Stack)

@voltaic::measure
depth : &Stack -> i64
depth Empty = 0
depth (Push _ rest) = 1 + depth rest

top : &Stack -> i64
top (s where depth s > 0) =
  | s is Push x _ = *x
  | _             = 0

main : ()
main =
  s = Empty
  println! \-> "{(top (&s))}"
  ()
```

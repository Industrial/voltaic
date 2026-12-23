# A measure over a data type

A measure is a structurally recursive function over a `data`, marked `@voltaic::measure`.
The solver sees `depth` as an uninterpreted symbol, plus one equation for each constructor
term it meets: `s` built as two `Push`es has depth 2, and matching `Push _ rest` makes
`depth rest` one less than `depth s`. No quantifier reaches the solver.

```voltaic
data Stack
  = Empty
  | Push i64 (Box Stack)

@voltaic::measure
depth : &Stack -> i64
depth Empty         = 0
depth (Push _ rest) = 1 + depth rest

top : &Stack -> i64
top (s where depth s > 0) =
  | s is Push x _ = *x
  | _             = 0

below : &Stack -> i64
below (s where depth s > 1) =
  | s is Push _ rest = top rest
  | _                = 0

main : ()
main =
  s = Push 1 (Box::new $ Push 2 (Box::new Empty))
  println! \-> "{(top (&s))} {(below (&s))}"
  ()
```

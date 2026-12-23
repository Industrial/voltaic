# Depth

A program for `measures.rs`, which solves it with Lattice and checks the case its name gives: depth. The test concerns structurally recursive measures usable in a refinement ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
data Stack
  = Empty
  | Push i64 (Box Stack)

@voltaic::measure
depth : &Stack -> i64
depth Empty         = 0
depth (Push _ rest) = 1 + depth rest

@voltaic::measure
total : &Stack -> i64
total Empty         = 0
total (Push x rest) = x + total rest

@voltaic::measure
blank : &Stack -> bool
blank Empty      = true
blank (Push _ _) = false

below : &Stack -> i64
below (s where depth s > 1) =
  | s is Push _ rest = probe rest
  | _                = 0

built : i64
built =
  s = Push 1 (Box::new Empty)
  probe s
```

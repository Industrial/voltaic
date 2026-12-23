# Refused

A program for `measures.rs`, which solves it with Lattice and checks the case its name gives: refused. The test concerns structurally recursive measures usable in a refinement ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
data Stack
  = Empty
  | Push i64 (Box Stack)

data Pair i64 i64

@voltaic::measure
missing : &Stack -> i64
missing (Push _ rest) = 1 + missing rest

@voltaic::measure
indirect : &Stack -> i64
indirect Empty         = 0
indirect (Push _ rest) = 1 + indirect (other rest)

@voltaic::measure
foreign : &Stack -> i64
foreign Empty         = 0
foreign (Push _ rest) = 1 + depth rest

@voltaic::measure
named : &Stack -> String
named Empty         = 0
named (Push _ rest) = 1

@voltaic::measure
stranger : &Stack -> i64
stranger Empty         = 0
stranger (Push _ rest) = n

@voltaic::measure
nested : &Stack -> i64
nested Empty          = 0
nested (Push _ Empty) = 1

@voltaic::measure
outside : &Vec i64 -> i64
outside xs = 0

@voltaic::measure
product : &Pair -> i64
product (Pair a b) = a * b

@voltaic::measure
guess : &Stack -> bool
guess Empty      = true
guess (Push x _) = x > 0
```

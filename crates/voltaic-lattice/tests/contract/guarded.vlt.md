# Guarded

A program for `contract.rs`, which solves it with Lattice and checks the case its name gives: guarded. The test concerns the boundary of a refined type, where `checked_types` reads the type's check function and its predicate ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
@voltaic::refine check = Port::parse
data Port u16 where it.0 >= 1

Port.parse : &str -> Option Port
Port.parse text =
  | text.parse! is Ok n =
    | n >= 1 = Some $ Port n
    | _      = None
  | _                   = None

serve : &str -> u16
serve text =
  | Port.parse text is Some port = probe port
  | _                            = 0
```

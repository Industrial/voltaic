# Checked

A program for `contract.rs`, which solves it with Lattice and checks the case its name gives: checked. The test concerns the boundary of a refined type, where `checked_types` reads the type's check function and its predicate ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
@voltaic::refine check = Port::parse
data Port u16 where it.0 >= 1 and it.0 <= 49151

Port.parse : u16 -> Option Port
Port.parse n =
  | n >= 1 and n <= 49151 = Some $ Port n
  | _                     = None

serve : u16 -> u16
serve raw =
  | Port.parse raw is Some port = probe port

  | Port.parse raw is Some other =
    report other
    0
  | _                            = 0
```

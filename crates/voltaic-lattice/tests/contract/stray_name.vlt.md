# Stray name

A program for `contract.rs`, which solves it with Lattice and checks the case its name gives: stray name. The test concerns the boundary of a refined type, where `checked_types` reads the type's check function and its predicate ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
@voltaic::refine check = Port::parse
data Port u16 where it.0 >= limit

Port::parse : u16 -> Option Port
Port::parse n = Some $ Port n
```

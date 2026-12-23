# Two fields

A program for `contract.rs`, which solves it with Lattice and checks the case its name gives: two fields. The test concerns the boundary of a refined type, where `checked_types` reads the type's check function and its predicate ([doc 95](<../../../../docs/95 - 97 - Refinements.md>)).

```voltaic
@voltaic::refine check = Span::parse
data Span u16 u16 where it.0 >= 1

Span::parse : u16 -> Option Span
Span::parse n = Some $ Span n n
```

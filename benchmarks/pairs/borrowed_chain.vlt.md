# A borrowing `?` chain

A chain through optional fields, written as a run of `?` inside a function returning
`Option`, against the same chain written by hand. A chain is field access, so the pair
needs a struct, and it yields `Option (&T)`: a field access moves, so the `&` is written,
as in `examples/fallible.vlt.md`'s `first_name`.

```voltaic
data Point
  x i32
  y i32

borrowed_chain : &Option Point -> Option (&i32)
borrowed_chain p = Some $ &p.as_ref ()? .x
```

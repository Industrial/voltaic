# Locals for navigation

The same functions as [`inferred/locals`](../inferred/locals.vlt.md). `navigate.rs` finds references and renames a local, and checks that a shadowing binder keeps its own uses.

```voltaic
data Point
  x    f64
  name String

total : u64 -> u64 -> u64
total a b =
  sum        = a + b
  doubled    = sum * 2
  kept : u64 = doubled
  kept

width : &Point -> f64
width p =
  across = p.x
  ready  = across > 0.0
  | ready = across
  | _     = 0.0
```

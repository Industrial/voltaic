# Inferred types of lazy locals

`total` marks `sum` with `@lazy`. `session.rs` checks that inlay hints still show the inferred type of each local, the lazy one included.

```voltaic
total : u64 -> u64 -> u64
total a b =
  @lazy
  sum = a + b
  doubled = sum * 2
  doubled
```

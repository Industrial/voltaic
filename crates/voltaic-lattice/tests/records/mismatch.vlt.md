# Mismatch

A program for `records.rs`, which solves it with Lattice and checks the case its name gives: mismatch. The test concerns how a record literal gets the type of its `data` declaration.

```voltaic
data Named
  label String

wrong n = Named {
  label = n > 2,
}
```

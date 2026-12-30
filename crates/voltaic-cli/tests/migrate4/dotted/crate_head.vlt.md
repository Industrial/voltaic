# A crate the file's manifest does not name

`up` is a crate this file reads, but its manifest is not a `Cargo.toml` above it, so
`dotted` cannot tell `up::shapes::unit` from a module of this crate and refuses it. Named
with `--crates up`, it is read as a dependency and the path is respelled (#799).

```voltaic
pub shaped : u32
shaped = up::shapes::unit 3
```

# A file that takes its crate's edition

This file states no edition, so it takes the default its crate's `Cargo.toml` names under
`[package.metadata.voltaic]`, the test edition, which reserves `probe`
([doc 143 §3.2](<../../../../../../docs/143 - The Workspace and the Freeze.md>)).

```voltaic
main : ()
main =
  probe = 1
  println! \-> "{probe}"
  ()
```

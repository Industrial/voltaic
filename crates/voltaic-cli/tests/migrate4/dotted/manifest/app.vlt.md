# A head a manifest names

The same call as `unknown_head.vlt.md`, in a workspace whose `Cargo.toml` names `kin` and
which has never been built, so has no `Cargo.lock`. The test copies `manifest.toml` beside
this page as its `Cargo.toml`, and the head then resolves as the crate it names.

```voltaic
listen : &str -> u16
listen text = kin::port text
```

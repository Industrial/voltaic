# A head no manifest above the file names

`kin::port` was a path rustc resolved; `kin.port` is one only when `kin` is a module the
file can see, here none: no `Cargo.toml` above this file names a crate `kin`. The respelled
file would not build, so the rewrite refuses it as manual, by the head's name.

```voltaic
listen : &str -> u16
listen text = kin::port text
```

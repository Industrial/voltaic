# A source in a cargo project

A one-function module under `src` of the project `cargo_check.rs` runs a fake `cargo` against. It exists so a compiler error the fake reports in the generated Rust can be remapped onto this page.

```voltaic
pub double : u32 -> u32
double x = x * 2
```

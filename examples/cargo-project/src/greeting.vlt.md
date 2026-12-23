# A source file in a Cargo crate

A Voltaic source file in an ordinary Cargo crate. `build.rs` turns it into
`$OUT_DIR/greeting.rs`, and `src/main.rs` brings it in with `include!` inside a module.
Nothing here knows it is being transpiled. The `pub` markers are what let `main.rs` reach
the items from outside that module.
[Doc 14](<../../../docs/14 - 09 - Cargo Integration.md>) is the design.

```voltaic
pub greet : &str -> String
greet name = "hello, ".to_string () + name

pub twice : i32 -> i32
twice n = n * 2
```

# The seed's entry point

`voltaic-seed` is the transpile-only compiler that `seed/voltaic-g2.wasm` is built from:
it reads a tree of Voltaic sources and writes the Rust beside it, and it never runs
rustc. `main` hands the whole job to [`run`](run.vlt.md) and exits with the status it
returns. What the seed is for, and why it is a separate binary, is
[doc 66 §1](<../../../docs/66 - 72 - The Seed Compiler.md#1-what-this-plan-is>).

```voltaic
@!voltaic::propagate

module run

main : ()
main = std.process.exit $ run.run ()
```

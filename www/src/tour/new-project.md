# A project

`voltaic build` turns one file into Rust. A program you keep is a Cargo crate, and
`voltaic new` writes one whose sources are Voltaic:

```bash
voltaic new demo
cd demo
cargo test
cargo run
```

The last command prints:

```text
hello, world
```

`new` wants a directory that is missing or empty, and names the package after its last
component, so that name has to be one Cargo accepts. After this one command Cargo owns
everything: there is no `voltaic test` and no `voltaic run` for a project, because
`cargo test` and `cargo run` already do both.

## What it wrote

```text
demo/
  Cargo.toml     the package, with voltaic-driver and voltaic-diag as build dependencies
  build.rs       compiles the sources under src/ into OUT_DIR
  src/main.rs    includes the Rust that build.rs generated
  src/app.vlt.md the program
```

`src/app.vlt.md` is the only file you edit. It is a literate source: Markdown whose
`voltaic` blocks are the program, with the prose between them kept as the generated
Rust's documentation. This is the whole of it, below its heading:

{{#include ../../../crates/voltaic-cli/template/src/app.vlt.md:2:}}

[Testing](../language/testing.md) has the rest about `test`.

`voltaic new demo --plain` writes the same program as `src/app.vlt`, with no prose
around it. A project may hold both kinds of file, but not two with one stem.

## How it builds

Voltaic is a library of the build script here, not a tool Cargo has to locate on `PATH`.
`build.rs` hands `src/` to `voltaic_driver::compile_dir`, which writes one `.rs` per
`.vlt` into Cargo's `OUT_DIR` and tells Cargo to run it again when a `.vlt` changes, is
added or is removed. `src/main.rs` declares `mod app` and includes `app.rs` from there.
A second file, `src/store.vlt`, needs one more `mod store` with its own `include!`.

A Voltaic error stops the build in `build.rs`, reported against the `.vlt` line you
wrote. An error only rustc can see arrives from Cargo against the generated file;
`voltaic cargo-check` is `cargo check` with those remapped onto the `.vlt` as well.

`Cargo.toml` pins both build dependencies to exactly the compiler that created the
project. Move the two pins together when you upgrade.

## Where to go next

Add a dependency with `cargo add` and call it as [Calling Rust](calling-rust.md)
describes: nothing about a crate changes because the caller is Voltaic. The project is
yours, so its `Cargo.toml` may list anything.

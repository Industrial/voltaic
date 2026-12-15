# 112 — Plan 114: Dependency signatures

Industrial/voltaic#45. Lattice now knows the declared types of a Cargo dependency's free
functions, associated functions and fields, read from the dependency's rustdoc JSON. A call
such as `probe::parse s` or `Point::new x 2.0` used to be a fresh hole, so an unsigned
definition whose only typed anchor was a dependency could not be inferred. With the
dependency's signatures imported, it is: `read s = probe::parse s` is
`read : &str -> Option<u64>`, and the build writes that signature.

The import is optional. Without it, everything behaves as before.

## 1. Rulings this plan implements

| Date | Ruling | Where it lands |
|---|---|---|
| 2026-12-12, Q1 | A second nightly, pinned in devenv and used only by the import step | §4, `devenv.nix` |
| 2026-12-12, Q2 | The import is optional; without the JSON, a dependency call stays a fresh hole | §2, §5 |
| 2026-12-12, Q3 | Depend on `rustdoc-types`, pinned to that nightly's `format_version`; refuse any other version with a diagnostic; the import lives in `voltaic-cli`, which writes sidecars, and the driver and Lattice only read them, so the seed gains no dependency | §4 |
| 2026-12-12, Q4 | The cache is `target/voltaic/sigs/<crate>-<version>-<format_version>.vlt.sig` | §4 |
| 2026-12-12, Q6 | Paths first (free functions, associated functions, fields), methods next | §3, §7 |
| 2026-12-12, Q5 (on #106) | Importing `std` comes last, as leaf 45f | §7 |
| 2026-12-12, Q7 | Write into #33's published sidecar shape | §3 |
| 2026-12-07 (on #28) | The `From`-on-join leaf moves here: a declared error type that lacks a `From` gets a diagnostic | §7 |

## 2. The baseline, and the boundary

**Before this plan** (main at `da39088f`), every path into a dependency was a fresh hole.
`lookup` in `crates/voltaic-lattice/vlt/generate.vlt` searches the local values, the generic
functions and the crate's own schemes, and otherwise returns `store.fresh_hole ()`. The
fixture is `crates/voltaic-cli/tests/rustdoc/use.vlt`, and `use_without.stdout` records what
`voltaic sig` prints for it with no import:

```
read : ?0 -> ?3 @ s owned
made : ?4 -> ?8 @ x owned
```

With `probe`'s signatures in the cache, `use.stdout` records:

```
read : &str -> Option<u64> @ s owned
made : f64 -> Point @ x owned
```

**Measured on Voltaic's own corpus** (2026-12-15). `voltaic sig --import` was run at the
repository's root. It imported 11 of its 15 direct dependencies. `cargo rustdoc -p` failed on the other 4, so
they stay unresolved. For `zip`, a dev-dependency, cargo itself panicked. The
compiler's `.vlt` spells a path into those 11 crates 97 times outside its `import` lines.
31 of the 97 now have a typed row:

- `blake3::hash` (8), `serde_json::from_value` (5) and `to_value` (4);
- `tokio::task::spawn_blocking` (4);
- `notify::recommended_watcher`, `miette::LabeledSpan::new` and `blake3::Hasher::new`.

Of the other 66, only `tokio::time::sleep` (an `async fn`) and `rmcp::transport::stdio` are
function calls. The rest name types, traits, derives, enum variants and modules, which have
no row to look up.

Not one of the compiler's 2,801 definitions changes its inferred judgement: 63 hold a hole
with the import and 63 without it. The compiler signs what it publishes, and its remaining
holes are method receivers (§7). The figure that moves is that of an unsigned program, as
`use.vlt` shows.

**The boundary.** Lattice reads the **declared signature** of a dependency's item and never
looks at its body. It does not check that a dependency is used correctly; rustc does that,
against the generated Rust, as for every other call. An imported signature only gives
Lattice the type of a name it previously had no type for. That type is what the emitter
writes when it fills in an unsigned definition. If the import is wrong, rustc rejects the
generated program, and that is a Lattice bug (AGENTS.md, *Every check rustc can make, rustc
makes*). §3's opaque rule exists so that the import is never wrong: an item it cannot map
exactly is left out.

## 3. What is imported, and what is opaque

`voltaic sig --import` walks the crate's public tree from its root module, following
`pub use` re-exports, and gives each item its **shortest public path**. A re-exported
`shapes::Circle` is therefore `Circle`. It then writes one row per item it can map:

| Rust item | Row in the signature file |
|---|---|
| `pub fn parse(s: &str) -> Option<u64>` | `parse : &str -> Option<u64>` |
| `pub fn pair<A, B>(a: A, b: B) -> (A, B)` | `pair : a -> b -> (a, b)` |
| `impl Point { pub fn new(x: f64, y: f64) -> Self }` | `Point::new : f64 -> f64 -> probe::Point` |
| `impl Point { pub fn origin() -> Point }` | `Point::origin : () -> probe::Point` |
| `impl<T> Wrapper<T> { pub fn wrap(inner: T) -> Self }` | `Wrapper::wrap : a -> probe::Wrapper<a>` |
| `pub struct Point { pub x: f64, … }` | `Point.x : f64` and `Point.x field` |
| `impl Point { pub fn norm(&self) -> f64 }` | `Point.norm method` (a member, untyped: §7) |

The rows use the published shape of #33 (`docs/98 - 100 - The Signature Sidecar.md`):
`name : judgement` for a typed name and `Owner.member field|method` for a member. The file
starts with the sidecar header and a comment line naming the crate, its version and the
format. A field's type is published as a row named `Owner.field`, the one addition to the
shape. `read_sidecar` already reads such a row as a published one.

**The type language.** A multi-argument function is curried (`A -> B -> R`), and a function
with no argument takes `()`, which is how Voltaic calls one (`Point::origin ()`). Generic
parameters become the type variables `a`, `b`, … in order, impl parameters first. Their
bounds are dropped, because a bound constrains the caller and rustc checks that.
References keep their mutability and lose their lifetimes. Tuples, slices and arrays keep
their shape. A type the crate defines is written with the crate's name, as `probe::Point`.
The prelude's `Option`, `Result`, `String`, `Vec` and `Box` are written bare.

**Opaque.** An item is left out entirely when any position of its signature has no
rank-1 image:

- `impl Trait` and `dyn Trait`;
- an associated-type projection (`I::Item`, `<T as Trait>::Out`);
- a function pointer, a raw pointer, `!` or `_`;
- a const generic;
- a standard-library type outside the prelude (`std::path::Path`). Its public path is not in
  the JSON of the crate that uses it, and naming a private module path would be wrong. 45f's
  import of `std` gives these a path;
- a type from a third crate that the dependency uses;
- an `async fn`, whose real return type is an anonymous future.

A field whose type mentions a generic parameter of its struct is left out too, because a
field has no scheme of its own to quantify it in. A trait's items and trait impls are not
imported. A trait method is a method, which is §7's.

A missing row is never wrong. The call stays a fresh hole, as it was before this plan.
`an_item_with_no_rank_1_image_is_left_out_rather_than_guessed` asserts it for each bullet the
fixture crate exercises.

## 4. The import

`voltaic sig --import` reads the project's `Cargo.lock` and takes its **direct**
dependencies: the packages that a package with no `source`, which is a member of the
project, names. For each dependency it looks for
`target/voltaic/sigs/<crate>-<version>-61.vlt.sig`. `<crate>` is spelled the way rustdoc
and an `import` spell it, with `_` for `-`, so `lsp-server` is `lsp_server-0.10.0-61.vlt.sig`.
When the file is there, the
dependency is cached and nothing runs. When it is missing, the import runs

```
$VOLTAIC_RUSTDOC_TOOLCHAIN/bin/cargo rustdoc --lib -p <crate>@<version> \
  --target-dir target/voltaic/rustdoc -- -Z unstable-options --output-format json
```

with that toolchain's `rustc` and `rustdoc`, and with `RUSTC_WRAPPER` unset, because the
shell's `sccache` is for the stable toolchain. It then converts the JSON and writes the
file. `voltaic sig --import <file.json>…` converts JSON files that already exist, and
`--out <dir>` writes somewhere other than the cache.

**The toolchain.** `devenv.nix` sets `VOLTAIC_RUSTDOC_TOOLCHAIN` to rust-overlay's
`nightly."2026-08-08".minimal`. That nightly writes format 61. The date must be one the
locked rust-overlay knows, and 2026-08-08 is one of the last. The toolchain is never put on
`PATH`. Outside the devenv shell the variable is unset. A missing dependency then fails with
a message that names the variable and says the import is optional. A dependency that is
already cached needs no nightly.

**The format.** `rustdoc-types = "=0.61.0"` reads the JSON, and its version tracks the format.
The importer reads `format_version` before it deserializes anything. Any value other than
`voltaic_driver::RUSTDOC_FORMAT` (61) is the new `VLT0902`, which names both versions and
how to regenerate the file. `the_pinned_crate_reads_the_format_the_driver_names` fails if the
crate and the constant drift apart. The nightly, the crate and the constant move together.

**Where each part lives.** The import, and with it `rustdoc-types`, is in `voltaic-cli`
(`crates/voltaic-cli/vlt/sig_import.vlt`). The driver
(`crates/voltaic-driver/vlt/dependency.vlt`) reads `Cargo.lock` and the cached files, and
Lattice (`walk_with` and `Declarations::external`) receives the result. Neither of them
parses JSON, so `voltaic-seed`, which compiles the driver, gains no dependency.

## 5. Reading the cache

`dependency_signatures` in `dependency.vlt` runs for each file the driver analyses. It runs
on `voltaic build`, `gen`, `check` and `watch` (through `analyse_with`), and on `voltaic sig`
and `sig --json`. It works as follows:

1. find the nearest `Cargo.lock` above the file;
2. take the crates the file's `import`s name, other than `std`, `core`, `alloc`, `crate`,
   `super` and `self`;
3. for each, find the locked version. When the lock holds that crate at more than one
   version, it takes none: the file cannot say which one it means;
4. read `target/voltaic/sigs/<crate>-<version>-61.vlt.sig` if it exists, and skip the crate if
   it does not.

Each function row becomes an entry under its full path (`probe::Point::new`), plus one
entry under each name the program's imports give it. `import probe::Point` makes it
`Point::new` too, and `import probe::{parse as read}` makes `parse` `read`. A type the
program imports is rewritten to the name it was imported as. `probe::Point` becomes `Point`
after `import probe::Point`, so the inferred type agrees with an annotation the user writes
and the emitted Rust names what is in scope. A type the program did not import keeps its
path, which is valid Rust for a dependency. Each field row becomes a member of its owner's
rewritten name. A member that the file declares itself is not replaced.

Lattice adds the entries to the scope after every local name. A local definition therefore
shadows an imported one, and an imported generic signature is instantiated afresh at each
use, as the crate's own generic functions are.

A file whose imports name no dependency reads nothing. A file with no `Cargo.lock` above it,
or no cache, reads nothing and infers what it inferred before. Only the import step ever
runs rustdoc, so a build never does.

**Not every command reads the cache yet.** `voltaic sig --emit`, `--verify`,
`--require-signatures`, `--deny` and `--why`, `voltaic fmt`'s sidecar check, and the LSP
still walk without imported signatures. One consequence is deliberate. A crate's own
`.vlt.sig` does not depend on what happens to be cached in `target/`, so `sidecars_current`
cannot go red because someone ran the import. Wiring those commands is leaf 45e.

## 6. Gates

- `crates/voltaic-cli/tests/sig_import.rs`:
  - the committed JSON imports as `probe.imported`, the recorded `probe-0.1.0-61.vlt.sig`;
  - opaque items are absent;
  - another format is `VLT0902` (`old_format.stderr`);
  - `use.vlt` is inferred with the cache (`use.stdout`) and holes without it
    (`use_without.stdout`);
  - the build writes the inferred types (`use.vrs`);
  - a cached dependency is not imported again, and runs no nightly;
  - a missing one without the nightly names the requirement;
  - `rustdoc-types` and `RUSTDOC_FORMAT` agree.
- Lattice's `declarations.vlt` tests:
  - a dependency call takes its imported type;
  - without the import it stays a hole;
  - a generic import is instantiated per use;
  - a local declaration wins over an imported field.
- The driver's `dependency.vlt` tests:
  - the lock file's direct dependencies;
  - the cache file's name;
  - the rewriting of imported type names;
  - the type variables;
  - grouped imports.
- `crates/voltaic-cli/tests/rustdoc/regenerate.sh` remakes `probe.json` with the pinned
  nightly. CI has no nightly, so the JSON is committed, trimmed to the probe crate's own items.

## 7. What is left on #45

- **45d, methods.** `x.norm ()` on a dependency's type. The member rows are already
  written; typing them needs the receiver's type at the call, and a search of inherent impls
  and the traits in scope.
- **45e, the rest of the wiring.** `sig --emit/--verify/--require-signatures/--deny/--why`,
  `fmt --check`, `explain` and the LSP's hover and completion (#41).
- **The `From`-on-join leaf** (from plan 95 leaf 4, by the 2026-12-07 ruling). A written error
  type with no `From` for a `fail` row that joins it gets a `VLT07xx` diagnostic naming both
  error types and both spans.
- **45f, `std`.** Import `std`, `core` and `alloc` from the `rust-docs-json` component. This
  types `.into_iter`, `.map` and the standard types outside the prelude, and settles #106's
  option 2.
- **Narrower gaps:**
  - `impl Fn(A) -> B` arguments. Lattice's `from_text` already reads them, so they could map
    rather than stay opaque;
  - fields of generic structs;
  - workspace path dependencies. They are found when imported, but `--import` takes only
    packages with a `source`;
  - a `CARGO_TARGET_DIR` other than `target/`.

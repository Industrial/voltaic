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
`lookup` in `crates/voltaic-lattice/vlt/generate.vlt.md` searches the local values, the generic
functions and the crate's own schemes, and otherwise returns `store.fresh_hole ()`. The
fixture is `crates/voltaic-cli/tests/rustdoc/use.vlt.md`, and `use_without.stdout` records what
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
| `impl Point { pub fn norm(&self) -> f64 }` | `Point.norm : f64` and `Point.norm method` (§7.1) |
| `impl Area for Circle { fn area(&self) -> f64 }` | `Circle.area : f64` and `Circle.area method` (§7.1) |
| `pub struct Wrapper<T> { pub inner: T }` | `Wrapper.inner : a` and `Wrapper.inner field` (§11.2) |
| `impl<T> Wrapper<T> { pub fn get(&self) -> &T }` | `Wrapper.get : &a` and `Wrapper.get method` (§11.2) |
| `impl Iterator for Countdown { type Item = u8; fn next(&mut self) -> Option<Self::Item> }` | `Countdown.next : Option<u8>` (§11.3) |
| `pub fn apply(f: impl Fn(u8) -> u8) -> u8` | `apply : (u8 -> u8) -> u8` (§11.1) |
| `pub fn twice<B, F: Fn(u8) -> B>(f: F) -> (B, B)` | `twice : (u8 -> a) -> (a, a)` (§11.1) |
| `impl From<Shape> for ProbeError` | `ProbeError from probe::Shape` (§8) |
| `impl From<std::num::ParseIntError> for ProbeError` | `ProbeError from *` (§8) |
| `impl Area for Circle` | `Circle implements probe::Area` (§10) |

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

- `impl Trait` and `dyn Trait`, but for a closure argument (§11.1);
- an associated-type projection (`I::Item`, `<T as Trait>::Out`), but for `Self::Item` in the
  impl that says what `Item` is (§11.3);
- a function pointer, a raw pointer, `!` or `_`;
- a const generic;
- a standard-library type outside the prelude (`std::path::Path`). Its public path is not in
  the JSON of the crate that uses it, and naming a private module path would be wrong. 45f's
  import of `std` gives these a path;
- a type from a third crate that the dependency uses;
- an `async fn`, whose real return type is an anonymous future.

A field whose type mentions a generic parameter of its struct was left out too, until
§11.2 gave a member its owner's variables. A trait's own items are not imported;
its impls for the crate's types are, as methods (§7.1) and as `From` rows (§8).

A missing row is never wrong. The call stays a fresh hole, as it was before this plan.
`an_item_with_no_rank_1_image_is_left_out_rather_than_guessed` asserts it for each bullet the
fixture crate exercises.

## 4. The import

`voltaic sig --import` reads the project's `Cargo.lock` and takes its **direct**
dependencies: the packages that a package with no `source`, which is a member of the
project, names. Since 2026-12-21 that includes a package with no `source` itself, which is
a workspace path dependency (§11.4). For each dependency it looks for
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
(`crates/voltaic-cli/vlt/sig_import.vlt.md`). The driver
(`crates/voltaic-driver/vlt/dependency.vlt.md`) reads `Cargo.lock` and the cached files, and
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

**Every command that judges a file reads the cache (45e, 2026-12-18).** `voltaic sig
--emit`, `--verify`, `--require-signatures`, `--deny` and `--why`, `voltaic fmt`'s sidecar
check and `gen`'s sidecar all walk through one function, `analysed` in `sig_command.vlt`,
which is `walk_with` over `dependency_signatures`. Before 45e they walked without imported
signatures, so `sig` listed `read : &str -> Option<u64>` while `--require-signatures` had
"no signature to suggest" for the same definition, and `fmt --check` refused a sidecar that
`sig --emit` had just written with the cache. `voltaic explain` (doc 120) walks the same way.
The LSP's hover and completion are #41's.

**The consequence this accepts.** Slice 1 kept the walks apart on purpose, so that a crate's
own `.vlt.sig` could not depend on what happened to be cached in `target/`. That guarantee is
given up: a published, **unsigned** definition whose only anchor is a dependency call is
recorded as its real type with the cache and as holes without it. The answer to that is the
one `--require-signatures` already gives: a published definition carries a written signature,
and then the sidecar is the same either way. `sidecars_current` runs where no cache exists
(CI, and any checkout where `voltaic sig --import` was never run), so it judges the
compiler's own sidecars as before.

**Imported fields are kept apart too.** Slice 1 put a dependency's fields in
`Declarations::members`, beside the file's own, and `of_report` publishes every member. Once
`sig --emit` read the cache, `wired.vlt`'s sidecar gained `Point.x field` and
`probe::Circle.r field`: the dependency's API, republished as the file's. `collect_with` now
puts imported fields in `foreign`, beside the methods of §7.1; `member` and `kind_of` read
both, so inference is unchanged.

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
  - `rustdoc-types` and `RUSTDOC_FORMAT` agree;
  - 45e: `sig --emit wired.vlt` writes `wired.emitted` with the cache, and `fmt --check`,
    `--verify` and `--deny` agree with it; `--require-signatures` suggests the imported type
    (`wired_require.stderr`) and has none to suggest without the cache
    (`wired_require_without.stderr`).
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

## 7. Methods (45d), and what is left on #45

### 7.1 Methods on dependency types (45d, 2026-12-18)

A method's row is `Owner.method : R`, where `R` is its **return type**, beside the
`Owner.method method` member row slice 1 already wrote. That is the shape a Voltaic
instance method already has in `Declarations`: a member whose type is what a call returns.
The arguments are not in the row, because Lattice never checks them; rustc does, against
the generated Rust. Every position must still map, as in §3, or the row is left out.

- **Inherent methods** are imported when they are `pub`. **Trait methods** are imported
  from every impl of a trait for the crate's type, when the trait is public or is not the
  crate's own (`Clone`, `Display`). A blanket, synthetic or negative impl is skipped.
- An impl is read only from the type it is **for**: rustdoc also lists `impl From<Shape>
  for ProbeError` under `Shape`, and that is not a method of `Shape`.
- A return type that mentions a variable of the **method** has no row, because a member
  has no scheme to quantify it in. One that mentions a variable of the impl had none
  either until §11.2 (`Wrapper.get : &a`).
- **Ambiguity is left out.** An inherent method wins over a trait method of the same name,
  as in Rust. Two traits giving the same type a method of the same name leave it untyped
  (`Point.area`), because rustc wants the call disambiguated anyway.

The driver keeps a dependency's methods apart from `members`, in
`Declarations::foreign`. Name-keyed tables that read `members`, such as the `else`
discharge's method table, therefore do not start treating a dependency's `get` as the
`get` of every receiver. `member` and `kind_of` read both, so `p.norm` on a `probe::Point`
is typed `f64` and the emitter writes `p.norm()`.

**At the call.** Lattice raises an `Obligation::Member` with `Reason::MethodCall` at
`x.scaled 2.0` (a `Dot`) and at `.scaled 2.0 x` (a method reference with its receiver
last), with the receiver's type as the owner. The solver answers it **only** from
`foreign`. A local instance method call stays a fresh hole, as before: this leaf types
dependency methods and does not change how a crate's own programs infer. Before 45d both
forms were a fresh hole with the receiver unwalked; the receiver is now walked in the
plain walk too, which is what gives the call its owner.

`crates/voltaic-cli/tests/rustdoc/methods.vlt.md` is the fixture: `methods.stdout` with the
cache, `methods_without.stdout` without it, and `methods.vrs` the build.

### 7.2 What is left

- **45e, the LSP.** `sig --emit/--verify/--require-signatures/--deny/--why`, `fmt --check`
  and `explain` read the cache since 2026-12-18 (§5). The LSP's hover and completion are
  left to #41.
- **45f, `std`.** Import `std`, `core` and `alloc` from the `rust-docs-json` component. This
  types `.into_iter`, `.map` and the standard types outside the prelude, and settles #106's
  option 2. *(2026-12-20: a first cut shipped, opt-in, §9. It types the standard types outside
  the prelude and their non-generic methods; `.into_iter` and `.map` are trait methods and
  are still left, so #106's option 2 is not settled.)*
- **Narrower gaps:**
  - ~~`impl Fn(A) -> B` arguments~~. Done 2026-12-21, §11.1;
  - ~~fields of generic structs~~. Done 2026-12-21, §11.2;
  - ~~workspace path dependencies~~. Done 2026-12-21, §11.4;
  - ~~a `CARGO_TARGET_DIR` other than `target/`~~. Done 2026-12-21: `voltaic_driver::target_dir` reads it (relative to the lock root) for both the cache and the rustdoc scratch directory; `the_cache_follows_cargo_target_dir` pins it.

## 8. A `?` into a declared error type with no `From` (VLT0711)

Plan 95 leaf 4, moved here by the 2026-12-07 ruling on #28. `?` lowers to
`Err(From::from(e))`, so a function declared `-> Result T D` whose body raises an `E`
with `?` compiles only if `From<E> for D` exists. Without one, rustc reports E0277 at the
generated `?`. `crates/voltaic-driver/vlt/conversion.vlt.md` reports it first, at the `.vlt`:

```
error[VLT0711]: `?` raises `probe::Shape` here, and `refused` declares its error as
`Refused`, which has no `From<probe::Shape>`
```

with the `?` as the primary span and the written return type as the related one, so both
types and both spans are named.

**It never fires without a written error type.** An unsigned function's errors are
inferred into a union by #140, which generates every `From` the union needs. The check
reads only functions with a written `Result` return, and only explicit `?`s directly in
their body: a `?` inside a lambda, an `async` or `try` block, a `do` or a nested item
belongs to that, not to the function.

**It never fires on code rustc accepts.** "No `From`" is a claim about every impl that
could exist, so the check answers only where that set is closed, and stays silent
everywhere else:

- **`D` is a private `data` or `errors` of this file, and the file has no `module`.** Then
  every impl that can name `D` is in this file: its `instance From E D`s and its `errors`
  declaration's `from E as V` rows. A generic `instance From a D` counts as any `E`.
- **`D` and `E` are both foreign**: `D` is a type of a dependency whose signatures are
  imported, and `E` is a type of the **same** dependency or a standard one. The orphan rule
  then forbids this crate from writing the impl, and `std` cannot name `D`, so it can only
  be in `D`'s crate, whose signatures say. An `E` from a second dependency is not checked:
  that crate could hold the impl, and its rows list only conversions into its own types. The
  import writes one row per `From` impl of a type, `D from E`, and `D from *` for an impl
  whose source has no path here or is a variable. A `*` row silences the check for `D`.
- Anything else, a `pub` local type (another file of the crate may hold the impl), a type
  from another file of this crate, a generic error type, or a dependency without imported
  signatures, is not checked.

Rows are compared by full path. Each side is read through the file's `import`s, so
`Refused` after `import probe::Refused` and `probe::Refused` are the same type.

Over the repository's 1,183 `.vlt` files (the crates, `examples/` and `tests/`), the check
fires only on its own fixture. Fixtures: `crates/voltaic-cli/tests/ui/from_join.vlt.md` for
the local case, and `crates/voltaic-cli/tests/rustdoc/from_join.vlt.md` with `probe`'s
signatures for the foreign one (`a_question_mark_into_a_dependency_error_with_no_from_is_vlt0711`,
and `without_the_import_no_from_is_known_missing` for its silence without them).

VLT0712 is assigned to this plan and unused.

## 9. The standard library (45f, 2026-12-20)

**A first cut, opt-in.** `voltaic sig --import --std [<dir>]` reads `core.json`,
`alloc.json` and `std.json` from the pinned nightly's `rust-docs-json` component
(`$VOLTAIC_RUSTDOC_TOOLCHAIN/share/doc/rust/json`, which `devenv.nix` now installs) or from
`<dir>`, and writes **one** file for the three, `target/voltaic/sigs/std-<version>-61.vlt.sig`,
where `<version>` is rustc's, made a file-name word (`1.99.0-nightly-1a98b1e13`). It replaces
any earlier `std-*-61.vlt.sig`. Plain `sig --import` does not import `std`: the cut changes
what a few programs infer (below), so a user asks for it. Without the file nothing changes.

**One family, one spelling.** The three crates are converted together
(`sig_import.vlt`'s `convert_family`), because a type a `std` signature names is often
defined in `core` or `alloc`. Each crate's public tree is walked as in §3, and every type it
reaches gets its **canonical** name: a prelude type bare (`String`, `Vec`, `Option`, `Result`,
`Box`), every other one under `std::` (`alloc::collections::BTreeMap` is
`std::collections::BTreeMap`, `core::str::Chars` is `std::str::Chars`). A type another crate
of the family names is looked up by its defining path in that table, so `std`'s
`fs::read_to_string` reads `std::io::Result<String>`. The rows are written in that spelling
already, so the driver adds no crate prefix: `String.len : usize`, `str.len : usize`,
`Vec.push : ()`, `std::path::Path.exists : bool`, `String::new : () -> String`,
`std::fs::read_to_string : a -> std::io::Result<String>`.

**Primitives.** `impl str`, `impl char`, the integer impls and so on are read from `core`'s
primitive items, as methods of the bare primitive (`str.len`). Slices and arrays are not:
Lattice's `owner_of` gives them no owner name to match.

**Left out:** the modules a program does not call through (`arch`, `intrinsics`, `simd`,
`os`, and the unstable ones: `HIDDEN` in `sig_import.vlt`), and everything §3 and §7.1
already leave out. The largest consequence of §7.1 here is that a method whose return type
mentions the type's parameter has no row: `Vec.len` and `Vec.push` are typed, `Vec.iter`
and `Option.unwrap` are not, nor is anything on `Iterator`, which is a trait.

**Reading it.** `dependency_signatures` reads the one `std-*-61.vlt.sig` in the cache (two
files read as none, like a crate locked at two versions), for every file, whatever it
imports, since the prelude needs no `import`. The file is about 15,000 lines; it is parsed
once per process (`STD_SIDECAR`), and each file keeps only the rows whose last name is a
word the file contains, which is what keeps Lattice's linear lookups off 7,000 rows. Rows
are matched by the owner Lattice gives the receiver, so `(String::new ()).len ()` is
`usize` and `out.push x` on a `Vec` is `()`.

**An emitter fix it needed.** A dependency method is a member typed by its return type
(§7.1), so `out.push $ 1 + 2` on a `Vec` had its `out.push` marked as a method and emitted
`out.push()(1 + 2)`. The emitter now emits a method-marked field that is the callee of an
application as one call, `out.push(1 + 2)`. The same was true of any 45d method called with
`$`; `probe`'s fixtures never did.

**Measured** with `voltaic explain --all --json`, debug build, the cache present and absent:

| corpus | calls | resolved, without | resolved, with | methods resolved, without → with |
|---|---|---|---|---|
| `examples/` | 1,457 | 522 (36%) | 705 (48%) | 48 → 213 of 398 |
| the compiler's `crates/*/vlt` | 33,240 | 6,365 (19%) | 21,432 (64%) | 944 → 14,006 of 20,673 |

The compiler's own generated Rust is byte-for-byte the same with and without the file, and
so is every example's and every run case's but one: `tests/run/future_instance.vlt` refuses
with `VLT0130`, because `std::future::ready a` is now typed `std::future::Ready<a>`, and
specialisation then looks for a `Monad` instance of `Ready` rather than of the `Future` the
instance was written for. That is a specialisation limit (an instance over a trait meets a
concrete type that implements it) that typing `std` exposes, and it is why the cut is
opt-in. The analysis cost on the compiler's corpus went from 22 s to 34 s.

**Gates.** `sig_import.rs`: `std_use.vlt` against `std.imported` (the real import, trimmed to
the rows it reaches) is `std_use.stdout`, and `std_use_without.stdout` without it; two
`std` files read as none; `--std` with no JSON names the component; and, only where the
component is installed, the real import writes `String.len : usize`, `str.len : usize`,
`Vec.push : ()` and `String::new : () -> String`. CI has no nightly, so that test skips
there.

**What is left of 45f** (as of 2026-12-21; §10 and §11 are what changed):

- ~~the specialisation interaction above~~. Fixed by §10. `sig --import` still does not
  import `std` by default, for the reasons §11.5 measures;
- ~~methods whose return type mentions the receiver's type parameters~~ (`Option.unwrap`,
  `HashMap.get`, `Vec.pop`). Done, §11.2;
- trait methods on the standard library's traits. `.into_iter` and `.next` are typed where
  the impl itself declares the method (§11.3). A **provided** method (`Iterator::map`,
  `.filter`, `.count`) is not, so #106's option 2 is still not settled (§11.6);
- slices and arrays as owners, which is also why `Vec.iter` and `Vec.first` have no row:
  they are methods of `[T]`, reached through `Deref`;
- the LSP, which reads no imported signatures (#41).

## 10. The traits a type implements (#583, 2026-12-21)

§9's cut stayed opt-in because of one program: `tests/run/future_instance.vlt` writes
`instance Monad Future`, and once `std::future::ready a` is typed `std::future::Ready<a>` the
call `both (std::future::ready n) …` fixes the class parameter at `std::future::Ready`, which
has no instance. The instance is over the trait, and nothing said that `Ready` implements it.

**The row.** The import writes `Owner implements Trait` for every impl of a trait for a
type it reaches, under the same conditions as a trait method (§7.1): the impl is not
blanket, synthetic or negative, it is read from the type it is *for*, and the trait is
public or another crate's. The trait is written by its path and without its arguments, so
`impl PartialEq<str> for String` and `impl PartialEq<String> for String` are one row.

- A trait of the crate being imported has its shortest public path, as a type has
  (`probe::Area`).
- In the standard library's family it has its canonical path (`std::future::Future`,
  `std::iter::Iterator`), looked up in the family table of §9, which now lists traits beside
  types.
- A trait of another crate, in a dependency's import, has the path rustdoc gives it, which is
  where it is *defined* (`core::future::future::Future`), because its public path is not in
  that JSON.

`From` keeps its own row (§8) and has no `implements` row. The real `std` import gains about
4,700 rows this way (15,100 lines to 19,800); 191 of them are `… implements
std::iter::Iterator`.

**Reading it.** `dependency.vlt`'s `implements_of` reads the rows of each dependency a file
imports, and of the one `std` file, into `Declarations::implements`: the owner spelled as
the file imports it (as every imported type is, §5), the trait as written. From the `std`
file a program keeps only the rows whose trait's last name is a word it contains, as §9
does for the other rows.

**Resolving through it.** `crates/voltaic-driver/vlt/implemented.vlt.md`'s `through` runs over
the constructors Lattice found at each site, before specialisation reads them. A constructor
the program declares an instance for is left alone. Any other is replaced by the constructor
of a declared instance when the rows say the type implements **exactly one** of the
program's instance constructors; with none, or with two (a type that is both an `Iterator`
and a `Future`, in a program with an instance over each), it is left as it is and the
existing `VLT0130` names the type.

A row's trait is the program's instance constructor `N` when

- the program imports `N`, and the imported path and the row's path are in the same crate
  and end in the same name. `core`, `alloc` and `std` count as one crate, so
  `import core::future::Future` matches `std::future::Future` and
  `core::future::future::Future`; or
- the program does not import `N` and declares no `data`, `errors`, `type` or `class` of
  that name, and the row's trait is the standard library's and ends in `N`. That is the
  prelude's `Iterator`, written with no `import`.

Comparing the crate and the last name, not the whole path, is what lets a defining path
meet a public one. It would also take `std::fmt::Write` for `std::io::Write`. That costs
nothing today: an instance over a trait is lowered only for `Iterator` and `Future`
(`lowering.vlt`'s `TRAITS`), and if it ever did resolve a copy at the wrong trait, rustc
refuses the generated Rust, where `VLT0130` refused the source before.

**What it does not do.** It gives Lattice no new type and changes no unification: the
receiver is still `std::future::Ready<u8>`. It only renames the constructor a
specialisation site is keyed by, so the copy is `__vlt_both_future` and its parameters are
`impl Future<Output = …>`, which is what the program built before `std` was imported. The
test is that: `an_instance_over_a_trait_answers_for_an_imported_type_that_implements_it`
builds `future_instance.vlt` with `std.imported` in the cache and without it, and the two
`.vrs` are equal.

Inside a template's copy the sites are found by a second walk that reads no imported
signatures (`specialise.vlt`'s `copy_sites`), so nothing in a copy is typed by `std` and
nothing there needs the rows.

## 11. The rest of #45 (2026-12-21)

### 11.1 Closure arguments

An argument written `impl Fn(A, B) -> R`, `impl FnMut(…) -> R` or `impl FnOnce(…) -> R`
is the arrow `(A -> B -> R)`, which is how Lattice's `from_text` already reads the same
text in a written signature. So is an argument whose type is a variable bound by one of
those traits, in the parameter list or in a `where` clause (`F: Fn(u8) -> B`). Other
bounds beside it (`+ Send`) are dropped, as every bound is (§3). Two closure bounds on
one variable, a closure with no argument and a closure with no return type stay opaque,
and so does a closure anywhere but directly in an argument position.

What this buys is the call's **result**: `probe::apply (\x -> x) + k` is `u8`, and the
definition around it is signed. It does not type the closure's body. Lattice does not
push an expected arrow into a lambda's parameters, so in `probe::twice (\x -> k)` the `k`
stays a hole.

### 11.2 Members of generic types

A member row has no scheme, and until now a member whose type mentioned a variable of its
owner had no row. It has one now, and the variable is written **by the owner's position**:
`a` is the owner's first type parameter, `b` its second. `Wrapper.inner : a`,
`Wrapper.get : &a`, `Option.unwrap : a`, `std::collections::HashMap.get : Option<&b>`,
`Vec.pop : Option<a>`.

- For a field the positions are the struct's own parameters.
- For a method they are read off the impl's `for` type: in `impl<K, V, S> HashMap<K, V, S>`
  `V` is `b` because it is the second argument of `HashMap<K, V, S>`, whatever order the
  impl declares its variables in. An impl variable that is not an argument of the `for`
  type as written (`impl<T> Option<&T>`, `impl<T> Option<Option<T>>`) has no position, and
  a return type that mentions it has no row.
- A function row keeps its scheme, lettered in declaration order as before
  (`Wrapper::wrap : a -> probe::Wrapper<a>`). Only member rows are positional.

**At the use.** `Declarations::foreign_method_at` and `field_at` read the row at the
receiver's type arguments (`placed` in `declarations.vlt`): on a `Wrapper<Option<u64>>`,
`.inner` is `Option<u64>`. Three refusals keep it exact:

- a letter past the receiver's arguments refuses the row, and the call stays unresolved,
  with one exception: a **trailing** argument of a type application is dropped.
  `Vec.into_iter : std::vec::IntoIter<a, b>` on a `Vec<u8>` is `std::vec::IntoIter<u8>`,
  because `b` is the allocator `Vec<T, A = Global>` defaults and nobody writes. A row that
  is the missing variable itself, or holds it anywhere else (`Vec.allocator : &b`), is not
  read;
- a variable inside a type Lattice keeps as a single name refuses the row. `[a]` is such a
  name: `Vec.as_slice : &[a]` would otherwise be read as the type `&[a]`, with the letter
  still in it. That one was found the hard way, by `port`: the compiler's own `store.vlt`
  came out as `fn all(&self) -> &[a]`;
- only an imported member is read this way. A local `data Pair k v` names its variables as
  it likes, and its members are read as before.

Because the arguments of a method are not in its row (§7.1), a member typed this way gives
the call its result and says nothing about its arguments: in
`(String::new ()).into_bytes ().into_iter ().next ().unwrap_or k` the result is `u8`
through three generic members, and `k` is not thereby `u8`.

### 11.3 An impl's own associated types

`Self::Item` in a method of an impl is the type the same impl gives `type Item`. So
`impl Iterator for Countdown { type Item = u8; fn next(&mut self) -> Option<Self::Item> }`
is `Countdown.next : Option<u8>`, and in the standard library
`std::vec::IntoIter.next : Option<a>`, `std::str::Chars.next : Option<char>`,
`Vec.into_iter : std::vec::IntoIter<a, b>` and `Option.into_iter : std::option::IntoIter<a>`.
Any other projection (`I::Item`, `<T as Trait>::Out`, `Self::Item` where the impl does not
define it) is still opaque.

### 11.4 Workspace path dependencies

`locked_packages` marked a package `direct` only when it had a `source`. A path dependency
has none, so `--import` passed it by although `dependency_signatures` would have read its
file. `Locked` now says `local` beside `direct`, and a local package another local package
names is imported like any other.

One kind is skipped: a path dependency **written in Voltaic**, which is one with
`.vlt.sig` files under `crates/<name>/vlt/` (`voltaic_driver::publishes_sidecars`). It
publishes its own signatures, which `resolve.vlt`'s `upstream` already reads, and they say
more than its generated Rust's rustdoc does (effect rows, modes, templates). Without that
exception `voltaic sig --import` at this repository's root would run rustdoc over the
compiler's own fourteen crates. `Cargo.lock` does not say where a local package lives, so
the test is that directory, which is the layout `upstream` assumes too.

### 11.5 `std` stays opt-in, and why

§9 named one blocker, the specialisation refusal, and §10 removes it. With it gone the
question was asked again, against the real import (20,842 lines) in this repository's
cache:

| | without the `std` file | with it |
|---|---|---|
| `port` (the compiler's own generated Rust) | passes | passes, byte for byte |
| `examples`, `run` (every program built and run), `ui` | pass | pass |
| `tests/snapshots/generated_rust.txt` | as committed | six `voltaic-lattice/tests/hypotheses` files: `xs.len` on a `Vec` is `xs.len()` |
| committed `.vlt.sig` that `sidecars_current` accepts | all | all but 7 |
| `voltaic sig` over the 252 files of `crates/*/vlt` | 2 report a contradiction | 4 do |
| the same 252 runs, one process each | 5.6 s | 22 s |

Generated Rust is not what stands in the way: every program that compiled is unchanged,
and the one change is a field read that was not valid Rust becoming the call it was meant
to be. Three other things do.

- **Sidecars become a property of the machine.** Seven committed sidecars differ with the
  file present, five of them the compiler's (`cache.vlt`, `compile_tree.vlt`, `lint.vlt`,
  `emit/item.vlt`, `fmt/format.vlt`): each has an unsigned published definition that `std`
  now types. §5 accepted that for a dependency, where it touches the files that import
  that dependency. `std` needs no `import`, so it touches every file, and CI has no
  nightly: a developer who ran a plain `sig --import` for one crate would write sidecars
  that CI calls stale (`VLT0901`).
- **Two Lattice gaps become visible as contradictions.** `voltaic-dap/vlt/serve.vlt` has
  `input : Box (dyn Read + Send) = Box::new $ std::io::stdin ()`: `Box::new : a -> Box<a>`
  makes the right side `Box<std::io::Stdin>`, and Lattice knows no unsizing coercion.
  `voltaic-lsp/vlt/evaluations.vlt` has `Instant::now () + settings.timeout`, an `Instant`
  plus a `Duration`, and Lattice's arithmetic wants one type. Both programs are correct and
  rustc accepts both; `voltaic sig` exits non-zero on them only with `std` imported. The
  build is unaffected, which is why `port` passes.
- **The cost.** The file is parsed once per process, about 65 ms in a debug build, which
  is nothing for `gen` and four times the run for a one-file `sig`.

None of these is a wrong row. They are what typing more of a program does to a Lattice
that was only ever shown the program's own types, and they are the same in kind as the
specialisation refusal was: found by importing `std`, fixed in Lattice. The default can
change when the two contradictions are gone and the sidecar question has an answer
(either `std`-derived types are kept out of a sidecar, or CI imports `std` too). Until
then `--std` is asked for.

A file imported before §10 has no `implements` rows and none of §11's. Nothing in the
cache's name says which voltaic wrote it (`std-<rustc>-61.vlt.sig` names rustc and the
format), so it is read as it is: run `voltaic sig --import --std` again, and delete a
dependency's file to have it re-imported.

### 11.6 Not done: provided trait methods (`.map`)

`xs.iter ().map f` is still unresolved, and §11.2 and §11.3 do not reach it. Three things
are missing, and each is a piece of trait resolution rather than of importing:

- `map` is a **provided** method of `Iterator`. No impl declares it, so no type has a row
  for it; the import would have to give every implementor the trait's provided methods,
  with `Self` and `Self::Item` substituted, across the three crates of the family (the
  trait is in `core`, most iterators are not).
- its return type is `Map<Self, F>` and `F` is the closure's own type. A member row has no
  scheme (§7.1), so `F` and `B` have nowhere to be quantified, and a row is its return type
  only, so the `FnMut(Self::Item) -> B` that would type the closure is not in it. #106
  wants exactly that argument.
- what comes after is `impl<B, I: Iterator, F: FnMut(I::Item) -> B> Iterator for Map<I, F>`
  with `type Item = B`: `B` is not an argument of `Map<I, F>`, so by §11.2 it has no
  position, and reading it needs the bound on `F` solved.

The provided methods whose types need none of that (`count`, `last`, `enumerate`, `rev`,
`skip`) could be imported with the first bullet alone, and that is the smallest next
step. `.map` needs member rows to become schemes with their arguments.

### 11.7 Gates

`sig_import.rs`: `a_closure_argument_a_generic_member_and_an_impl_s_associated_type_map`
reads the rows off `probe.imported`; `generic.vlt` is inferred with the cache
(`generic.stdout`), holes without it (`generic_without.stdout`), and built (`generic.vrs`);
`std_use.vlt`'s `leading` goes through three generic members of the real import's rows;
`a_path_dependency_is_imported_unless_it_publishes_its_own_sidecars` uses `path.lock`.
`declarations.vlt` has `placed`'s three refusals as unit tests, and `dependency.vlt` the
lock file's path dependency.

## 12. Propagation into a dependency (#579, 2026-12-21)

Under `@!voltaic::propagate` a bare call that can fail gets its `?`. Whether a call can
fail is read from `Declarations::fallible`, which `resolve.vlt` filled from `.vlt.sig`
files only. A call into a crate with no sidecar was therefore never fallible, silently:
no `?`, and no word that one might be missing. #579 found it for a sibling module of the
same crate, which is fixed separately (`sibling_without_sidecar.rs`). This section is the
same hole for **another crate**, which has two readable cases and one that is not.

**A Voltaic crate of the workspace with no sidecar.** `qualified_in` reads each
`crates/<name>/vlt/*.vlt.sig`. Beside that it now reads every `.vlt` there that has **no**
`.vlt.sig` (`unpublished.vlt`'s `fallible_in`): each `pub` function with a written return
type of `Result` or `Option` is fallible under `@<crate>::<name>`, the key a call by path
already looks up. A source with a sidecar is not read twice, and
`the_build_is_the_same_once_the_crate_has_its_sidecar` pins that the two routes agree. A
function with no written return type has nothing to read, and stays unknown.

**A name imported from such a crate.** `import kin::first` then `first text` is a call by a
bare name. For a crate with sidecars `upstream` lists the crate's published names bare;
for one without, `discharge.vlt`'s `known_with` now takes each imported path, looks its
`@<crate>::<name>` up, and lists the local name. `tests/crate_without_sidecar/` has both
forms.

**A Rust dependency with imported signatures.** `absorb` knows the row of every function
it reads. When the dependency is a crate (not `std`) and the row returns `Result<…>` or
`Option<…>`, it lists the function as fallible: under `@<full path>` for a call by path
(`probe::classify n`, `Point::try_new x`; `path_want` now tries `@<the path as written>`
first), and under the bare name an `import` gives it (`checked n`). `propagate.vlt` is the
fixture: `propagate.vrs` with `probe`'s signatures has `probe::classify(n)?` and
`checked(n)?`, and `propagate_without.vrs` has neither.

`std` is left out on purpose. Its rows are read by every file, whatever it imports, and
every crate of the compiler is `@!voltaic::propagate`: listing `String::from_utf8` and its
kin as fallible would change what those files build to whenever the `std` file is in the
cache, which is the property §11.5 measured as intact and wants kept. A method of a
dependency type (`p.checked ()`) is not listed either; propagation keys methods by name
alone, and a dependency's `get` would become the `get` of every receiver (§7.1).

**Not done: saying so when it cannot be read.** The ticket's other half is that the build
reports a call into a dependency whose row it cannot read: a Rust crate with no imported
signatures, an item the import left opaque, or a Voltaic function with no written return
type. `without_the_import_a_call_into_a_dependency_is_not_propagated` records today's
silence. Two things are needed that this change was not given:

- **a diagnostic code.** None is assigned, and the batch's rule is to use only assigned
  ones;
- **a ruling on its severity.** It cannot be an error. §2's count for this repository is
  33 function-call spellings into its eleven imported dependencies; CI has no nightly and
  so no imported signatures, and every one of those calls would be reported there. Most
  are infallible (`blake3::hash`, `serde_json::to_value`), and the source has no way to say
  so at the call. A warning in the `VLT10xx` lint band, raised only for a call that is not
  already under a `?`, an `else` or a `case`, is the shape that fits; whether 33 warnings
  on the compiler's own build are acceptable, or the lint is off by default, is the
  owner's call.

## 13. Provided trait methods, first cut (#623, 2026-12-22)

§11.6 named three missing pieces and said the first could be imported alone. This is that
piece.

**What is imported.** A trait's **provided** method (one with a body in the trait) is now a
member row of every type that implements the trait and does not override it. The row is
the method's return type with `Self` replaced by the implementing type, written as §11.2
writes it, and `Self::Name` by the type the impl gives `type Name` (§11.3):
`std::str::Chars.count : usize`, `std::str::Chars.last : Option<char>`,
`std::str::Chars.rev : std::iter::Rev<std::str::Chars>`,
`std::fs::File.read_to_string : std::io::Result<usize>`, `String.max : String`, and in the
fixture crate `Countdown.pair : (u8, u8)` from `fn pair(&self) -> (Self::Reading,
Self::Reading)`.

**How.** `provided_in` (`sig_import.vlt`) walks each trait a crate reaches and keeps, for
every provided method that takes `self`, its return type as a template in which `Self` and
each `Self::Name` are marks. `impl_rows` fills a template from the impl's own `for` type
and associated types (`filled`) for each name rustdoc lists in the impl's
`provided_trait_methods`, skipping a name the impl declares itself: rustdoc lists every
provided method there, overridden or not. The trait is keyed by its defining path, so in
the standard library's family an impl in `alloc` or `std` finds a trait of `core`.

**The rules it keeps.** They are §7.1's and §11's, unchanged.

- A method row is its return type. A provided method whose result names a variable of its
  own has no row: `map` (`Map<Self, F>`), `filter`, `collect`, `sum`, `fold`, `zip`.
- The whole signature must have an image, as for a declared method, so a provided method
  with an argument Lattice cannot spell has no row either.
- A provided method competes by name like a declared trait method: with two traits giving
  one type a method of one name, neither is typed, and an inherent method wins over both.
  A provided method that ends with no type writes no row at all, where a declared one
  writes its bare `method` line; nothing reads that line without a type beside it.
- A bound on the method (`rev` wants `Self: DoubleEndedIterator`, `copied` wants
  `Item = &T`) is not checked. A type that does not meet it gets the row, a call rustc
  refuses is typed, and rustc refuses it: Lattice computes what the emitter writes and
  does not decide what is well-typed.

**The file.** The `std` import goes from about 20,800 lines to 39,884 (1.8 MB), and the
import itself takes 7.4 s in a debug build. §9's filter still keeps, per file, only the
rows whose last name is a word of the file.

**What is left of #623.**

- `.map`, `.filter` and `.collect`, and every provided method whose result names its own
  variable. They need what §11.6's second and third bullets say: member rows that are
  schemes carrying their arguments, and a projection through a conditional impl
  (`impl<B, I: Iterator, F: FnMut(I::Item) -> B> Iterator for Map<I, F>`). The first cut
  also stops at one adapter: `Enumerate<I>`'s `Item` is `(usize, <I as Iterator>::Item)`,
  a projection §11.3 keeps opaque, so `.enumerate ().next ()` has no row.
- A dependency's type that implements a trait of the standard library: `Countdown:
  Iterator` in the fixture crate has `next` and not `count`. The trait's definition is in
  `core`'s JSON, which a dependency's import does not read.
- `Vec.iter` and the rest of `[T]`, reached through `Deref`. Slices have no owner name
  (§9), and that has not changed.
- Making the `std` import the default. Measured again with this build; §11.5's table still
  holds and the numbers are in the ticket's report.

**Gates.** `sig_import.rs`: `a_provided_trait_method_is_a_row_of_each_implementor` reads the
rows off `probe.imported`; `provided.vlt` is inferred with the cache (`provided.stdout`);
`std_use.vlt`'s `letters` and `ending` go through `Iterator::count` and `Iterator::last` on
`std::str::Chars`, from rows of the real import.

## 14. Member schemes, Deref and the default std import (#623, 2026-12-23)

The rest of #623, in the Voltaic 4 foundation batch (doc 138 §3.3, batch 2 B). §13 left
four things; this section is three of them and says what is left of the fourth.

### 14.1 Member schemes

§11.6 named what `.map` needs: a member row that is a scheme carrying its arguments, and a
projection through a conditional impl. Both are now imported.

**The row.** A method whose return type names a variable that is not a position of its
owner (§11.2) used to have no row. It now has a **member scheme**: its whole type with the
receiver first, every variable a letter of its own and none of them positional.

```
std::str::Chars.map : std::str::Chars -> (char -> a) -> std::iter::Map<std::str::Chars, (char -> a)>
std::slice::Iter.filter : std::slice::Iter<a> -> (&&a -> bool) -> std::iter::Filter<std::slice::Iter<a>, (&&a -> bool)>
std::iter::Map.next : std::iter::Map<b, (__vlt_Item<b> -> a)> -> Option<a>
Option.map : Option<a> -> (a -> b) -> Option<b>
Result.map_err : Result<a, b> -> (b -> c) -> Result<a, c>
```

A row is a scheme when its type has an arrow outside every bracket (`is_scheme`), which a
return-type row never has, so the two need no other mark. Three rules make the type say
what trait resolution would:

- **A variable bound by a closure trait stands for its arrow wherever it is named**,
  in the method's own generics and in the impl's (`closures_of`). `map`'s `F:
  FnMut(Self::Item) -> B` makes the `F` in `Map<Self, F>` the arrow `(char -> a)`, which is
  what ties the closure's result to the iterator `map` returns, and `Map<I, F>`'s impl
  writes its receiver `Map<b, (__vlt_Item<b> -> a)>`, so `type Item = B` is the arrow's
  result: the conditional impl's bound is solved by unification rather than by a solver.
- **`I::Item` of an impl variable is the projection `__vlt_Item<I>`** (`PROJECTION`),
  written only in a scheme. Lattice reads it through the iterator's own `next` row, or its
  `next` scheme, or its `into_iter` (`scheme.vlt`'s `item_of`). That is what `Filter`,
  `Enumerate`, `Zip` and `Chain` need: `Filter<I, P>`'s `Item` is `I::Item`.
- **A provided method's scheme** is written once per trait with `Self` marked, and filled
  per implementor (§13) after its own letters are moved past the impl's (`shifted`), so
  `Wrapper<T>`'s `tagged<U>` is `probe::Wrapper<a> -> b -> (b, a)`.

**At the call.** `Obligation::Member` carries a method call's argument types. `apply`
hands a scheme to `scheme.vlt`'s `member_call`, which instantiates it, unifies its receiver
with the call's (a projection there is only a hole) and each parameter with its argument
once the parameter's projections are read, and answers the result. Three things keep it
from deciding more than it may:

- **The instance is numbered by the constraint, not the store**, from `SCHEME_BASE`: the
  solve re-applies every constraint each round, so the same call must get the same
  variables each time, and the store is not open during the solve.
- **A scheme answers only when it fits and is settled.** Nothing is bound when the receiver
  or an argument does not unify, nor while the result still names one of the scheme's own
  variables (`unquantified`), and only bindings of the program's own holes are merged.
  `collect`'s and `sum`'s results are the caller's choice (`B: FromIterator`), so their
  scheme answers nothing and the type comes from the context, as rustc takes it.
- **Arguments are typed only where a scheme can read them.** In the deep scope a method
  call's arguments were typed already; elsewhere they are typed only when a dependency
  gives a member scheme to a method of that name (`Scope::schemed`). A lambda argument is
  the arrow from its parameters to its body (`generate_nested.vlt`'s `argument_type`),
  taking the same holes it took before, so with no imported scheme no type moves.

Measured on `crates/voltaic-cli/tests/rustdoc/iterate.vlt.md`, unsigned, with the trimmed
`std` rows: `kept k = ((String::new ()).chars ().filter (\c -> …)).next ().unwrap_or k` is
`char`, through `filter`'s scheme and `Filter.next`'s projection, and `counted`, which
counts what `.map` returns, is `usize`.

### 14.2 `Vec.iter` through `Deref`

`[T]`'s methods are now rows of the owner `slice` (`is_primitive_for` takes an impl on
`[T]` for the slice primitive, and `positions_of` gives `[T]` its element as position `a`),
read from `core`'s primitive and from the `impl<T> [T]` blocks `alloc` adds with no
primitive item of its own (`loose_slice_impls`). An impl of `Deref` writes its `Target`
beside the owner, and `derefed` replaces that by the target's method rows under the
owner's name for every method the owner does not have itself, re-lettering a slice's
element to the owner's position: `Vec.iter : std::slice::Iter<a>`, `Vec.first :
Option<&a>`, `Vec.contains : bool`, `String.chars : std::str::Chars`, `String.trim : &str`.
A target that is a type with no arguments works the same way (`PathBuf` to `Path`). A
target's member scheme is not copied, because its receiver is the target and not the owner.

### 14.3 The `std` import is the default

A plain `voltaic sig --import` now imports the standard library beside the dependencies,
from the pinned nightly's `rust-docs-json` (`VOLTAIC_RUSTDOC_TOOLCHAIN`, `devenv.nix`) and
no other: the file it keeps is named by that nightly's `rustc --version`
(`pinned_std_file`), a cached file of that name is left alone and one of any other version
is replaced. `--no-std` skips it, and without the component a note says so and the
dependencies are imported as before. `--std` still imports the standard library alone.

The file grows from 39,884 lines (1.8 MB) to 48,721 (2.5 MB) with §14.1's and §14.2's rows.

**Measured**, this build, the real import (48,721 lines) in the cache against none:

| | without the `std` file | with it |
|---|---|---|
| `port` (the compiler's own generated Rust) | passes | passes, byte for byte |
| `examples`, `run` | pass | pass |
| `ui` | passes | `discharge_std_call.vlt.md` builds: `std::env::var` is typed, so its `else` discharges |
| `tests/snapshots/generated_rust.txt` | as committed | 10 hunks: a field read on a `Vec` becomes the call (`xs.len` is `xs.len()`, `y.push`, `x.max`), and `discharge_std_call` above |
| committed `.vlt.sig` | all agree | 9 differ: hole numbers in 8, and `render.vlt`'s `labels`, typed `Option<Box<std::iter::Once<?>>>` against the written `dyn Iterator` (§11.5's unsizing gap) |

Without the file every committed artefact is unchanged, which is what the gate checks.

**What the default does not settle** is §11.5's sidecar question: a committed sidecar is
a property of the machine that wrote it once `std` types more of its file, and CI has no
nightly. That question is the owner's (doc 138 R6) and is recorded in the batch's report
rather than decided here.

### 14.4 What is left

- A dependency's type that implements a `std` trait (`Countdown: Iterator` has `next` and
  not `count`): the trait's definition is in `core`'s JSON, which a dependency's import
  does not read.
- A `where` equation on an impl (`Copied<I>` where `I: Iterator<Item = &T>`) is not read,
  so `Copied`'s and `Cloned`'s `Item` stay a variable and their `next` answers nothing.
- A projection other than `Item`, such as `U::IntoIter` in `zip`'s and `flat_map`'s
  results, still leaves the row out.
- Receiver modes: a `std` method's `&mut self` is still `std_receiver.vlt`'s table, not a
  row; #518 reads that table.
- The LSP reads no imported signatures (#41).

**Gates.** `sig_import.rs`: `a_provided_trait_method_is_a_row_of_each_implementor` reads
`tagged`'s scheme off `probe.imported`; `an_iterator_chain_is_inferred_from_member_schemes_and_deref`
and its `_without` twin run `iterate.vlt.md` with and without the trimmed rows;
`provided.stdout`'s `marked` is now `(?14, u8)`, and
`a_plain_import_imports_the_standard_library_unless_told_not_to` covers §14.3 without the
nightly. `sig_import.vlt` tests `lettered`,
`shifted`, `is_scheme` and `derefed`; `scheme.vlt` tests `peeled` and the instance's
numbering.

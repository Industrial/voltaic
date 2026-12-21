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
| `impl Point { pub fn norm(&self) -> f64 }` | `Point.norm : f64` and `Point.norm method` (§7.1) |
| `impl Area for Circle { fn area(&self) -> f64 }` | `Circle.area : f64` and `Circle.area method` (§7.1) |
| `impl From<Shape> for ProbeError` | `ProbeError from probe::Shape` (§8) |
| `impl From<std::num::ParseIntError> for ProbeError` | `ProbeError from *` (§8) |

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
field has no scheme of its own to quantify it in. A trait's own items are not imported;
its impls for the crate's types are, as methods (§7.1) and as `From` rows (§8).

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
- A return type that mentions a variable of the impl or of the method has no row, because
  a member has no scheme to quantify it in (`Wrapper.get : &T`).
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

`crates/voltaic-cli/tests/rustdoc/methods.vlt` is the fixture: `methods.stdout` with the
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
  - `impl Fn(A) -> B` arguments. Lattice's `from_text` already reads them, so they could map
    rather than stay opaque;
  - fields of generic structs;
  - workspace path dependencies. They are found when imported, but `--import` takes only
    packages with a `source`;
  - ~~a `CARGO_TARGET_DIR` other than `target/`~~. Done 2026-12-21: `voltaic_driver::target_dir` reads it (relative to the lock root) for both the cache and the rustdoc scratch directory; `the_cache_follows_cargo_target_dir` pins it.

## 8. A `?` into a declared error type with no `From` (VLT0711)

Plan 95 leaf 4, moved here by the 2026-12-07 ruling on #28. `?` lowers to
`Err(From::from(e))`, so a function declared `-> Result T D` whose body raises an `E`
with `?` compiles only if `From<E> for D` exists. Without one, rustc reports E0277 at the
generated `?`. `crates/voltaic-driver/vlt/conversion.vlt` reports it first, at the `.vlt`:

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
fires only on its own fixture. Fixtures: `crates/voltaic-cli/tests/ui/from_join.vlt` for
the local case, and `crates/voltaic-cli/tests/rustdoc/from_join.vlt` with `probe`'s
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

**What is left of 45f:**

- the specialisation interaction above, after which `sig --import` can import `std` by
  default;
- methods whose return type mentions the receiver's type parameters (`Vec.iter`,
  `Option.unwrap`, `HashMap.get`): a member has no scheme; this is §7.2's generic-struct gap
  and the bulk of what stays unresolved;
- trait methods on the standard library's traits (`Iterator::map`, `.into_iter`), which this
  importer does not read for any crate (§3), so #106's option 2 is not settled yet;
- slices and arrays as owners;
- the LSP, which reads no imported signatures (#41).

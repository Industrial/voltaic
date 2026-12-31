# Changelog

Notable changes per release. `docs/RELEASING.md` is how a release is cut.

Entries for shipped versions are left as they were written, so an older one may
cite a file or a channel that no longer exists — `docs/NIXPKGS.md` and the
nixpkgs route in 0.1.1 below, for instance, both retired in 0.2.0.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and
versions follow [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### 4.0.0 (in progress)

**Voltaic 4: smaller, more English, workspace-wide** (#503). The release notes below are
written for 4.0.0 and collect the per-ticket entries that follow them; the version is still
3.1.0 until the release commit. Batch 10 of `docs/138 - Voltaic 4 Plan of Plans.md` refuses
most retired spellings with `VLT0118`; the ones that still build are listed under *Not yet
refused* below.

**The surface.** Every change below is a respelling of Rust that 3.x already reached; the
generated Rust is the same.

| 3.x | 4.0 | |
|---|---|---|
| `a && !b \|\| c` | `a and not b or c` | #506 |
| `xs.map (\x -> x * 2)` | `xs.map (x -> x * 2)` | #507 |
| `main : ()` and a closing `()` line | neither | #508 |
| `c.bump ()`, `String::new ()` | `c.bump!`, `String.new!` | #509 |
| `println! \-> "{a}"`, `assert_eq! \-> a \-> b` | `print "{a}"`, `assert_eq a b` | #510 |
| `x := v` from an inner scope | `x = v` | #511 |
| `std::fs::read_to_string` | `std.fs.read_to_string` | #512 |
| `x = (parse a)?` | `x = parse a`; `~parse a` keeps the `Result` | #513 |
| `head (&ys)`, `mut n = 0`, `move \x ->`, `async`, `const fn` | written by the compiler where the use needs it | #514, #518–#521 |
| `Point { x = 1, y = 2 }` | `Point x: 1 y: 2` | #515 |
| `newtype`, `errors` | `data`, with `@repr transparent` and `from` | #522 |
| `instance C T`, `given <T: C>` | a `C` block under `data T`, `C t =>` | #523 |
| `union`, `extern` blocks, `static`, `unsafe` | a `rust` block | #524 |
| `impl Fn(i32) -> i32` | `(i32 -> i32)` | #525 |
| `with`, `continue` | `do h` or a lambda; the rest of the body under its guard | #526 |
| `return v` | the function's result: a ladder row's value, a search or fold over a loop, a recursive helper | #526 |

**Upgrading from 3.x.** `voltaic migrate` with no flag runs every 4.0 rewrite in order, each
proven against the Rust the file generated, and writes the prefix that passed; `--only
continue` and then `--only return` are the two rewrites held to your tests instead. The 4.0
migrator reads 3.x only: a 2.0 or 0.x tree goes through 3.1.0 first. `docs/MIGRATION.md`
§3.12 has the commands in order, the dry-run report, what is refused and why, and one
entry per surface and keyword ticket; downstream projects also move their `voltaic-driver`
and `voltaic-diag` build-dependency pins to `=4.0.0`.

**Not yet refused.** These 3.x spellings still build after batch 10, because the migrator
cannot yet rewrite every case alone: a record built with braces (#515), `given` in a
signature (#523, #527) and a written `mut` (#518). The
keyword table is not cut yet (#527), so the words leaving it are still reserved.

**Measured.** Over the compiler's own source, all 17 crates on the 4.0 surface, Voltaic
saves 1.024x of the characters of the Rust it generates, where 3.1.0 saved 0.977x and
generation 1 1.002x, and 1.679x of the lines, where 3.1.0 saved 1.500x and generation 1
1.544x; over the examples, 2.011x of the characters (`docs/144 - Voltaic 4 Measurements.md`
§1.5, measured on the 4.0 tree and re-run at the release).

- **The 3.x spellings are refused** (batch 10; #506, #507, #509, #510, #511, #512, #513,
  #519, #522, #524, #525, #526). A check after parsing,
  `crates/voltaic-driver/vlt/retired.vlt.md`, refuses each with `VLT0118` and the 4.0
  spelling in its help: `::` outside a `rust` block or a verbatim macro body, `:=`,
  `name! \->`, `&&`, `||`, a prefix `!`, a backslash lambda, `()` as an empty argument list
  after a method, a path or a bracketed callee, Rust-style `fn(…)`, `impl Fn(…)` and
  `dyn Fn(…)` types, a written `move`, and the words `newtype`, `errors`, `with`,
  `continue`, `union`, `static`, `unsafe` and an `extern` block. `@!voltaic::propagate` and
  a written `?` the compiler supplies itself are now errors rather than warnings.
  `voltaic migrate` reads through an entry point that skips the check, so the 4.0 migrator
  still reads 3.x. `VLT1003` is no longer emitted. Each refusal has a `ui/retired_*` case and
  a `migrate4/retired/` fixture (`migrate4_retired.rs`). The formatter now starts a long
  labelled record that is the value of a ladder or pattern row, other than the last, on the
  line under the `=`.

- **`return` is refused** (#526, the owner's ruling of 2026-12-28). `VLT0118`, with the
  replacement in its help (`ui/retired_return`, `migrate4/retired/retired_return`). The
  compiler's own crates no longer write it (239 sites before, doc 141 §7.2): `voltaic
  migrate --only return` rewrote 8, 11 became ladder rows by hand, and by the owner's ruling
  of 2027-01-01 the other 220 are ladders, guards, searches, folds and recursive helpers
  rather than labelled breaks: the rewrite adds no `'done` label. Fixtures that said
  `return` and are not migrator inputs are 4.0 too (the formatter's, and the `ui/` cases of
  other retired spellings).
  The linear check (#144) reads a `break` out of a labelled block as it read a `return`: what
  the block bound and still holds is refused at the `break`, and what was held before it is
  merged at the block's end (`ui/linear_return`, `ui/linear_labelled`). The `return` rewrite
  now also reaches a member of a `pub(crate) data` or `pub(crate) class` block. `return`,
  `continue`, `with` and `deriving` are names wherever their construct cannot stand
  (`run/keyword_freed`, `run/early_exit`).
- **The `instance` header is refused** (#523). `VLT0118` at the header's first word, with
  the `given` list it may carry (`ui/retired_instance_header`, `ui/retired_instance_foreign`,
  `ui/retired_instance_given`). An instance is a class block without the word, anywhere in
  the file or under its type; a bounded inherent block, or one for a type with a lifetime,
  has no Voltaic 4 spelling and is written in a `rust` block, which is what `voltaic lift`
  now writes for one. The plan-98 `instance` refusal in `annotate` is gone, since this one
  covers it. `instance` is a name wherever a header cannot stand (`run/keyword_freed`).
- **The 4.0 documentation** (#542). `docs/MIGRATION.md` §3.12 states which spellings batch
  10 refuses and which still build, and each surface and keyword entry names its refusal
  fixture. The book under `www/` describes the 4.0 surface as batch 10 leaves it; its
  `voltaic lift` page shows `lift` followed by `voltaic migrate`, since `lift` still writes
  3.x spelling. `docs/GRAMMAR.md`, `docs/DECLINED.md` and `docs/CONFORMANCE.md` are
  regraded so that no row cites a removed construct as current. `docs/RELEASING.md` has the
  4.0.0 release steps.

- **The surface freezes, and a file can state its edition** (#532, doc 143 §3).
  `docs/STABILITY.md` is the policy: for all of 4.x the syntax, what a program means, the
  diagnostic codes and the interface file's major version are frozen, and the bytes of the
  generated Rust are not. A later surface change is a new edition, read by every 4.x. A file
  states one with `@!voltaic.edition "4.0"` before its first item, a crate with
  `[package.metadata.voltaic] edition = "4.0"` in `Cargo.toml`, the file winning; neither
  means `4.0`. An edition this voltaic does not read, a marker after the first item and a
  second marker are `VLT0152`. Every difference between editions is registered on the
  lexer's and the parser's `edition.vlt.md` pages, which
  `every_edition_difference_is_registered` enforces. A test-only edition, `test`, read only
  under `VOLTAIC_TEST_EDITION=1`, reserves `probe` and exercises the dispatch
  (`crates/voltaic-cli/tests/edition/`). Attribute paths may now be dotted
  (`@!voltaic.propagate`), read into the `::` spelling the compiler keeps. The generated
  Rust of every existing program is unchanged.

- **Four constructs are removed by the construct census** (#536, `docs/DECLINED.md`):
  operator declarations (`infixl`, `infixr`, `infix`), pattern synonyms, `over` and the
  broadcast operators `.+ .- .* ./`. Each was used in no file of the compiler's source or
  the nixos-dotfiles tools, checked by hand. Each still parses and is `VLT0118` with a help
  naming its replacement; `voltaic migrate` reads it and its new `operator`, `synonym` and
  `over` rewrites write the call, the written-out pattern and the assignment, each gated
  on the same Rust. A broadcast has no rewrite, since its lowering depended on types. The
  examples moved to `tests/unreachable/`, `docs/GRAMMAR.md` grades the four rows
  `UNREACHABLE`, and `concept_budget.rs` asserts the 150 reachable constructs that remain,
  so a new construct needs one deleted.

- **The dry run's `open` refusals are gone** (#505). Of the 19 the whole-corpus dry run
  listed as rewrite defects, 11 now migrate with identical Rust and 8 are refused as
  manual by name. `record` labels a construction followed by `and`, and the parser ends a
  labelled construction at `and` as it does at `&&`; a ladder given as a field's value
  stays on the line under its label, and the formatter prints a block value there.
  `newtype` forgives the field row a merged `errors` block's `data` publishes in the
  sidecar. `dotted` opens a space in `{String::from("x")}` so the hole does not read as a
  method call, and refuses as manual a head nothing above the file names. A crate's
  dependencies and workspace members are read from its `Cargo.toml` when there is no
  `Cargo.lock`, so a never-built workspace can name a sibling crate. `arrow_type` keeps
  the brackets of `Box (dyn Fn() -> v)` and leaves a multi-line `rust` block alone.
  `macro_call` takes a last argument that runs below the call, a block written after `$`
  (and the formatter keeps that block beneath it). Manual: a typed tuple lambda parameter,
  Rust's newline-less `print!`, and an instance whose class is declared below its type.

- **`propagate` no longer writes `~` into a file written for 4.0, and `propagate_default`
  deletes the `?` the default supplies** (#513). A file with no `@!voltaic::propagate` reads
  the same as 3.x source and as 4.0 source, and `propagate` held it to the 3.x reading
  alone, so on a file rustc rejects either way, such as a crate's file that does not build
  alone, it wrote `~` before calls 4.0 already propagates and changed their Rust. It now
  compares rustc's error counts for the two readings, with retired spellings let through,
  and marks only a file that has more errors armed; otherwise it leaves the file and reports
  it for review. `propagate_default`, the first rewrite that reads a file as 4.0, deletes each
  written `?` whose deletion keeps the Rust and the sidecar byte-identical, with its brackets
  and, in `(~f a)?`, the `~`. By the owner's ruling of 2027-01-01 on #513, a written `?`
  stays legal where the compiler does not propagate: on a statement whose value is
  discarded, on an `is` scrutinee or condition, on a bare name or field, and on a call the
  compiler cannot see is fallible. #513's criterion is now *no `?` the compiler supplies
  remains*. Reading a call's fallibility from its type (doc 140 §7.2) moves to 4.x (#842);
  `docs/DECLINED.md` records both.
- **The compiler's own sources cross `headers`, `propagate_default` and `mut`** (#513,
  #518, #523). Run over every crate's `vlt/`, `examples/` and the test corpora, except the
  files #845 rewrites for #526: `headers` deleted 31 `instance` headers in 21 files
  (lattice 13, emit 8, diag 5, driver 3, fmt 1, mcp 1) and 70 in 60 fixtures;
  `propagate_default` deleted 17 supplied `?` in 11 files; `mut` deleted 496 written `mut`
  in 138 files (lattice 140, parser 63, emit 23, fmt 16, lexer 10, ast 5, diag 4, ts 2,
  driver 225, lsp 4, seed 2, cli 1, examples 1). `watch_command`'s `@cfg test` inherent
  block moved under `data Dir` by hand, which moves one `#[cfg(test)]` static above the
  struct in its Rust; every other crate's generated Rust and every golden is byte-identical.
  `examples/binder.vlt.md` writes its blanket instance as `Display t => Describe t`. #845's
  files still hold 3 `instance` headers, 5 supplied `?` and 133 removable `mut`, so
  `instance` is not refused yet. The g4 seed is refreshed in the same commit, since the
  previous blob refused the crossed `voltaic-diag`'s top-level class blocks as `VLT0148`.
- **`voltaic semver`, `voltaic refactor` and `voltaic diff --semantic`** (#531, #534, doc
  143 §2 and §4). `semver <old> <new>` compares two directories of interface files and
  names the smallest version bump doc 143 §2.1's rule table allows — a gained effect, a
  mode that asks for more, a new field or variant of a published type are major; an added
  definition, a lost effect, a dropped `requires` are minor; moved hashes and template
  source are a patch; a renamed parameter alone is none. `--base <rev> <dir>` regenerates
  both sides from source with the current compiler, `--check <bump>` fails on a declared
  bump smaller than the verdict, and `--json` answers the shared document. The reader takes
  the 3.x sidecar (with a `.hash` file beside it) and the 4.0 interface file's new lines.
  `refactor rename <path>:<line>:<column> <new>` edits through the language server's own
  rename, also renames a published name in the files that import it, and writes only when
  each file's generated Rust is identical up to the substitution (`VLT0712` otherwise);
  `refactor reorder <file> <name>...` writes only when every hash holds and the Rust holds
  the same items. `diff --semantic <base>` classifies each definition of the changed files
  as `unchanged` (text moved, hash held), `renamed`, `changed`, `added`, `removed` or `api`.
- **`voltaic refactor move`, renaming by module path, and `sig --semver` as the one-file
  `semver`** (#534, doc 143 §2.2 and §4). `refactor move <crate::module::name> <file>` cuts
  a definition from its file, adds it to another existing file of the same crate, and moves
  the imports with it: the target gains the imports and sibling definitions it reads, the
  file it left imports it back when it still uses it, and every other source importing it
  from the old module imports it from the new one. It writes only when the whole crate's
  Rust holds the same items once `use` lines are set aside and the new path reads as the
  old, and rustc then accepts the crate (`VLT0712` otherwise, naming rustc's first error —
  a move that needs a private sibling is refused this way). Moving a `pub` definition is
  reported as a major bump. `refactor rename` also takes `crate::module::name` (or
  `crate.module.name`) in place of `<path>:<line>:<column>`. `sig <source> --semver
  <recorded>` now uses `voltaic semver`'s rule table and report, notes that it is the
  one-file form kept until 5.0, and fails on a major bump; its fixtures moved to
  `crates/voltaic-cli/tests/semver/<kind>/{before,after}/`, run by `semver.rs`.

- Tests that start git clear `GIT_DIR`, `GIT_WORK_TREE`, `GIT_INDEX_FILE`,
  `GIT_COMMON_DIR` and every `GIT_CONFIG*` variable from the child's environment through one
  helper, `crates/voltaic-cli/tests/isolated_git/`, so a test run from a git hook no longer
  acts on the hook's repository; `git_isolation.rs` reproduces the accident and fails on a
  test that starts git any other way.

- **One seed again: `seed/voltaic-g2.wasm` is retired** (#504, doc 142 §7). Every
  crate in `seed/GENERATION` is `g4`, and `fixpoint` was green on the g4 blob from two
  clean clones before and after the deletion. `./bootstrap.sh` accepts only `g4`, the
  `seed-refresh-g2` moon task is gone, `GENERATIONS` is `["g4"]`, and `seed/SEED.md`
  records g2's provenance as history. The g4 table now reads `built by: g4` with its
  `previous blob`, since every g4 blob after T1 was a refresh (#32 Q1), and `blob.rs`
  has a test showing that its invariant check refuses a self-built blob with no
  `previous blob`.
- **An instance may live in any file, and more features cross files and crates** (#530,
  #523; the owner's ruling of 2026-12-28 lifts *an instance sits in its class's file*,
  doc 138 Q20). A top-level class block for a type the file does not declare — a type of
  another file or crate, a foreign type, a type constructor — is `instance` with the word
  deleted: `Shape u32`, `Label Square`, `Monad (Result e)`; for a type the file declares
  it is still `VLT0148`. A class block under a type for a Voltaic class of another file
  that writes no signature takes the class's published signatures. An instance of a class
  over a type constructor written away from its class is published in its own file's
  sidecar and reached by importing the class's name from that file. A state-indexed record
  whose fields are all `pub` gets a `pub` marker, publishes it as `|: markers Door
  __vlt_s` in its sidecar, and a literal in another file or crate is filled in from it.
  `@derive … via` accepts an imported wrapper and leaves `W(&self.0)` to rustc.
  `crates/voltaic-cli/tests/cross_file_features.rs` builds and runs a two-crate workspace
  that uses each from both sides.

- **Units of measure and open records cross files and crates** (#530). A `pub unit` is
  imported like any name, `import crate::measure::{m, s}`; its file publishes `|: unit` and
  `|: dimension` lines in its sidecar and stays the one file that declares each dimension's
  wrapper and arithmetic, so the importer imports `M`, `S`, `MPerS` and writes no operator,
  and two importers or a downstream crate can never write one twice or break the orphan
  rule. A dimension the unit's file never declares is `VLT0141`, with the help to derive it
  there. A `pub` function over an open record publishes its opening as `|: opens greet 0
  __vlt_record_name name: String`, and a file that calls it with a record it declares
  implements the published trait for that record, in that file.

- **The `.vlt.sig` sidecar is a versioned interface file** (#529, doc 143 §1). It opens
  with `# voltaic interface 1.0`, carries `edition 4.0`, and now holds every fact another
  file or crate needs: constructors with their arity (`Owner.Ctor variant N`), instances
  (`instance Class Type`), exported `macro_rules!` (`name macro`) and the `vh1` hash of
  each published definition, last. A reader refuses a newer major with `VLT0908` and
  warns on a newer minor, naming the line kinds it skipped, with `VLT0909`. Every new
  kind is shaped so a 3.x reader skips it. `voltaic sig --check` compares the files with
  their sources and writes nothing, and every published crate now ships its `vlt/**/*.sig`.
  `docs/INTERFACE.md` is the format reference.
- **`voltaic check` skips rustc when nothing rustc reads has changed** (#538, doc 143 §5).
  The key is the emitted Rust's token stream, with comments and layout removed and doc
  comments kept, plus the package's other files and lockfile, the compiler,
  `rustc --version --verbose`, the arguments and the flags in the environment. Only a run
  with no diagnostics is recorded, under `target/voltaic/check/` (`VOLTAIC_CHECK_STORE`
  moves it). A `--` comment or a reformat no longer runs rustc, and a renamed local
  still does. `--no-skip` or `VOLTAIC_NO_SKIP=1` always runs it, `--verify-skip` runs it
  on a hit too and fails if it disagrees, and `--explain-skip` says which happened.
  `check --watch` skips the same way.

- **A dependency outside the workspace layout is read through its interface files**
  (#529, doc 143 §1.5). An import of a crate that is not `<root>/crates/<name>/` is
  resolved from `<package>/vlt/*.sig`, where `<package>` is the directory `cargo metadata`
  gives for it: a registry crate, a git checkout or a path dependency. The answer is
  cached under `target/voltaic/`, named for `Cargo.lock`'s hash, so cargo is asked once
  per lock file, and never from inside a build script. A crate now builds against
  another's interface files with the other's sources absent.
- **An imported macro needs no `@voltaic::macro` when its crate publishes it** (#529,
  doc 139 OQ9): a name the imported crate's interface file lists as `name macro` is
  called as a macro.
- **`voltaic hash --emit` and `--check` act on the interface file's hash section**
  (#529, doc 143 §1.7). No `<file>.hash` sidecar is written any more, and `voltaic
  migrate` deletes one it finds beside a file it migrates. The plain and `--json` outputs
  are unchanged; the corpus's expected hashes are now `.hash.expect` files.
- **The language server skips rustc the way `voltaic check` does** (#538): a save whose
  emitted Rust and inputs match the last clean rustc run publishes that clean verdict
  without running rustc. `VOLTAIC_NO_SKIP=1` in the server's environment turns it off.

- **Errors propagate by default (#513, doc 140 §7).** A fallible call whose value is used
  passes its failure up with no `?` in every file, not only under `@!voltaic::propagate`;
  `~e` keeps the `Result` or `Option` as a value. The attribute says nothing any more and
  is reported as `VLT0118` with the replacement in its help (a warning until the g2 seed
  retires with #504, then an error). `voltaic migrate`'s new
  `propagate_default` rewrite deletes it, right after `propagate`, gated on identical Rust;
  every rewrite before it reads its file as 3.x read propagation (`PropagationReading`),
  so an unarmed 3.x file still migrates to what it meant. The g4 seed is refreshed and the
  compiler's crates, examples and fixtures drop the attribute. A written `?` the compiler
  now supplies is `VLT0118` too (a warning until #504), outside a file with an unsigned
  function, where the `?` still infers its error union; the language server shows each
  supplied `?` as an inlay hint. The propagated second walk runs in every file, and
  `voltaic migrate` runs the 4.0 rewrites over a 2.0 file in the same run as its 3.0 pass.
  Fixed: a `where` function's tail (#763), a call to an `async` function (#764) and a
  binding returned just below it (#765) no longer get a `?`; a `?` written on a do-bind,
  which built to `??`, is reported (#762).

- **`voltaic migrate` has the 4.0 framework** (#505, doc 142 §2). A 3.x file — and now a
  literate `.vlt.md` page, which `migrate` used to skip — goes through the registered 4.0
  rewrites in order, each gated, and is written with the prefix that passed; the report
  names the first rewrite that refused. On a page only the code blocks change: a rewrite
  that touches a prose line is refused and the page's prose is compared byte for byte
  before the write. Each rewrite declares a gate shape (`Identical`, strict;
  `AlphaIdentical`; `NamedDifference`; `ItemSet`; `BoundsHoisted`; `Tests`), and every
  shape but `Tests` also requires the sidecar unchanged and the result a formatter
  fixpoint. `--only <rewrite>` and `--until <rewrite>` run a slice of the registry. The
  default pass holds seven rewrites so far, in doc 142 §3.1's order: `shadow_rename`
  (#516), `macro_call`, `words`, `lambda`, `bang_call`, `unit_tail` and `record` (#510,
  #506, #507, #509, #508, #515, all below); the rest arrive with their tickets. The
  `AlphaIdentical` gate reads the Rust's code alone, so a new name in a comment or a
  string does not count as a capture, aligns a record shorthand with its long form, and
  ignores the emitter's line wrapping.
- **Imported signatures type iterator chains and `Deref` (#623).** A dependency's or `std`'s
  method whose result names a variable of its own (`.map`, `.filter`, `.fold`, `Option.map`,
  `Result.map_err`) is imported as a member scheme, its whole type with the receiver first,
  and Lattice instantiates it at the call with the call's argument types, a lambda as the
  arrow from its parameters to its body. A closure-bound variable stands for its arrow, and
  an adapter's `I::Item` is a projection read through the iterator's `next`, so
  `(s.chars ().filter p).next ()` is `Option<char>`. `[T]`'s methods are rows of `slice`, and
  a `Deref` impl gives its target's methods to the owner: `Vec.iter`, `Vec.first`,
  `String.chars`. A plain `voltaic sig --import` now imports the standard library too, from
  the pinned nightly's `rust-docs-json`, keeping the file named by that nightly's version;
  `--no-std` skips it. Without an imported file nothing changes. Doc 112 §14. CI now installs that
  nightly's `rust-docs-json` and imports `std` before its gates, and the committed sidecars,
  goldens and snapshot are generated with it (doc 138 R6; the toolchain is recorded in
  `seed/SEED.md`). `ui/discharge_std_call` builds now that `std::env::var` is typed, and is
  a `run/` case.
- **A binder in a member may not reuse a field's name, nor `it` (#516).** Inside a member
  with a receiver, every parameter, local, pattern binder, lambda parameter and draw named
  like a field of the receiver, or `it`, is refused with the new `VLT0302` *FieldShadow*,
  labelled at the binder and at the field. A bare name in a member now means exactly one
  thing: a field, a local or the receiver, which also makes #497's `self` misprint by
  `voltaic fmt` unreachable from a program that builds. A member without a receiver
  (`Counter::new count = …`) is unaffected. The language server marks each bare field read
  in a member with a `property` semantic token. The compiler's own shadows are renamed
  (`_local`, `each`), alpha-identity checked. Doc 140 §3. `voltaic migrate` renames
  such a binder for you: `shadow_rename` is the first rewrite of the 4.0 pass, gated by
  alpha-identity with `VLT0302` admitted on the side before it. `voltaic fmt` refuses the
  shape with `VLT0302` rather than formatting it.
- **Macros are called like functions** (#510, doc 139 §7). `print "{a} {b}"`,
  `assert_eq (a + 1) b`, `vec 1 2 3`, `write f "…"`: a call whose name is a `macro_rules!`
  of the file, an import marked `@voltaic::macro`, or one of Rust's standard macros
  becomes the macro call, unless a local, parameter, function, constant or plain import of
  the file names it. `print` lowers to `println!` at every arity; Rust's `print!` is
  `std::print`. The standard macros are one table (`voltaic_ast::STD_MACROS`), which the
  four lists that used to repeat it (`const_eval`, `unit_row`, Lattice's `infer_row`, the
  emitter's format slots) now read. A name that is both a function and a `macro_rules!` of
  the file is the new `VLT0174` (`MacroAmbiguous`). `panic "x"` and `assert (c)` are no
  longer `VLT0118`; the bare names still are. `name! \->` keeps working in the window, and
  `voltaic migrate --only macro_call` respells it.
- **`!` calls with no arguments** (#509, doc 139 §6). `c.bump!`, `xs.iter!.copied!.sum!`,
  `String::new!`, `answer!`, `(s.on_click)!`, `counts.borrow_mut![at]`: a `!` glued after a
  name, a path, a `.member` or a closing `)` is the call `f ()` makes, and ends it, so
  `assert_eq c.count! 3` passes two arguments. A `!` glued to a `.member` no longer opens a
  verbatim macro body. `f! x` at the head of an application is the new `VLT0172`
  (`ApplyAfterCall`). `f ()` keeps working in the window, and
  `voltaic migrate --only bang_call` respells it.
  **At refusal the fallback flipped** (doc 139 §2.3): a bare `name!` is a macro call only
  when `name` is a `macro_rules!` of the file, a marked or published macro import, or one of
  Rust's standard macros, and nothing nearer binds it; any other name is the call, so
  `counter!` calls a function from a `rust` block or a dependency. The bare `f ()` is
  therefore `VLT0118` like the rest, `.must` is written `.must!`, and a `!=` glued to the
  name or bracket before it (`a.len!=0`) is the new `VLT0173` (`GluedNotEqual`).
  A refinement's implied subject takes the call too: `(xs where len! > 0)` is
  `xs.len! > 0`. `migrate4/bang_call` respells a bare `f ()` the file does not define and
  appends the `!` to `.must`.
- **`and`, `or` and `not` spell Rust's `&&`, `||` and `!`** (#506, doc 139 §3). They sit at
  the symbols' rungs and build the same nodes, so the Rust is byte-identical; `not` binds as
  `!` does and is also bitwise not, and a ladder row splits on `and` where it split on `&&`.
  After `is`, `or` continues the pattern; alternatives that run on into a value are
  `VLT0170` *OrAfterIs*, and `VLT0140`'s help says how to bracket the test. In the window
  `and` and `not` stay names wherever 3.x used them: each is an operator only when an
  operand follows it. The `migrate4/words` rewrite respells a file,
  bracketing a test before `||`, and refuses a name `and`/`not` as manual.
- **Lambdas drop the backslash** (#507, doc 139 §4). `x -> body` at the start of an
  expression slot is a lambda — found by a slot scan over names and bracketed groups to the
  `->` — and a typed parameter is bracketed, `(c : char) -> …`. Both spellings parse in the
  window and build the same `Expr::Lambda`. A lambda as a juxtaposed argument, a typed
  parameter without brackets and a constructor parameter are `VLT0171` *LambdaShape*. The
  `migrate4/lambda` rewrite deletes the backslashes after
  `migrate4/macro_call` has run.
- **A record is built like a labelled call** (#515, doc 141 §2). `Point x: 10 y: 20` on one
  line, or the constructor alone with one `label: value` per indented line beneath it,
  with `...base` last; `x: x` is the shorthand and stays Rust's `Point { x }`. It is the
  same `Expr::Record` as the braced form, so the Rust is unchanged, and the braced form
  still builds in the window. A positional value in a construction, labels on a tuple
  constructor and a construction passed unbracketed as an argument are `VLT0146`
  *ConstructionShape*. A member of a `data` block no longer reads a glued `field:` label
  as a read of the receiver's field. The `migrate4/record` rewrite
  relabels a file and refuses the value-only update `p { x = 99 }`
  as manual; the emitter drops brackets around a spread, which Rust never needs.
  **Refused since batch 10:** the braced construction and the value-only update are
  `VLT0118`, and the compiler's own source and its corpora are written with labels.
  `voltaic fmt` brackets a record laid out beneath its head when a `,` follows it in a
  list or a tuple, putting each element on a line of its own when two are laid out, and
  keeps a record on one line before a statement that opens with `*`, `-` or `&`, which
  would otherwise read as an operator continuing it. The rewrite no longer mistakes a
  `--` inside a string for a comment. `voltaic lift` writes a struct construction with
  labels too, and lifts one with a spread (`..base`) instead of keeping it in a `rust`
  block, so its records pass `voltaic check`.
- **A body that ends in a statement returns `()`** (#508, doc 139 §5). The closing `()`
  line a unit function needed and the signature `main : ()` are both optional: Lattice
  types a block whose last line is a binding, a nested item, or a `loop` left by a plain
  `break` as `()`, and `print`/`println!`/`eprint!`/`eprintln!` as `()`, so a
  signature-free `main` ending in either reaches `fn main()` where 3.1.0 reported
  `VLT0128`. A tail that is a value is still returned, and rustc says so for `main`.
  `VLT0113` *UnitTail* is retired and its number is never reused. The `migrate4/unit_tail`
  rewrite deletes each `()` tail and each
  top-level `: ()` signature whose deletion leaves the generated Rust byte-identical.
- **Dotted paths** (#512, doc 141 §1). `.` separates modules, types and associated items as
  well as fields and methods: `std.fs.read_to_string path`, `Vec.new!`,
  `std.sync.Mutex.new 0`, `import std.fmt.{self, Write}`, `Counter.start : u32 -> Self`,
  `| e is Expr.Item { item, .. } =`, `&std.path.Path` in a type. A dotted chain whose head
  is a bare name is read by doc 141 §1.3's order (a value in scope, then a module, then a
  type, then letter case) by the new driver pass `dotted`, which builds the same `Path`
  the `::` spelling builds, so the generated Rust is byte-identical. Two new refusals:
  `VLT0502` (`DottedHeadAmbiguous`), a head that is a value in scope and a module or type
  the file claims; `VLT0503` (`UnknownDottedHead`), a lowercase head that is no local,
  module or dependency. `::` keeps working in the window, and
  `voltaic migrate --only dotted` respells it. Hover and go-to-definition follow each
  segment of a dotted path.
- **Borrows inferred at call sites** (#514, doc 141 §6). An argument written bare to a
  parameter typed `&T` or `&mut T` is emitted `&x` / `&mut x` when the argument is a place
  rooted at a `let` or at a parameter of a signed function, and its type is `T` or one
  rustc's deref coercion reaches `T` from (`String` → `&str`, `Vec T` → `&[T]`, `PathBuf`,
  `OsString`, `Box T`). The parameter types are this file's written signatures (functions
  and methods), a dependency's imported signatures (#45), and a sibling's sidecar for a
  name imported from `crate::`. Lattice now unifies such an argument with the parameter's
  referent instead of the reference, and an argument still unknown waits until the calls
  are released, so an untyped binding (`xs = vec! [3, 4]`) keeps its own type. Generic,
  `impl`, `dyn` and unknown parameters get the argument as written; rustc's `E0308` there,
  and `E0382` after a by-value call, are mapped back with a help naming `&x` or `x@clone`.
  An explicit `&x` stays legal; no clone is ever inserted. `docs/DECLINED.md`'s row is
  lifted with doc 140 §6's text. The `migrate4/borrow` page (not registered) deletes each
  written `&` the inference reproduces, with the parentheses it leaves.
- **`mut` is inferred from use** (#518, doc 141 §4). A binding written without `mut` is
  emitted `mut` when Lattice finds a use that mutates it: an assignment or compound
  assignment to it, a write through a field or index of a binding that holds its value,
  `&mut x` (written or inferred by #514) or `x@unique`, a method taking `&mut self` (this
  file's, or std's: the collections' table and, new, std trait rows such as
  `Iterator::next`, #681 item 1), at any depth and inside closures, or a mention in a `rust`
  block. This covers a `let` (`let mut`), a parameter of a single-equation function
  (`mut name: T`), a pattern binder (`Some(mut v)`, `for mut x`), and a `let` holding a
  closure that mutates a capture and is called (`let mut add = |x| …`). A use whose
  binding's type Lattice did not settle is left to rustc; `E0596`/`E0384` are mapped back
  with a help naming `x@unique` or the method's signature. A written `mut` stays legal.
  `tests/check/immutable_assignment.vlt.md` becomes `tests/run/mut_inferred_assign.vlt.md`.
  The `migrate4/mutable` page (rewrite `mut`, not registered) deletes each written `mut` on
  a `let` the inference reproduces.
- **A body whose result is `()` reads its last line as a statement** in mode inference, so
  `f x = consume x` infers `x` as `consume x; ()` did (shared, not owned) (#518 prerequisite).
- **`move` inferred where a closure escapes** (#519, doc 141 §8). A closure written without
  `move` is emitted `move` when it escapes (part of a function's result whose written type
  is an `impl` or a `Box`, or passed to `std::thread::spawn` or to a same-file parameter
  written `'static` or `Box`) and some capture would otherwise be taken by reference: a
  `Copy` capture, or one the body only reads, mutates or lends. `x@owned` on a capture
  forces it. A written `move` stays legal. rustc's `E0373` on a closure Voltaic could not see
  escape is mapped back with a help naming `@owned`. The `migrate4/moving` page (rewrite
  `move`, not registered) deletes each written `move` the inference reproduces.
- **std receiver modes as rows** (#681 item 1). `std_receiver` gains the `&mut self`
  methods of std's traits (`Iterator`, `DoubleEndedIterator`, `io::Read`, `BufRead`,
  `io::Write`, `Seek`, `fmt::Write`, `Hasher`), read through a type's `implements` rows,
  and an iterator is also recognised by a std `next` method of its own.
- **#513, the switch:** under `@!voltaic::propagate` a call whose value goes to a `Result`- or `Option`-typed parameter, an ascription or an `is` test keeps its value instead of propagating (doc 140 §7.1); an unsigned function gets its inferred error union (doc 105 §6, doc 140 §7.2); `VLT0717` *PropagationAmbiguous* warns where the value could be the `Result` or its payload (a `{x:?}`-only binding, a non-printing macro argument). Rewrite page `migrate4/propagate`, not yet registered.
- **#680:** a function that takes a fallible callback is no longer read as fallible from its sidecar, so its call sites get no wrong `?`.
- **#520:** `async` is inferred for a free function that awaits a call to an async function of its file; `@async` marks a function that awaits nothing and, above a local binding, a block that is a future value (doc 140 §9). Rewrite page `migrate4/async` (file `migrate4/async_inferred.vlt.md`, since `async` is a keyword and cannot name a module), not yet registered. A member of a class block is inferred the same way and reads `@async` above its signature, and `voltaic sig` prints `async` in the row of a function or member marked `@async` (#688).
- **#521, `const` inferred:** a private free function whose row is empty, whose parameters and result are written primitive types, and whose body uses only the const-safe list is emitted `const fn`; a published function never is (Q15), and no `#[must_use]` is emitted. A module-scope value is written `NAME : T = v` with no keyword and is a `const` (`pub` stays `pub const`); `VLT0150` *ModuleValueNotConst* refuses one rustc could not compute (help: `@lazy`) and one of an interior-mutable type, which is never `const`. The 3.x migration gate against recorded Rust forgives an inferred `const fn`, which no run-time call can observe.
- **Plain `=` reassigns from an inner scope (#511).** `x = v` at the same depth binds a new
  name; in an inner scope (a loop or guard body, a nested block, a closure body) over a name
  bound outside, it assigns to that binding, and `mut` is inferred. In a member a bare field
  name assigns to the field, and `p.x = v`, `xs[i] = v`, `*r = v` assign at any depth.
  Before the meaning changed, every inner-scope shadow in the tracked corpora was renamed by
  the inner-shadow half of `migrate4/shadow_rename` (4 files, alpha-identity gated). A
  pattern that would assign some names and bind others is `VLT0303`; the lint `VLT1008`
  names an inner `=` that binds a misspelt new name nothing reads. `migrate4/reassign`
  respells `:=` as `=`; a same-depth `:=` is manual. `:=` stays accepted until refusal.
- **`newtype` and `errors` merge into `data`** (#522, doc 141 §3). `@repr transparent` above a
  one-field `data` is the layout promise `newtype` made, emitted where `newtype` put
  `#[repr(transparent)]`, on the line after the derives. A `data` whose variants end in their
  message gains the contextual `from` before a variant's one field,
  `| Parse from std.num.ParseIntError "not a number: {0}"`, which emits the `impl From<T>`
  `errors` emitted; `from` on a variant without exactly one field is `VLT0147` *FromShape*.
  `newtype` and `errors` still build in the window. The `migrate4/newtype` rewrite writes both as `data`, gated `Identical`, and
  refuses a `newtype` whose constructor is not named for its type as manual.
- **An instance is a block under its type** (#523, doc 141 §4, same-file case). A class block
  under a `data` may now name a foreign class (`std.fmt.Display`, or a bare name the file
  imports or the prelude holds), carry a bound clause (`Display a => Display`), or be a
  `Self` block carrying an attribute for the inherent impl; such a block is the `impl` the
  3.x `instance` emitted. Class blocks also work under a tuple or enum `data`, not only a
  record. **`given` is replaced**: the `=>` clause accepts a trait with juxtaposed arguments
  and the variable last (`Into String t`, `From t u`, `IntoIterator (Item = u64) i`) and
  `?Sized t`; the signature's `where` may bound a lifetime (`where 'b: 'a`), names the
  signature's variables (`where i.IntoIter: Clone`) and reads an arrow bound as `Fn`; an
  `ALL_CAPS` array length no constant declares is a `const N: usize` parameter. A clause and
  a `where` now share one Rust `where`. `instance` and `given` still build in the window.
  The `migrate4/headers` rewrite (gate `ItemSet`) moves a same-file instance under its type
  and refuses an instance for a type declared elsewhere as manual until #530; the
  `migrate4/given` rewrite (gate `BoundsHoisted`) retires `given` in signatures and refuses a
  body that names a type parameter. `VLT0120`'s help names the clause's shapes.
- **A top-level class block may stand anywhere in the file that declares its type**
  (#523, the owner's ruling of 2027-01-01, doc 141 §4.6), as #530 let it stand in any file:
  `std.fmt.Display Square` below `data Square` is `instance std.fmt.Display Square` with the
  word deleted, no longer `VLT0148`. A header with no members is the instance alone, at the
  top level (`Error Diagnostic`) or under a `data` (`Error`), an empty `impl`.
  `migrate4/headers` therefore deletes `instance` where the header stands, attribute,
  `=>` clause and all, and the Rust is byte for byte what it was, so an instance in a
  later code block than its type, one whose move would have reordered the `impl`s, and one
  of a class declared below its type all lose the word now. Only a `given` header and an
  attributed inherent block still move under the type. **`VLT0148` is narrowed** to the
  one class block the parser still refuses: an attributed block of a class this file
  declares, written under its type, whose attribute was silently dropped from the `impl`;
  the help names the top-level block that keeps it.
- **A function type is a parenthesised arrow** (#525, doc 141 §6). A parameter's or a result's
  `(a -> b)` is `impl Fn(a) -> b`, curried arrows uncurried; a field's, a variant's, a type
  argument's and an arrow nested in another arrow are `fn` pointers. `fn (…)`, `dyn (…)`,
  `dyn FnOnce (…)` and `impl FnMut (…)` override the default. `VLT0136` narrows accordingly:
  six `ui/arrow_*` cases now build and are replaced by `run/arrow_positions.vlt.md`; a local
  binding's ascription is still `VLT0136` (`ui/arrow_in_ascription.vlt.md`). The Rust-style
  `fn(a) -> b` still builds in the window. The `migrate4/arrow_type` rewrite writes every Rust-style function type as an
  arrow, gated `Identical`; nothing in it is manual.
- **#524, the hatch:** `union`, `extern` blocks, `static` and every `unsafe` (functions, classes, instances, blocks) are written in `rust` blocks in Voltaic 4 (ruling Q18); `extern "C"` on an exported function stays, as a contextual marker (Q8), and so does `@unsafe no_mangle`. `migrate4/hatch` moves each construct into a `rust` block holding the Rust the compiler already emitted for it. `docs/GRAMMAR.md` gains the `HATCHED` grade, *reachable only through a `rust` block*, checked by `grammar_inventory.rs`. A `rust` block that only reads a local (`unsafe { *p }`) no longer makes it `mut` (#518's rule now reads assignments, `&mut`, indexing, method calls and a macro's first argument), which had left rustc's `unused_mut` warning on the 4.0 spelling of an unsafe block.
- **#526, `do h`, `with` and `continue`:** the effect handler is written `do h` with its block, beside `with h` in the window. `migrate4/with` respells `with h` as `do h` and the callback bind `with v = f args` as `f args $ \v ->` with the rest under it (identity-gated); `migrate4/continue` puts the rest of a loop body under the condition that lets it run, for a pattern binding with `else continue` and a ladder whose rows all exit (gated on tests; a nested `continue` is manual). `deriving` is confirmed dead. `return` stays a keyword: a re-census after #513's switch finds 276 of its 3,505 sites (7.9%) that propagation could ever remove, and doc 141 §7.2 recommends keeping it as a recorded exception.
- **#528, the `par` hint:** the language server offers `par` on a sequential list comprehension whose body `par` admits, whose element, result and captures are known-sendable by a cautious structural reading, and whose body is not trivial: a `Hint`-severity diagnostic `VLT1007` *ParallelEligible* and a code action that inserts `par ` before the `[`. The lint is `allow` by default, so no build prints it; `voltaic check --hints par` lists the sites, in the usual diagnostic format and in the `--json` report.
- `voltaic fmt` prints every Voltaic 4 spelling in its canonical form instead of respelling it into 3.x: `!` calls, `and`/`or`/`not`, lambdas without the backslash, labelled records (one line when every value is one operand and it fits in 100 columns, else one field per line), dotted paths in expressions, patterns, imports and an associated definition's owner, a place's `=`, `do h`, an inferred module `const`, `from` on a variant, `data Meters f64`, an indented `rust` block, and class blocks under their type. A bracketed pattern test before a word `or` keeps its brackets, `(not mask) & flags` keeps its, `Counter.start` is no longer printed `Counter.Counter::start`, and a member that assigns its field with `=` is no longer refused with VLT0302 (batch 6 A; #506–#526).
- `./vlt-fmt.sh --check` holds a crate's own `vlt/` to the formatter only once `seed/GENERATION` marks it `g4` (doc 138 §3.4, Q3); the 4.0-spelled fixtures are no longer exempt.
- **tree-sitter and the editors read both spellings (batch 6 B).** A call line such as `assert_eq a b` no longer merges into the binding on the next line with no `ERROR` node (doc 139 §1.2 finding 5): the scanner declines a bracket break onto a line at the enclosing block's column. The grammar learns the 4.0 spellings beside the 3.x ones: `and`/`or`/`not` and the `and` ladder split (#506), bare lambdas with every row of doc 139 §4.1's table as a corpus case (#507), `x.f!` calls that take no verbatim body (#509), dotted imports, paths and `Type.member` declarations (#512), `from` variants in `data` (#522), class blocks with dotted, constrained and `Self` headers, under a `data` or at the left margin (#523), opaque Rust bodies in `rust` blocks, injected as Rust (#524), parenthesised arrow types (#525), `do h` handlers (#526), `=` reassigning a place (#511) and the `const`-less module value (#521). `and` and `not` are coloured as keywords by all four highlighters. The batch 5 editor-gate exemptions (`GRAMMAR_PENDING`) are gone.
- **The 4.0 migrator's output is the formatter's, and it refuses less** (#505, #688,
  batch 6 C). Each rewrite's change is laid out as `voltaic fmt` would lay it out, within
  the lines it changed, so a migrated page needs no `fmt` afterwards; the 19 `migrate4/`
  fixture pages `vlt-fmt.sh` exempted are canonical now. `borrow` keeps written every `&`
  it cannot prove the inference supplies, instead of refusing the file: it asks the
  inference the build asks, deletes alike in calls spelled alike, checks its result
  against a second inference, and leaves `&` in unsigned definitions that take arguments.
  Over the corpus `borrow` went from 133 refused files to none. `async` and `propagate`
  hold each trial to the sidecar as well as the Rust, and `with` writes its lambda as
  `v ->`. Refusals a design names as hand edits now begin `manual:`.
- **`migrate4_dry_run.rs`** runs the 4.0 default pass over the whole corpus and compares
  its refusals with a recorded list, each classed `manual`, `unbuilt`, `formatter` or
  `open` (doc 142 §4.3); `migrate4_commute.rs` has one test per row of doc 142 §3.3.
- `voltaic lift` keeps the indented `rust` block it writes for an item it cannot express, now that the formatter keeps the spelling it is given, where it used to be printed as `rust """` (batch 6 integration).
- **The compiler certifies itself, as a ratchet** (#540, doc 144 §5). `certify.rs` runs
  `voltaic sig --deny panic,diverge` over every crate's `vlt/` and holds the result equal to
  `crates/voltaic-cli/tests/certify/exceptions.txt`: a new exception fails until it is added
  by hand, a removed one until the list shrinks (`VOLTAIC_UPDATE=1`). The baseline is 130
  `panic` and 1,591 `diverge` definitions; `docs/STATUS.md` lists them per crate with a
  reason. `scripts/lift_coverage.py` and doc 144 §6 record `voltaic lift` on five real
  dependencies for #533 leaf 1: every file round-trips, and 94% of the code stays in `rust`
  blocks.
- **`voltaic sig --deny` covers the dependency closure** (#533 leaves 2 and 3, doc 93 §10.20;
  the owner continued after leaf 1 on 2026-12-31, doc 144 §6.4). `--closure <Cargo.toml>`
  reads the resolved graph with `cargo metadata --offline`, lifts every normal dependency's
  source with `voltaic lift`, infers its rows with the new `voltaic_driver::certify`, and
  refuses an item whose row carries a denied effect. An item Voltaic could not read (a `rust`
  block, a macro outside the standard table, a call through `dyn` or a passed function, FFI,
  a file that does not round-trip) is unknown and fails every `--deny`, named by package,
  file and item. `--vouch <file>` accepts reviewed unknown items, one
  ``<package> <version or *> `<item>` <reason>`` per line, and lists each in the output with
  its reason; a vouch never overrides an inferred effect. Certificates are cached under
  `target/voltaic/certificates/`, keyed by package, version, features, source text and
  compiler, or under `--cache <dir>`. Fixtures: vendored crates in
  `crates/voltaic-cli/tests/closure/`.
- **#524 and #525 finished.** A parenthesised arrow in a local binding's ascription, a
  module-scope value's type and a type alias is the `fn` pointer, as in a field, where it used
  to be `VLT0136` (`run/arrow_ascription.vlt.md`); Lattice reads a written `fn(a) -> b` as the
  arrow it is, so the ascription no longer warns `VLT1004`. The retired words are names
  wherever their construct cannot stand: `extern` is the export marker only before its ABI
  string, `unsafe` the 3.x construct only before an indented block, `class`, `instance` or
  `extern` and after a signature's `:`, `impl` and `dyn` keywords only where a type begins,
  and `union` and `static` only at the left margin, so `scaled dyn impl` and
  `scaled extern unsafe` are calls and a field may be called `union`
  (`run/keyword_freed.vlt.md`). `ui/retired_hatch_items.vlt.md` refuses the `extern` block,
  `unsafe class` and `unsafe` function. `docs/GRAMMAR.md` regrades *Function pointers and
  `Fn` bounds* `SUGARED`, as doc 141 §6.2 says.

## [3.1.0] - 2026-12-23

**Voltaic 3.1.** The first release after 3.0, built from what using 3.0 turned up:
the parser, emitter, Lattice and `voltaic migrate` fixes found by the 3.0.0
acceptance check and by equilibrium carrying 3.0.1 to its downstream projects,
and the repository rewritten as literate Voltaic. No 3.0 program changes meaning;
see *Upgrading from 3.0.x* below for the two things to re-run.

**The repository's own source is now literate Voltaic** (#488). The compiler's fourteen crates, the examples and the fixture corpora are `.vlt.md` pages: Markdown prose around `voltaic` code blocks, which build to the same Rust with the prose as doc comments. The files that stay plain `.vlt` are the ones whose plainness is what a test is about, and `tools/literate/stay.txt` lists them. **A 3.0 user who writes plain `.vlt` is not affected:** the language, the plain suffix and every command are unchanged, and a mixed project builds. The one visible difference is that `voltaic new` scaffolds a literate `src/app.vlt.md`; `voltaic new --plain` writes `src/app.vlt` as before. `docs/137 - 139 - Literate Everything.md` is the plan.

**Upgrading from 3.0.x:** `voltaic sig` and committed `.vlt.sig` sidecars now print a written receiver mode (#653), so re-emit sidecars with `voltaic sig --emit` after upgrading, or `VLT0901` reports them stale. `voltaic_lexer::Token` gains a public field, `fresh_line` (#667).

- **A hole holding a bare integer is Rust's indexed placeholder when the format string has arguments left over for it** (Industrial/voltaic#636). `format! \-> "{1}-{0}" \-> a \-> b` emits `format!("{1}-{0}", a, b)`, and a spec rides along (`{0:>3}`, `{1:?}`). The rule is: the string is a macro argument followed by more `\->` arguments than its `{}` holes take. That program was a rustc error before (*argument never used*), so nothing that built changes: with no such argument the hole is still the expression, and `println! \-> "{1}"` prints `1`. Computed holes in the same string keep working (`"{x + 1} {0}" \-> a`).

- **A turbofish is refused by name, with the ascription in its help** (Industrial/voltaic#637). `(…).collect::<Vec<_>> ()`, `.parse::<u32> s` and `size_of::<u64> ()` were `VLT0101` *expected a line break after the statement* (`VLT0103` in a path). They are now `VLT0118` *Voltaic has no turbofish*, whose help spells `xs : Vec u8 = (…).collect ()`, the ascribed expression, and a `rust` block for a call whose type no value carries. The decline itself (plan 62, `docs/DECLINED.md`) stands: no new surface.

- **A list of two or more items after `recv.method` is the method's argument** (Industrial/voltaic#638). `s.trim_start_matches ['&', '*']`, on one line or on a chain's continuation line, was read as an index and failed with `VLT0101` at the comma. It is the call `s.trim_start_matches(['&', '*'])`, as `.extend [1, 2, 3] v` already was (#15 Q2). One bracketed expression after a field is still an index, so `p.xs [0]` is unchanged.

- **Two rustc errors gain a hint** (Industrial/voltaic#658). An error raised inside a verbatim macro body (`vec![double 1, double 2]`) notes that the body is copied through as Rust and names both ways out: Rust syntax in the body, or `\->` arguments. `print line` (rustc's E0423 *expected function, found macro*) gets `write print "{line}"`; any other macro called like a function gets `name! \-> x`.

- **A comprehension with three or more generators lowers to nested `for` loops** (Industrial/voltaic#659). `[a + b + c | a in xs.iter (), b in xs.iter (), c in xs.iter ()]` was rejected by rustc (*captured variable cannot escape `FnMut` closure body*): the middle closure had to be `move` and so took `xs`. The loops push into a `Vec` that is then collected into whatever the context asks for, so a set, a map and an ascribed binding work as before, in the same order. One and two generators still emit `map` and `flat_map`.

- **A format string that mixes `{}` holes with computed holes prints its values in the order written** (Industrial/voltaic#666). `println! \-> "{} {x + 1}" \-> a` emitted `println!("{} {}", x + 1, a)`: every computed hole was placed before the `\->` arguments, so the two values came out swapped, silently. The arguments are now woven in hole order, `println!("{} {}", a, x + 1)`. With an indexed hole in the same string (#636) the `{}` holes are numbered instead. **This changes what an affected program prints.** No program in the corpora was affected.

- **A chain's continuation line applies to the whole chain, also after a link with arguments** (Industrial/voltaic#667). `s`, then `.replace "a" "b"`, then `.to_uppercase ()` on its own deeper line read the last line as `"b".to_uppercase`; it is now `s.replace("a", "b").to_uppercase()`. A `.name` on the same line as an argument still belongs to that argument. A program that put a field read of its last argument on a continuation line (`v.push p`, then `.x`) now reads it as a field of the call; write `v.push p.x`. `voltaic_lexer::Token` gains the public field `fresh_line`, set on the first token of a continuation line, so code that builds a `Token` by hand must name it.

- **A `()` receiver after a leading-dot method is refused, and the list argument has one canonical spelling** (Industrial/voltaic#668). `.trim_start_matches ['&', '*'] s.trim ()` transpiled to `().trim_start_matches(['&', '*'], s.trim)`, which only rustc refused. It is now `VLT0115` *the receiver of `.trim_start_matches` is `()` here*, whose help spells the bracketed receiver and the receiver-first call. `voltaic fmt` already wrote a spaced list argument as `v.extend ([1, 2, 3])`, receiver first and parenthesised; `docs/GRAMMAR.md` now says so, and a fixture pair pins it. The bare list (`.extend [1, 2, 3] v`, `v.extend [1, 2]`) is still read.

- **`else` inside a string's hole reads a written type, and reads a sibling's members with no sidecar** (#651). `held : Option u32 = …` then `print "{(held else 7)}"` was `VLT0701`, although the same `else` bound to a name built; a name mentioned in a hole now records its type for `else`. `(book.at 9 else 0)` on a type declared in a sibling file was `VLT0704` until `voltaic sig --emit` had been run; the sibling's source now gives each member's written `Result<..>` or `Option<..>`, the same rows its sidecar gives.

- **Lattice: a member's receiver is raised by its callee's type, not by its name** (#652). With `Stack.push` taking `&mut Self` and `Log.push` taking `&Self`, a member calling `it.log.push ()` was raised to `&mut Self`, and a caller holding only a shared reference was refused with `VLT0601` or failed in rustc. The callee is now the member of the receiver's own type where that type is declared in the file, and the raise lands on the one caller, not on every definition of its name. A member that was `&mut Self` only through such a name clash is now `&Self`. A callee whose `&mut Self` is written is read too: `add = it.stack.push 1` over a written `push : &mut Self -> u32 -> ()` was emitted `&self`, which rustc rejected (`E0596`).

- **`voltaic sig` and the sidecar print a member's written receiver mode** (#653). A member written `bump : &mut Self -> usize` was listed `@ it shared` when its body only read, because the listing printed the mode Lattice inferred from the body. A written receiver is a pin, and the pin is now what is printed: `it unique` for `&mut Self`, `it owned` for `Self`. The JSON form and the editor's hover say the same. A committed `.vlt.sig` with such a member changes its `@` column once; `voltaic sig --emit` rewrites it.

- **`voltaic sig --import`: a trait's provided methods are imported for each implementor** (#623). A method with a body in the trait had no row, since no impl declares it. It is now a row of every type that implements the trait and does not override it, with `Self` and the impl's associated types substituted: `s.chars ().count ()` is `usize`, `.last ()` is `Option<char>`, `file.read_to_string buf` is `std::io::Result<usize>`. A provided method whose result names a variable of its own (`.map`, `.filter`, `.collect`) still has no row. An existing cache is read as it is; run `voltaic sig --import` (and `--std`) again to get the new rows. The `std` import stays opt-in.

- **Effect holes: a requirement conflict between two types of another file fills the holes** (#624). `mixed : u32 -> Eff u32 _ _` over `and_then (load n) tick`, with `Db` and `Clock` imported from a sibling file or from another Voltaic crate of the workspace, was `VLT0168`; it now builds to `Eff<u32, String, Db>` and rustc reports the mismatch (`E0271`), as it already did when both types were declared in the file. Lattice carries on only where the other file declares both names with `data`: a name it declares with `type` may be the same type under two names, and stays `VLT0168`. The union of `R` still waits on id_effect#216.

- `voltaic migrate`: a non-strict gate refusal now names the first difference that survives normalisation, not a forgiven blank-line difference (#655).

- `voltaic migrate`: retired spellings inside `{…}` holes of triple-quoted strings are respelled, and the sidecar `review:` note no longer fires on a pure `self` to `it` rename; its messages name 0.x as well as 2.0.0 for `--original` (#656, #664).

- **`else` evaluates its fallback only when the value is missing** (Industrial/voltaic#670). `found else expensive ()` emitted `found.unwrap_or(expensive())`, which calls `expensive` whether or not `found` holds a value: Lattice chose `unwrap_or` for every fallback whose effect row is empty, and a row says what a fallback does, not what it costs. A fallback that is not a literal, a path or a plain name now lowers to `unwrap_or_else(|| …)` for an `Option` and `unwrap_or_else(|_| …)` for a `Result`, which is what the book and doc 03 §12.1 describe and what 2.0's `??` and `catch` did. `else 0`, `else "anonymous"`, `else SPARE` and `else spare` are still `unwrap_or`; `else e -> …` and a fallback with an effect were already lazy, and one that returns, breaks or continues is still a `match`. **This changes the generated Rust of every `else` whose fallback is a call or another computed expression**, and what such a program does only where the fallback has a cost or a side effect Lattice does not track (a `Cell`, an atomic, a call into Rust). One corpus entry changed, `tests/golden/coalesce.vrs`, and it prints what it printed. `voltaic migrate` is unchanged: a 2.0 `??` or `catch` built a `match`, so the gate still reports the file `manual` (docs/MIGRATION.md §6.7).

- **The `$` fold resolves an imported callee through the module its import names** (#671). With `import crate::wrapped::copied`, two sibling files defining `copied` with different arities no longer cancel each other out or fold with the wrong arity; the crate-wide lookup by name is only the fallback.

- **A ladder, equation-guard or `match` row whose last condition operand is plain may have a bare pattern test for its body** (#675, superseding #672). `| n > 1 = x is P` parses and builds as written. The parser's look-ahead for `is` used to run past the row's `=` into the body, take the condition for a pattern test and refuse the row with `VLT0101`; it now stops at the `=`. `voltaic fmt` therefore no longer needs to keep parentheses around such a body, and drops them in every row.

- **Literate files** (#488, #673, #674):
  - a `.vlt.md` resolves the names it does not import. `resolve_names` lexed the Markdown instead of its translation, so no unimported name was found and `VLT0501` (an ambiguous name) could not be raised in a literate file;
  - a literate file is seen by its siblings and by other crates: its `<file>.vlt.md.sig` sidecar is read by cross-file resolution, template imports, fallibility lookup and the LSP's rename check, and a crate whose root is `lib.vlt.md` or `main.vlt.md` contributes its names;
  - `voltaic sig --require-signatures`, `--deny`, `--why`, `--json` and `--verify`, `voltaic ts`, and the MCP tools `voltaic_build`, `voltaic_check` and `voltaic_source_map` read a `.vlt.md`. `voltaic_build` writes `tour.vrs` for `tour.vlt.md`, where it wrote `tour.vlt.vrs`. `voltaic sig <directory>` gathers `.vlt.md` files;
  - `voltaic dap` treats a breakpoint in a `.vlt.md` file as a Voltaic breakpoint and finds its source map;
  - a project built by `voltaic_driver::compile_dir` may hold a literate source, or a `.vlt` that opens with `-- !`: the module documentation is written as plain comments in the file a build script includes, where `//!` is refused by rustc (E0753);
  - compiler-inferred `use` lines are placed after a page's `//!` module doc and inner attributes, not above them (E0753) (#673);
  - an item that emits no Rust (a pattern synonym, an operator declaration) no longer leaves an extra blank line, prose above a class-member receiver equation is written once, and a bare carriage return in prose no longer reaches a doc comment (#674).

- **`voltaic_driver::compile_included_with`** compiles a directory for `include!` with a cache reporter, as `compile_dir` does without one. `compile_dir_with` compiles each file as a module of its own, so a build script that reported its cache through it and included a literate page got the page's introduction as `//!` and rustc's E0753; `examples/cargo-project/build.rs` now calls the new function (#488).

- **`voltaic new` writes a literate `src/app.vlt.md`**; `voltaic new <dir> --plain` writes `src/app.vlt` (#488).

- The literate translation is `voltaic_lexer::translate`, with `voltaic_driver` forwarding to it, so a test in any crate can read a page. Nine of the compiler's source files near the 1,500-line cap are split in two, and `tools/literate/convert.sh` converts a file (#488).


## [3.0.1] - 2026-12-22

**3.0.0 as it was meant to ship.** The 3.0.0 publish stopped at `voltaic-mcp`:
crates.io rejected its keyword `model-context-protocol` (keywords must be under 20
characters). Twelve crates were already on crates.io at 3.0.0; `voltaic-mcp` and
`voltaic-cli` were not, and there was no GitHub release. Packages carry their commit,
so 3.0.0 could not be completed from a fixed tree with its provenance intact, and
3.0.1 is the whole set again, published and attested together. Install 3.0.1; the
language is the 3.0.0 described below.

- **Fixed:** `voltaic-mcp`'s keywords are ones crates.io accepts.
- **Added:** `scripts/validate-crate-packaging.sh` checks crates.io's keyword rules
  (at most five, each under 20 characters, a letter then letters, digits, `_`, `-`
  or `+`), so the packaging job fails before anything is uploaded.

## [3.0.0] - 2026-12-22

**Voltaic 3.** The surface contracts to the language the 2.0 inference engine made possible, and the beautiful-surface rulings (#321) land: types are written by juxtaposition, strings interpolate, attributes are `@`, `data` is off-side, and the receiver is implicit. Beside the surface, 3.0 adds the tools around it: `voltaic ts`, `voltaic lift`, `voltaic dap`, `voltaic new`, typed holes, resumable `do`, `--json` on every command, and a Lattice that reads dependency signatures from rustdoc JSON.

**Breaking:**

- `|>` and receiver-last `.f x` are gone: `x.f ()`, and a chain continues on the next line with a leading `.name`.
- 38 keywords: `try` and `self` are no longer keywords. `export` is `pub` (#348); `e catch v` and `e ?? v` are `(e else v)`; a `try` body loses its `try`.
- Type arguments are juxtaposed: `Vec i32`, `Result i32 String`, `Option (Vec u32)` (#313).
- Interpolation is `"{x}"` and `"{x | .2}"`; a literal brace is `{{` / `}}` (#315). A string literal with a bare `{}` now emits `format!` (#629).
- Attributes are `@derive Debug`, `@doc "x"`, `@!allow x` (#318).
- `data` has no braces and `deriving` is gone: one `name type` field per line, `@derive` above (#319).
- `self` is gone: `&Self` in a signature, `it` in a body, members read fields by name (#320).
- `.sdx` files are no longer read; `voltaic migrate` still reads them (#35).
- `voltaic lean` and the `voltaic-lean` crate are removed (#500).
- Refinements are **experimental** in 3.0.0 (#500): refined parameters, refined `data`, contracts and ranged integers may change in a minor release.
- `voltaic fmt` refreshes only the sidecars that exist; `--sidecars` writes all (#598).

Run `voltaic migrate` (see `docs/MIGRATION.md`, *Voltaic 2 → 3*): the default pass rewrites most of the above, `--interpolation` the string holes, and the guide names each transform or says why a change is manual.

The detailed entries follow.

**Rename refusals carry codes (#41 Q4).** The language server answers a refused rename with `error[VLT0713]` (not a name, or a keyword), `VLT0714` (a generated `__vlt_` name, or a specialised template whose copies' names would collide with another template's, doc 103 §3.3), `VLT0715` (already in scope) or `VLT0716` (a use it cannot reach: a verbatim macro body, a `rust` block, or a name published in the file's `.vlt.sig` that another `.vlt` imports). The cases are `crates/voltaic-lsp/tests/rename/vlt/`, which `code_coverage.rs` reads as a corpus. The book gains *The language server* (`www/src/reference/language-server.md`); doc 35 §6 is corrected in place; the VS Code and Zed descriptions and `editors/README.md` list completion, references and rename, which need no client setting.

**Source-level debugging** (#43, doc 127 / row 129). `voltaic dap` is a Debug Adapter Protocol proxy in front of `lldb-dap` (or any adapter, with `--adapter` or `VOLTAIC_DAP_ADAPTER`): breakpoints set on `.vlt` lines go to the generated Rust and come back on their `.vlt` line, a line with no code moves to the next one that has some, stack frames show `.vlt` lines, step-over and step-in repeat the debugger's step until the `.vlt` line changes, and the compiler's `__vlt_` locals are hidden unless the launch sets `showGenerated`. New crate `voltaic-dap`, written in Voltaic and published as a dependency of `voltaic-cli`. New codes VLT0191 (no source map), VLT0192 (no code at or after the line) and VLT0193 (the adapter cannot start). The VS Code extension contributes a `voltaic` debug type; the book gains a Debugging page. `devenv.nix` and CI install `lldb`, and a scripted session through `lldb-dap` runs on Linux.

**The standard library's signatures, a first cut (#45, 45f).** `voltaic sig --import --std` reads `core`, `alloc` and `std` from the pinned nightly's `rust-docs-json` component (now in `devenv.nix`) into one `target/voltaic/sigs/std-<version>-61.vlt.sig`, so `String::new`, `std::fs::read_to_string` and the non-generic methods of `String`, `str`, `Vec` and the standard types outside the prelude are typed. Opt-in for now; the compiler's resolved calls in `voltaic explain` go from 19% to 64%. A `Vec` method applied with `$` is now emitted as one call (doc 112 §9).

**`gen` writes the program skeleton, and the MCP server serves it (#50).** `voltaic gen` now writes `<rel>.skel.json` beside each `.rs`, kept in its compile cache and swept with the `.rs`. `voltaic-mcp` gains `voltaic_skeleton {path, name?}`, which returns `voltaic explain --json`'s document, and the book gains *The program skeleton* with the schema (doc 120 §5, §5.1).

**Typed holes: `?name`, filled by the language server** (#53, doc 126 / row 128). A `?` glued to a name where an expression starts (`fee + ?amount`, `label ?value`) is a hole; postfix `?` is unchanged. `voltaic build` refuses it with `VLT0726`, naming the type Lattice solved for it. The language server's code action on a hole offers up to five fills, searched at depth 1 within a 50 ms budget and ranked: locals of exactly the type, then parameters, then this file's functions returning the type, inserted with a `?` hole per argument. Measured at 81 ms end to end on the workspace's largest `.vlt`. Dependency items, depth 2 and polymorphic candidates are not offered yet.

**Resumable `do`: `@voltaic::lowering resumable derives = "…"`** (#54, doc 125 / row 127). The `do` that is the whole body of the one function returning a resumable instance's type `C a` becomes `pub enum C` — one `__vlt_at<N>` variant per bind holding the values live there, plus `Done(a)` — with `step(self) -> Self`, the derives the attribute lists (copied as text, no dependency) and `const __VLT_SHAPE: u64` from the function's normalised definition hash (#55). A running block is data: it can be stored, moved and resumed, each state at most once. Binds may sit in the block, an `if` branch, or a cursor loop over a named `Vec` or array, whose index the state holds. `VLT0186` (a bind nested in an expression, a second function for one constructor, a `do` that is not a function's whole body), `VLT0187` (a bind inside a bare `loop`), `VLT0188` (a live value whose type Lattice did not solve); `VLT0134` now also refuses a written or solved borrow live across a bind. `DECLINED.md` notes why this is not a resumable effect handler.

**`voltaic ts`: TypeScript types and guards from the same `.vlt` (#56, milestone 1).** A new backend, `crates/voltaic-ts`, written in Voltaic, prints a TypeScript type and an `isT` guard for each `data`, `type` and `const`, in serde's default externally tagged JSON encoding. A ranged `data` prints as `number` plus a guard that checks the range. Integer guards accept only safe integers, so a value above 2^53 is rejected rather than rounded. Everything else (functions, instances, generic or refined types, `@serde` attributes, `Option<Option<T>>`) is listed and skipped with a reason, as `voltaic lean` does. A type that names a skipped one is skipped with it. `moon run :ts-check` runs `tsc --strict` over the goldens and node over the decode checks. It is in the push gate and in a new CI `ts` job. `docs/TYPESCRIPT.md` is the charter note. The Rust-and-serde half of the round-trip test is still open.

**`voltaic lift` turns Rust into Voltaic (#57, milestone 1).** This is the nineteenth command (doc 86 §8.13) and it uses a new crate, `voltaic-lift`, written in `.vlt`, which parses Rust with `syn` 3. `voltaic-driver` and the seed do not link a Rust parser. The lift is literal and writes the 3.0 surface. It covers functions, `data` from derived structs and enums, members from inherent impls (`self` becomes `it`), `import`, `const`, `type`, `let`, assignment, ladders from `if` and `match`, loops, calls, closures, records and macro calls. Anything else is kept verbatim in a `rust` block, either the whole item or one statement, and is reported with its line and column as `VLT0197`. The lifted file is built in process and compared with the input item by item as `syn` tokens, which is #329's comparison. A piece that differs goes back into a `rust` block until the round trip holds, and the result is then formatted with `voltaic fmt`. `VLT0198` reports a round trip that does not hold, and `--check` makes it an error. `--unverified` skips the check. `VLT0199` is input that is not Rust. All 90 goldens round-trip. `crates/voltaic-cli/tests/line_cap.rs` lifts, builds and passes its own test. Doc 129–131 has the fragment, the census (trait impls are 59% of what is kept) and what remains.

**`voltaic build --kani` exports refinements as Kani contracts** (#58, doc 123). Every top-level `pub` function with a refined parameter or a `where result` gains `#[cfg_attr(kani, kani::requires(..))]` / `#[cfg_attr(kani, kani::ensures(..))]` and a `#[kani::proof_for_contract]` harness in a `#[cfg(kani)] mod __vlt_kani`, so an ordinary build names nothing outside `core`/`alloc`/`std`, and a program with nothing to export is byte-identical with and without the flag. The predicate is printed by the same `assertion::runtime` that `@checked` uses. A parameter with no `kani::any()` value (anything but an integer, `bool` or `char`), or a generic function, is `VLT0811`; a method, a multi-clause function or a pattern parameter is `VLT0812`. `.github/workflows/kani-nightly.yml` runs `cargo kani -Z function-contracts` over `tests/refine/` nightly and gates nothing.

**Type providers: `@voltaic::provide "app.sql"` above `module db`** (#149, doc 124). A built-in provider with a closed table of formats (one row, `.sql`) fills the module with a `pub data` per `CREATE TABLE` and `CREATE TYPE … AS ENUM` of a PostgreSQL DDL subset, read by a hand-written parser in `.vlt`, before Lattice runs. Names become PascalCase with no singularising, columns keep their names, a nullable column is `Option`, the module's `@derive` applies to every generated type, and `smallint`…`bytea` map to `std` types; any other SQL type is mapped on the attribute (`uuid = uuid::Uuid`) or refused. The path is relative to the `.vlt` and may not leave the repository; the schema joins `compile_dir`'s cache key and rerun inputs, and `watch` rebuilds on it. `VLT0180` (attribute shape or placement, unknown format), `VLT0181` (path), `VLT0182` (outside the DDL subset, naming the line), `VLT0183` (unmapped type), `VLT0184` (name clash). JSON Schema is a later wave.

**Inline evaluation reaches nested, multi-line and tail expressions (#157).** The **Evaluate** lens now also appears on a closed binding inside a nested block (a guard's arm, an `if` / `for` / `loop` body, a ladder row), on one whose right-hand side spans several lines, and on the closed last expression of a function body, typed by the function's return type (doc 113 §7). A closed argument or branch still gets none: Lattice records no type for an arbitrary sub-expression.

`voltaic fmt` no longer turns `data One a = One a` into `data One a a`; and `data T a e r = T a e r` no longer emits a duplicate variant, unbounded header parameters being parameters (#557).

`f a $ b` on a module- or crate-qualified callee is one call `f(a, b)`, not `f(a)(b)` (#558).
`f a $ b` on an imported, unqualified callee is one call too: the driver reads the callee's arity from the upstream `.vlt.sig` (a sibling module's or a workspace crate's), or from a dependency's signatures (#45), and folds the final `$` argument into the call (#558). A name whose sidecars disagree on its arity, or that no sidecar publishes, still curries.

A fallible call whose value is consumed, as a method's receiver or as a call or macro argument, no longer adds `fail` or `none` to the caller's row, so a sidecar stops publishing `! none` for a function that returns `usize` or `Vec` and other crates stop writing `?` after it (#559). 41 committed sidecars lose a spurious `none` or `fail`.

VLT1004 on an arithmetic conflict names the two types that disagree, not the operand type twice (#560).

The signature the language server offers to write for a generic type uses the Voltaic spelling (`Vec u64`), so it parses (#561).

A binary pattern whose elements exceed rustfmt's 60-character array width is emitted one element per line, so the output is rustfmt-clean (#562).

A data type with `Option<T>` or `Vec<T>` fields gets the derives of `T` (less `Copy` for `Vec`), so specialised `UserOption` and `UserVec` match `UserId` (#563).

tree-sitter parses a refined `data` (`data Port u16 where it.0 >= 1 && …`), and the grammar sweep now covers `tests/refine/` (#564).

**Tree-sitter: a statement opening with a parenthesised application or range parses (#565).** `(f x)`, `(2..n).len ()`, `((2..n)).len ()` and `(1..=n).len ()` at the start of a block statement were read as patterns and became `ERROR` nodes; they are expressions now, and `(lo, hi) = (1, n)` is still a binding. Corpus: `tree-sitter-voltaic/test/corpus/parenthesised_statements.txt`.

`voltaic migrate` labels a refined parameter or refined `data` as "a refinement", not "a `where` group" (#566).

Lattice records a name used inside a string interpolation or a macro argument, so find-references lists it and rename edits it instead of refusing the name (#567). Rename still refuses a name used inside a verbatim macro body (`vec![n, n]`) or a `rust` block, which it previously let through, and it no longer refuses a name that only appears as plain text in a string.

`voltaic fmt --existing-sidecars` refreshes only the sidecars that exist; `vlt-fmt.sh` passes it, so formatting writes no untracked `.vlt.sig` (#568).

Doc 12-07 describes #496's token-level caret and calls whole-statement underlining the fallback (#569).

**`gen` goes through the compile cache (#570).** A cache entry now stores the lint warnings beside the Rust and the map, so a hit prints what a miss did, and `gen`'s store lives outside its output: `VOLTAIC_GEN_CACHE`, else `target/voltaic/gen` beside the output's `Cargo.lock`, else `~/.cache/voltaic/gen`. Doc 86 §8.5's bypass is gone (doc 109 §5.3).

**`check --watch` and the language server run `cargo check` for a crate's file (#571).** A `.vlt` that its crate's build script compiles with `voltaic_driver::compile_dir` gets `cargo check --message-format=short` in that crate instead of bare `rustc`, and only the messages that map back to that file are kept. `VOLTAIC_CHECK_CARGO=0` turns it off (doc 109 §5.5).

Python bindings: `@voltaic::export <crate>` on a `pub data` writes `#[pyclass(get_all, set_all)]` and a `#[new]`, and lists the class in the module (`VLT0906`) (#572).

Python bindings: a function may return `Result T E` with a named error type, raised by PyO3 through the author's `From<E> for PyErr`; the compiler names no crate (`VLT0907`) (#573).

Python bindings: exports in a file other than the crate root are carried in its `.vlt.sig` (`@export <crate> <name>`) and gathered by the root module (#574).

Python bindings: an opt-in, non-gating CI smoke job builds and imports a real module under `nix shell nixpkgs#python3 nixpkgs#maturin` (#575).

Laziness: a `@lazy` module-scope binding is now read through its cell from another file. `voltaic sig --emit` writes an `@lazy <name>` line, and an importing file reads it (#576).

Higher-kinded data: a pattern `User { name, .. }` on a data type over a type constructor is respelled as the copy its scrutinee has, instead of reaching rustc as `User` (E0422) (#577).

**Design by contract: postconditions, proved or checked when asked (#155).** A refinement on the result type states what a function promises, naming the result `result`: `withdraw : u64 -> u64 -> u64 where result <= balance`. The solver proves it at every result of the function (each tail, followed through branches, ladder rows and `case` arms, and each `return`) from what is known there, and a proved postcondition is erased like any refinement. It may mention `result` and the function's parameters; there is no `old`, so naming a `&mut` parameter is `VLT0801`. A result it does not hold for is `VLT0803` at that result. A precondition is still a refined parameter, `(i where i < xs.len)`; there is no `requires`. `@checked` above a function turns what the solver cannot prove into a run-time check instead of an error: an `assert!` at entry for a precondition some call does not establish, and one at each exit whose result was not proved, and the function's row gains `panic`. What is proved still emits nothing. `@checked` on a function with no contract is `VLT0804`, and with `--no-refine` a `@checked` function asserts every clause. The sidecar publishes `withdraw requires …` and `withdraw ensures …`, one line per conjunct, and `voltaic sig --semver` calls a stronger precondition or a weaker postcondition breaking, and the opposite changes not. A postcondition is not yet a hypothesis at its callers. Design and limits are `docs/95 - 97 - Refinements.md` §10.14.

**A fused `do`: `@voltaic::lowering statement lift = <path>` (#51).** An instance over a type built from a future can now ask for its `do` to be one `async move` block passed to a function it names, instead of a chain of closures. With `bind m f = f m.await` and `lift = Task::from_future`, a `do` of two binds and a `pure` becomes `Task::from_future(async move { let a = x.await; let b = y.await; (a, b) })`: one state machine, with `let p = e.await;` rows as `Future`'s instance already writes them. A final `pure x` row is the block's value `x`, any other final row is awaited, and a `do` that is a function's body is lifted the same way rather than making the function `async`. The path is the author's text, so the compiler names no library. Measured first, as the owner ruled: on a boxed-future stand-in, the `closure` form of the same `do` costs 13 functions and 8 allocator call sites in the optimised module against 10 and 6, 6 heap allocations per evaluation against 4, and about 44 ns against 25. The `lift` form compiles to the same optimised IR as the hand-written block over the whole module, which `voltaic-bench` now asserts (`voltaic_bench::module_ir`, because the cost of a closure chain sits in `poll` functions the compared function never inlines). `lift` with a `bind` other than `f m.await`, with no path, or on a trait instance such as `Future` is `VLT0131`, and so is a template call at a `lift` instance, for the same reason as at a `static` one: nothing writes the bounds the lift function needs on the copy's generics. `do .method` and the `statement`, `closure` and `parameter` forms emit what they did before. Whether awaiting an effect inside the block keeps its typed error, interruption points and environment is recorded as a question about the effect library's contract for building an effect from a future. Design and numbers are `docs/103 - 105 - Specialised Classes.md` §6.8.

**Bit-vectors: a refinement with a bit operation is exact at its width (#134).** A predicate that uses `&`, `|`, `^`, `<<`, `>>` or `wrapping_add`, `wrapping_sub` or `wrapping_mul` is solved over bit-vectors in `QF_BV`, at the width and signedness of its parameters' one integer type. `pack (high where (high & 0xF0) == 0) …` is proved under the guard `| (high & 0xF0) == 0 && … =`. `bump (x where x.wrapping_add 1 > x)` is proved under `| x < 255 =` and refuted for `bump 255`, because over eight bits `255.wrapping_add 1` is 0. Every comparison of such a predicate is read over bit-vectors. One that also uses integer arithmetic, `.len` or a function is `VLT0801`, and so is one over parameters of different widths or with a literal that does not fit. A bit-vector query is sent to its own Z3 process, so neither logic sees the other's facts. The exception is a plain integer comparison of the query's own names, such as `x < 255`, which is carried over. A refined `data`'s own predicate may not use a bit operation yet. `docs/DECLINED.md` records the admission; doc 95 §10.17 is the account.

**Measures: a structurally recursive function a refinement can name (#134).** `@voltaic::measure` above `depth : &Stack -> i64`, with `depth Empty = 0` and `depth (Push _ rest) = 1 + depth rest`, lets `below (s where depth s > 1)` call `top rest` on its `Push _ rest` branch where `top` needs `depth s > 0`, and lets `main` call both on `Push 1 (Box::new (Push 2 (Box::new Empty)))`. The check is syntactic and is `VLT0801` when it fails. It requires one equation per constructor of a `data` in the same file, recursion only on a field the equation binds, an empty effect row, and an integer or `bool` result. The solver sees the measure as an uninterpreted function plus its equation at each constructor term of the query, Liquid Haskell's encoding, so no quantifier is ever sent. A binding to a constructor, a constructor pattern in a ladder row, `case` arm or refutable binding, and a skipped nullary arm are now hypotheses, and `Box::new e` is read as `e`. The attribute emits `#[allow(dead_code)]`, because a measure is often named only in erased predicates. `docs/DECLINED.md` amends the function-call row a second time; doc 95 §10.16 and a `docs/GRAMMAR.md` row are the account.

**User-declared effects with tail-resumptive handlers (#135).** An effect is a `class` with no parameters whose `&Self` and `&mut Self` members are its operations, called by their bare names: `log message`. A handler is any value of a type with an instance of the class, and `with h`, then the code indented below it, runs that code under the handler; the innermost handler wins. No keyword is added, and `with v = e` is still the callback bind. Lattice infers the effects each top-level function needs, a capability set kept out of the effect row, whose alphabet stays closed at seven: `voltaic sig` prints `greet : String -> () ! io needs Log`, the sidecar reads it back, and a gained need is a narrowing. The driver threads each capability as a generic parameter, `&impl Log`, or `&mut impl Tally` when an operation takes `&mut Self`, never `&dyn`; a constructor or record handler is bound once and a local is lent in place, so it is still the caller's afterwards. `benchmarks/pairs/effect_handler` and `effect_state` compile to the same optimised IR as the capability passed by hand. A call that nothing handles where no capability can be passed (`main`, a member, a test, a constant), or a needing function used as a value, is `VLT0709`; a handler whose type has no effect instance is `VLT0710`. `docs/DECLINED.md`'s *Effect handlers (resumable)* row is partly lifted by the owner's ruling of 2026-12-12: tail-resumptive now, one-shot after #54 (#549), multi-shot still declined because resuming twice copies the frame. `examples/effects.vlt` is the example; the design is `docs/114 - 116 - User-Declared Effects.md`.

**Classes over two-argument constructors, such as `Bifunctor` (#136, slice 1).** `class Bifunctor p` with `bimap : (a -> b) -> (c -> d) -> p a c -> p b d` is now accepted: a class parameter whose members apply it to two arguments has kind `* -> * -> *`, read from those uses with no annotation. Such a class is not a lowering like `Monad m`. Each member of each instance, such as `instance Bifunctor Result` or `instance Bifunctor (Tagged t)`, is copied once per constructor it is called at, as a private function `__vlt_bimap_result`, and a function bounded by the class is copied per constructor as templates already were. The instance needs no `voltaic::lowering` attribute, and a member it defines that the class does not declare is `VLT0131`. The class, its instances and its templates are erased, so rustc sees only monomorphic functions. A bench pair shows `bimap` over `Result` compiles to the same optimised IR as the hand-written helper and to the same machine code as `r.map(f).map_err(g)`. A class whose members apply its parameter to one argument in one place and two in another, a parameter applied to three or more, and a template variable bounded by classes of both kinds are `VLT0129` with new messages; the help text of every `VLT0129` now names both admitted arities. Polymorphic recursion over a two-argument constructor is `VLT0132`, as over a one-argument one. `docs/DECLINED.md`'s kinds row is amended on the owner's ruling to admit `* -> * -> *` and, in slice 2, higher-kinded data. No existing program changes: a class that applied its parameter to two arguments was refused before.

**A refinement may name a pure function, which the solver never unfolds (#134).** `fill xs (n where n <= capacity xs) = capacity xs - n` is proved at a call guarded by `| n <= capacity xs =`: the solver sees `capacity` as an uninterpreted symbol, so it knows that the same function of equal arguments is equal and nothing about the body. The function must be a top-level function of the same file whose effect row is empty, applied to all its arguments, or the predicate is `VLT0801`; a branch condition naming any other function is not assumed. A call standing alone in a predicate (`sorted xs`) is that call compared with true, and `!` negates. The solver logic is now `QF_UFLIA`, which is still decidable and quantifier-free, so every verdict cached before is asked once more. A refined `data`'s own predicate may not name a function yet. `docs/DECLINED.md` amends its *User function calls in a predicate* row and adds a nonlinear-arithmetic row whose venue is a measured decidable sub-case; measures and bit-vectors are #134's next two slices. Doc 95 §10.15 is the account.

**Inline evaluation in the editor: a pure binding's value at the end of its line (#157, slice 1).** After a save, `voltaic-lsp` shows each parameterless top-level binding's value as an inlay hint at the end of its equation line, `⇒ 55`, cut to 80 characters, with the whole value in hover and in the hint's tooltip; a type with no `Debug` shows `⇒ : <type>`. The value comes from `voltaic eval`, run as a child process in the document's directory with one session kept for the server's lifetime, so the server evaluates nothing itself and every value is compiled by rustc. Only a binding whose solved row is a subset of `{fail, none}` runs on save: one with `io`, `async`, `mut`, `panic` or `diverge`, a `rust` or `unsafe` block anywhere it reaches, or a call the file cannot see into (a name imported from a dependency, `crate::`, a `foo::bar` path) gets an *Evaluate* code lens instead and runs only when clicked. A batch has two seconds of wall clock, after which the child is killed and the hint reads `⇒ timed out`; one batch runs at a time and a new save cancels it, so the server is never blocked. Outcomes are cached in memory under the binding's #55 definition hash, which covers the definitions it reaches, and `Cargo.lock`, so a save reruns only what changed and a comment-only edit reruns nothing. `initializationOptions.inlineEvaluation` carries `enabled`, `trusted`, `timeoutMs` and `command`; `trusted: false` turns it all off, and the VS Code extension passes the workspace's trust and restarts the server when trust is granted. The server now also advertises `codeLens` and `executeCommand` (`voltaic.evaluate`) and asks for `didSave`. A lens on a closed expression inside a function body is not in this slice. Design and limits are `docs/113 - 115 - Inline Evaluation.md`.

**Compile-time evaluation through rustc's const evaluator (#150).** A comprehension or a fold in a `const`'s value is written as index loops in a block, so rustc computes it while it compiles and no build script or hand-written `while` loop is needed: `const CRC_TABLE : [u32; 256] = [(0..8).fold (i as u32) (\c _ -> step c) | i in 0..256]` is the CRC-32 table, built by rustc (`examples/const_eval.vlt`). There is no `comptime` word, and Voltaic evaluates nothing itself; `docs/DECLINED.md` keeps its `comptime` row and records why this falls outside it. A comprehension fills an array `[T; N]` of a primitive `T` from integer ranges and arrays, one or more generators and no guard; a fold's step is a lambda written in place. What a `const fn` cannot run is the new `VLT0145` before rustc starts, not a const-eval error from rustc: `io`, `async` or `fail` in a callee's row, `?`, `mut` on anything but the const's own locals, a heap type in the value, a trait method, a closure, a call to a function not marked `const`, a guard, and a comprehension whose length Voltaic can count and that does not match its array.

**`voltaic eval`: an expression's value, from compiled code (#40).** `voltaic eval "double 21" --load defs.vlt` prints the expression's judgement in `sig`'s form, `- : i32`, then its value with `{:?}` when the type implements `Debug`, and the judgement alone when it does not. It interprets nothing: a session is one `.vlt` file, the `--load`ed definitions and then a `main` that binds the expression, compiled by the normal pipeline and then by stable rustc at `-C opt-level=0` with incremental on, and its binary reports the value. The type in the judgement is rustc's, read with `std::any::type_name`, because Lattice leaves most expression types open; the row is Lattice's. `--session <dir>` keeps the session directory, and rustc's incremental cache, between calls, and `-` reads the expression from stdin. A compile error is reported against the session's source and exits non-zero. Nothing new reaches a user's `.vrs`: the scaffold is `crates/voltaic-cli/scaffold/eval.rs` and lives only in the session directory. `docs/DECLINED.md` records that an interpreter is declined, `benchmarks/REPORT.md` has the latency (about 0.55 s per expression), and doc 86 §8.10 is the specification. The interactive `voltaic repl` and the Cargo-project mode follow.
**`voltaic eval` and `voltaic repl` inside a Cargo project see the project (#40).** Run inside a Cargo project, the nearest `Cargo.toml` above the working directory or the one `--project` names, the session is a cargo package that depends on the project by path and copies its normal dependencies (with the workspace's `Cargo.lock`), so the prompt can call the project's `pub` items and its dependencies. A private item is not reachable, because the session is a second crate, and neither is anything in a package with no library target, which the session says before it starts; a virtual workspace manifest names no package, so the session starts outside it and says so. `--no-project` opts out. An input costs about 0.75 s there, against 0.55 s outside a project (`benchmarks/REPORT.md`).

**`voltaic repl`: an interactive session, with earlier definitions in scope (#40).** `voltaic repl` reads inputs from stdin into the same one-file session `voltaic eval` compiles. A definition (an equation, a signature with its equations, `data`, `class`, `import`) is kept and printed as `voltaic sig` prints it; one that does not compile is reported and dropped, so the session always builds. `x = …` binds a prompt value and prints it under its own name; it is a local of the session's `main`, so it is recomputed on every later input rather than kept, and an effect in it happens again. Anything else is an expression and prints as `eval` prints it. A line that opens a block (one ending in `=` or `->`, a signature, `data`, `class`, `instance` or an attribute) reads on until a blank line. `:reset` forgets the session, and `:quit` or the end of input leaves; an error never ends it. `--load` and `--session` work as for `eval`, and each input after the first costs what a warm `eval` does.

**`voltaic eval`: an expression's value, from compiled code (#40).** `voltaic eval "double 21" --load defs.vlt` prints the expression's judgement in `sig`'s form, `- : i32`, then its value with `{:?}` when the type implements `Debug`, and the judgement alone when it does not. It interprets nothing: a session is one `.vlt` file, the `--load`ed definitions and then a `main` that binds the expression, compiled by the normal pipeline and then by stable rustc at `-C opt-level=0` with incremental on, and its binary reports the value. The type in the judgement is rustc's, read with `std::any::type_name`, because Lattice leaves most expression types open; the row is Lattice's. `--session <dir>` keeps the session directory, and rustc's incremental cache, between calls, and `-` reads the expression from stdin. A compile error is reported against the session's source and exits non-zero. Nothing new reaches a user's `.vrs`: the scaffold is `crates/voltaic-cli/scaffold/eval.rs` and lives only in the session directory. `docs/DECLINED.md` records that an interpreter is declined, `benchmarks/REPORT.md` has the latency (about 0.55 s per expression), and doc 86 §8.10 is the specification.

**A query layer over Lattice's solved judgements (#39, slice 1).** `voltaic_lattice::Query::of program` walks and solves a program once, then answers three questions about it: `type_at offset` gives the name under the offset with its solved type, its effect row if it names a definition, and its mode if it names a parameter; `scope_at offset` gives every name visible there with its scheme; `definition_of name` gives the span of a top-level definition's name. It has no language-server types, and completion (#41), hole filling (#53) and inline evaluation (#157) are to be built on it. `Store::locals ()` used to hold only unascribed bindings; it now records every name the walk binds or reads, each with where it is visible, and `type_at` reads that one table rather than a second. The language server's inlay hints and *write the inferred signature* action now read the query instead of walking and solving on their own, and show what they showed before. `Scope`, `bind_pattern` and `lookup` moved from `generate.vlt` to a new `scope.vlt`, whose generated Rust had reached 1,484 of its 1,500 lines. Slices 2 and 3, the check loop and the language server publishing both passes, are still open. Design and limits are `docs/109 - 111 - The Query Layer.md`.

**Lattice knows the types of a dependency's functions and fields, read from its rustdoc JSON (#45, first slice).** `voltaic sig --import` takes the project's direct dependencies from `Cargo.lock`. It documents each one with the nightly `devenv.nix` now pins (`VOLTAIC_RUSTDOC_TOOLCHAIN`, `nightly-2026-08-08`, rustdoc JSON format 61) and writes its public signatures to `target/voltaic/sigs/<crate>-<version>-61.vlt.sig`, in the sidecar shape. A dependency whose file already exists is not documented again. `voltaic sig --import <file.json>…` converts JSON that already exists. The import covers free functions, associated functions (`Point::new`) and the fields of non-generic structs. Generic parameters become type variables, references and tuples keep their shape, the crate's own types are written with its name, and the prelude's `Option`, `Result`, `String`, `Vec` and `Box` are written bare. An item with any position that has no exact image is left out rather than guessed: `impl Trait`, `dyn Trait`, an associated-type projection, `!`, a const generic, an `async fn`, a standard type outside the prelude, or a third crate's type. `voltaic build`, `gen`, `check`, `watch` and `sig` then read the files for the crates a `.vlt` imports. An unsigned `read s = probe::parse s` becomes `fn read(s: &str) -> Option<u64>`, and a type the file imported is written under its imported name. JSON of any other format is the new `VLT0902`. The import is optional. Without the nightly or the files, nothing changes, and a call into a dependency stays unresolved as before. `rustdoc-types` is a dependency of `voltaic-cli` only, so the seed gains nothing. Methods on dependency types, wiring into `sig --emit/--verify/--deny`, `fmt --check` and the LSP, the `From` diagnostic for a written error type, and `std` itself are the ticket's later slices. Design and limits are `docs/112 - 114 - Dependency Signatures.md`.

**Content hashes for definitions: `voltaic hash` (#55).** `voltaic hash app.vlt` prints one line per top-level definition, its name, a tab and `vh1:` with 64 hexadecimal characters of BLAKE3. The hash is taken over the normalised `.vlt` tree: comments are deleted, layout is whatever `voltaic fmt` prints, spans are dropped, every local binder (the implicit `it` included) becomes its position, `f $ g x` is `f (g x)`, and an imported name is the path it names, so a bare `HashMap` that the name resolver finds hashes like `import std::collections::HashMap`. Renaming a local, a `voltaic fmt` run, `voltaic migrate --imports` and editing the prose of a `.vlt.md` therefore leave a hash alone. It also covers, Merkle-style, the hashes of the definitions it names in the same crate (a file in a `vlt/` directory is hashed with its siblings), so changing a literal moves that definition and every definition that reaches it, and nothing else; a mutually recursive group is hashed as one. A name from outside the crate enters by its path text, and nothing about the compiler enters at all, so the hash is the same on two machines and across releases for as long as the `vh1` tag holds. `--emit` writes a `<file>.vlt.hash` sidecar, `--check` fails naming each stale or missing one, `--json` prints `[{"file", "name", "hash"}]`, and `--normalised` prints the tree that is hashed. The rules and their fixture pairs are `docs/112 - 114 - Content Hashes.md` and `crates/voltaic-cli/tests/hash/`. Resumable `do` (#54) will use the hash as its build identity.

**Safe data parallelism: `par` before a list comprehension (#154).** `par [square n | n in xs]` runs the body on several threads and returns the same list, in the same order, as `[square n | n in xs]`. It lowers to `std::thread::scope`: the first generator's source is collected on the calling thread and cut into one chunk per `std::thread::available_parallelism ()` (1 if that is unknown), each chunk runs the sequential comprehension on its own thread, guards and later generators included, and the results are joined in order. The generated Rust names nothing outside `std` and needs no runtime; `docs/DECLINED.md` records that this is not an executor (OS threads only, no `async` in the body). A body is admitted only when its effect row holds nothing but `panic`: one that performs io, writes through `mut`, suspends, fails or may diverge, or that calls a function parameter, is the new `VLT0154`, which names the effects. A function that assigns to a local of its own counts as `mut`, and since #153 one with a `loop` or numeric recursion counts as `diverge`, so calling either from a `par` body is refused. A worker's panic is re-raised in the caller with its own payload (`std::panic::resume_unwind`), and the expression adds `panic` to the enclosing function's row. `par` is a word only directly before `[`; before a list literal it is `VLT0154`, and a function named `par` is applied to a list with `$`. A nested `par` is allowed and starts more threads than cores. Set and map comprehensions take no `par` yet, and there is no minimum chunk size or override. Design and limits are `docs/108 - 110 - Safe Data Parallelism.md`.

**Literate source files: a `.vlt.md` compiles its `voltaic` blocks and keeps its prose (#158).** `voltaic build tour.vlt.md` reads Markdown, compiles its ```` ```voltaic ```` and ```` ```vlt ```` blocks (```` ~~~ ```` fences too) in order as one module, and writes `tour.vrs` and its `.vrs.map`. The prose stays: before the first block it becomes the module's `//!` documentation, between blocks it becomes the `///` documentation of the next block's first item, and after the last block, or before a block that opens with an `import` or a `test`, it becomes plain `//` comments. A block marked ```` ```voltaic ignore ```` is shown but not compiled, and an unlabelled fence in the prose is written ```` ```text ```` in the comment so rustdoc never runs it as a doctest. The Markdown is translated line for line, so every diagnostic, Voltaic's or rustc's through `voltaic check`, names `tour.vlt.md` at the Markdown line and column. `build`, `check`, `watch`, `voltaic gen` and the directory walk accept the suffix; a `tour.vlt` beside `tour.vlt.md` would write the same output and is refused. `voltaic fmt tour.vlt.md` formats the code in each block in place and leaves every other line, prose and fences included, byte for byte as it was. No syntax is added. `examples/literate.vlt.md` is the example. Design and limits are `docs/110 - 112 - Literate Source Files.md`.

**Ranged integers: `data Percent = 0..=100` (#156).** A range after `data` declares a `#[repr(transparent)]` newtype over the smallest integer that holds it, unsigned when the lower bound is at least 0, so `0..=100` is a `u8` and `-1..=1` an `i8`; a type after the range picks the representation instead, as in `data Port = 1..=65535 u16`. The field is private. The type gets `new`, a `const fn` returning `None` for a value outside the range, `get`, which reads the value back, and `From<Percent> for u8`, and nothing else: there are no operators, so arithmetic happens on `get` and the result comes back through `new`. A literal that Lattice infers to be a `Percent`, as in `p : Percent = 50` or `show 50`, is compared with the bounds where it is written, with no solver involved, and lowers to `const { Percent::new(50).unwrap() }`, which rustc evaluates again at compile time; a literal outside the range is VLT0805. An empty range, a bound that is not a decimal integer, and a written type that is not an integer type or is too narrow for the range are VLT0156. For the refinement stage, a `Percent` parameter `p` is known to be within its bounds, read as `p.get ()` or `p.0`, and so is the binder on the `Some` branch of `Percent::new`, so a refined callee can be proved without a second check; a construction `Percent e` inside the declaring file is proved like any other refined call. The sidecar publishes the bounds as `Percent refines it.0 >= 0 and it.0 <= 100 by Percent::new`. Literals are checked only for a ranged type declared in the same file and only where Lattice reaches them (not inside a macro's arguments); anywhere else the literal stays a plain integer and rustc reports `E0308`. A bench pair shows a `Percent` compiles to the same IR as a `u8`. Design and limits are in `docs/111 - 113 - Ranged Integers.md`.

**Total functions: `voltaic sig --deny diverge` certifies that nothing diverges (#153).** The `diverge` effect used to come only from `break` and `continue`, and every loop removed it again, so no row held it and the bound certified nothing. A function's row now holds `diverge` when it calls itself other than structurally on one argument, calls itself through another function, runs a `loop`, or walks a cursor over a source that never ends (`cycle`, `repeat`, `repeat_with`, `from_fn`, `successors`); its callers get `diverge` through its row, like any other effect. Structural means one parameter position receives, in every recursive call, a part of that parameter: a name bound inside a pattern on it (`| tree is Node left _ right = total left + total right`), a field of it, or the element of a `for` over it. `countdown (n - 1)` is not structural, because `n - 1` is not a part of `n`. A cursor over a collection (`mut it = xs.iter ()` then a `loop` that starts `Some x = it.next () else break`) does not diverge. Under `--deny diverge` each refused definition is followed by the reason, with its line and column: the recursive call that is not structural, the call into the other function of a recursion, or the `loop`. **Existing rows change:** a definition with a `loop` or non-structural recursion, and every definition that calls one, now prints `diverge` in `voltaic sig` and in its `.vlt.sig`; the sidecars gain it on 857 lines, and the only effect lost is the `diverge` that `docs/canonical/canonical.vlt`'s `blocks` had from a `break 'outer` out of a labelled block, which never diverged. `break` and `continue` no longer put `diverge` in a row, and the `else` lowering that needs to know whether a fallback escapes still asks exactly as before, so the generated Rust is unchanged. Lexicographic and size-change orders, structure across mutual recursion, and a `loop` with a measure proved by #30 are left for later. Design and limits are `docs/106 - 108 - Total Functions.md`.

**Colourless async: one function, a sync copy and an async copy (#152).** A function whose only `async` comes from its callback is written once. `retry : u32 -> (u32 -> Result u64 String) -> Result u64 String` whose body awaits its callback with `got <- op tried` is now `! e` rather than `! async`: Lattice no longer adds `async` for an await whose operand's row holds an effect variable, and a definition's first row already knows its written arrow parameters. The driver then writes two copies. `fn retry` takes `impl Fn(u32) -> …` and drops the `<-` mark; `async fn retry_async` takes `impl AsyncFn(u32) -> …` and keeps it as `.await`. Each call site gets the copy its instantiated row asks for: `retry 3 flaky` calls `retry`, and `got <- retry 3 fetch`, with `fetch` an `async` function, calls `retry_async(3, fetch).await`. A colourless function that passes its callback to another reaches the matching copy of it. A `pub` function gets both copies; a private one gets the copies something calls. Three new diagnostics implement the owner's rulings of 2026-12-12: `VLT0706` refuses a function that reaches itself with its own callback, because the async copy would be a recursive `async fn` that Rust sizes only behind `Box::pin`, and Voltaic inserts no allocation; `VLT0707` refuses a call that reaches the async copy, or a callback call inside a colourless function, without the `<-` mark, because Voltaic inserts no await; `VLT0708` refuses a function whose `_async` name the file already declares. No executor and no crate is named, and two bench pairs show each copy compiles to the same optimised IR as its hand-written twin (the IR probe now compiles with `--edition=2021`, since edition 2015 has no `async fn`). Only top-level functions with a written signature are split. Design and limits are `docs/107 - 109 - Colourless Async.md`.

**The MCP language reference is served in sections (#481).** `voltaic_reference` used to return the whole reference in one answer, capped at 25,000 tokens, and it had reached the cap, so every new `docs/GRAMMAR.md` row had to trim another. Called with no arguments it now returns an index: what Voltaic is, and one line per section naming the constructs it covers. Called with `section`, for example `expressions` or `diagnostic-codes`, it returns that section: its working constructs, the ones a program cannot write, and one example program per construct. There is one section per `### 1.N` heading of `docs/GRAMMAR.md` §1, plus the diagnostic codes, and an unknown name is refused with the list of names. The 25,000-token budget now applies to each section, the largest of which is about 8,000. The sections are generated under `crates/voltaic-mcp/reference/` (`VOLTAIC_UPDATE=1 cargo test -p voltaic-mcp --test reference`), and `docs/GRAMMAR.md` stays their only source. The *Visibility modifiers* row gets back the two sentences #143 dropped to fit.

**Deriving via: borrow an instance through a wrapper type (#151).** `@derive PartialEq Eq PartialOrd Ord via Reverse` above a one-field `data` implements each named class by delegating to the wrapper built around a reference to the field, as in `Reverse(&self.0).cmp(&Reverse(&other.0))`, so an ordering such as "highest first" is written once as a wrapper and reused. `via` is a word only inside `@derive`; no keyword is added. The classes are `PartialEq`, `Eq`, `PartialOrd`, `Ord`, `Hash`, `Debug` and `Display`, whose methods take only `&self` or `&Self` and return no `Self`. The wrapper is `std::cmp::Reverse` or a `data` in the same file whose one field's type is its own type parameter. A `data` with other than one field or with type parameters, a class with a method returning `Self` (`Clone`, `Default`, the arithmetic classes), and a wrapper with no reference form are each the new `VLT0151`, which names the rule broken. A delegated class leaves the derives computed for the type, and delegating any of `PartialEq`, `Eq`, `PartialOrd`, `Ord` and `Hash` takes all five out, so a derived comparison never disagrees with a delegated one. A bench pair shows the delegating impl compiles to the same optimised IR as the reversed comparison written by hand. `docs/DECLINED.md`'s *Deriving templates* row records this as a limited, dated lift; `Fields` and `FieldNames` reflection stay declined.

**A function with no written error type gets an inferred error union (#140).** `load text = …` with no signature, whose body `?`s a `ParseError`, a `RangeError` and a `std::num::ParseIntError` and ends in `Ok $ …`, becomes `fn load(text: &str) -> Result<u16, LoadError>`, and `LoadError` is generated beside it: one variant per member, named after its type less a trailing `Error` (`Parse(ParseError)`, `Range(RangeError)`, `ParseInt(std::num::ParseIntError)`), `#[derive(Debug)]`, a `Display` that writes the member's, `std::error::Error`, and a `From` impl per member so every `?` converts unchanged. Nothing outside `std` is named. A function that fails one way gets that member as its error and no enum. A caller's union holds a callee's union as one variant (`Load(LoadError)`), never its members flattened. No union is made when an error type is written (a declared type missing a `From` stays rustc's error, and #45's), when the row holds an effect variable, when the file already declares the name, or when two members would share a variant name; the signature is then `VLT0128` as before. To make this possible Lattice now types `e?` as `e`'s `Ok` or `Some` payload, knows `Ok` and `Err` outside higher-kinded code (except under implicit propagation), and, in a definition with no written return type, keeps what each `?` raises in its `fail` row; a definition with a written return type has the same row as before. The sidecar shows the union's name in the type and its members in the row, so a new failure source is reported as breaking by `voltaic sig --semver`. Only top-level functions and explicit `?` get one, and not in a file with `@!voltaic::propagate`, where Lattice does not model bare propagation and the signature must still be written. Design and limits are `docs/105 - 107 - Inferred Error Unions.md`.

**Linear types: a value that must be consumed (#144).** `@linear` above a `data` makes every value of the type one that must be consumed on every path — passed by value to a function that takes it, returned, or destructured by a pattern — so a transaction is always committed or rolled back. Rust is affine and lets any value drop, so this is a check rustc cannot make, and Voltaic makes it, by the owner's charter ruling of 2026-12-12 recorded in doc 90–92 §11: *consumed or not*, and no lifetimes, aliasing or borrows. A value still held at the end of its scope, at a `return`, `break`, `continue` or `?`, or kept by one branch while its sibling consumes it, is the new `VLT0602`, which names the exit. Handing a linear value to a generic parameter (`drop` included), a closure or a collection, or storing it in a field of a type that is not linear, is refused in this first version. The generated Rust is the unmarked program's plus `#[must_use]` on the type. An unwinding panic still drops the value; the reference says so and points at `voltaic sig --deny panic`.

**`voltaic check` no longer reports an error one line too high after a comment in a function body (#470).** The emitter attributed each comment it copied into the `.vrs` to the comment's own line and then left that attribution in place, so the statement written after the comment was mapped back to the comment's line, and rustc's error there was reported against the line above the real one. Copying comments now leaves the attribution as it found it. The generated Rust is unchanged; only the `.vrs.map` sidecar differs, on the line after a comment.

**Open records: functions over any record with the named fields (#143).** `greet : &{ name String .. } -> String` takes any record that has a `name` field of type `String`. Each field is written `field Type` as in a brace-free `data`, with a compound type in parentheses, and `..` stands for the fields the function does not read. A borrowed record, or one taken by value whose body only reads its fields, lowers to a generic bounded by a generated field-access trait with one impl per record the file calls it with; a body that moves a field out of a record it owns is copied once per record as `__vlt_<function>_<record>` instead. There is no `dyn` and no lookup at run time, and a bench pair shows the generated code compiles to the same optimised IR as one function written by hand per record. A record that lacks a field, or has it at another type, is `VLT0311`, which names the field and the record rather than leaving rustc to report a generated trait. A record type with no `..`, one that is not a parameter's type, a copied function that is published, and a copied call whose record cannot be told are `VLT0143`. `docs/COPY_SIZE.md` now also reports each open-record function, with the lowering it got. No existing program changes, because `{` did not begin a type before.

**Broadcasting operators `.+ .- .* ./` (#146).** `prices .* quantities` multiplies two slices element by element, and `prices .* 0.5` scales every element. Each operator binds like its plain counterpart. The lowering is chosen from the types Lattice infers for both operands. Two slices or `Vec`s become `a.iter().zip(b.iter()).map(…)`, preceded by one `assert_eq!` on the lengths, because `zip` on its own would silently drop the longer side's tail: a function that holds one gains `panic` in its effect row, which `voltaic sig --deny panic` reports. Two arrays become `std::array::from_fn`, and arrays of different lengths are rustc's mismatched-types error, reported against the `.vlt`. A number on exactly one side maps over the other side. Each operand is evaluated once, and the result of a zip or a map is an iterator that you collect or sum yourself. A broadcast is refused as VLT0139, never guessed, when Lattice cannot tell an operand's type, when an operand is an iterator (its length cannot be checked; write the `zip` yourself), when an operand is itself a broadcast, when both operands are numbers (write `*`), when an operand is any other type, and when it is written as a section such as `(.* 2)`. No existing program changes, because these tokens were already lexed and nothing accepted them. Two new bench pairs show the array and scalar lowerings compile to the same optimised IR as the hand-written Rust. As part of this, `voltaic build` now writes a match arm longer than 100 columns inside braces, and puts a method call on a parenthesised multi-line receiver on its own line, the way rustfmt does.

**Typestate: a type indexed by a declared set of states (#142).** `@states data DoorState = Open | Closed` declares the states, and `data DoorState s => Door s` is a record indexed by them, written `Door Open` and `Door Closed` where it is used. The states become one zero-sized struct each and a sealed trait `DoorState` over them, so no other crate can add a state; `Door` becomes `struct Door<S: DoorState>` with a private `PhantomData<S>` marker that the compiler fills into every `Door { … }` literal and pattern in the file. A member under the type is generic over the state (`impl<S: DoorState> Door<S>`), and a block headed `Door Closed` holds the members of that state alone (`impl Door<Closed>`). Calling a member in the wrong state is rustc's `E0599`, reported against the `.vlt` with help naming the state the member is written under; Voltaic adds no check of its own. A state constructor with fields, a field written under a state block, and a state-indexed type that is not one record are refused as `VLT0142`. A bench pair shows the generated code compiles to the same optimised IR as the same record with no state.
**Units of measure (#141).** `unit m` declares a unit and `unit N = kg·m/s²` derives one from units declared in the same file. A quantity is written the way physics writes it, `9.81 m/s²`, and a type puts the unit after its number type, `f64 m/s`. The ASCII spellings `m/s^2` and `kg*m` mean the same unit and may be mixed with the Unicode ones; `voltaic fmt` keeps whichever was written. A unit is written without spaces, so `x / s` is still division, and everything after a `/` is the denominator. Each dimension lowers to one `#[repr(transparent)] pub struct MPerS2<T>(pub T)`, named from its canonical form (numerator units then denominator units, each in declaration order, with powers combined), so `m/s²` and `m·s⁻²` are the same type, and a derived unit becomes a type alias of its dimension. Each struct gets `+`, `-`, negation, multiplication and division by its number type on the right, the four compound assignments, and division by itself to a plain number; `*` and `/` between two different units are generated only when the result is a dimension the file declares or writes down, so a program gets impls only for the combinations it uses. Mixing units up, as in `speed (9.58 s) (100.0 m)`, is rustc's `E0308` reported against the `.vlt` line, and the generated code is plain `f64` arithmetic after optimisation (`benchmarks/pairs/units.vlt`). `unit` is read by lookahead at the left margin, like `infixl`, so it is not a new keyword and `unit x = pure x` is still a function; after a number type or literal a declared unit wins, and using a unit's name as a type variable in the same signature, declaring a unit twice, or deriving one from an undeclared unit is refused as VLT0141. Units are declared and used per file.

**`voltaic fmt` lays a record pattern in a binding out one field per line (#120).** `Point { x, y } = p` is now printed with `Point {` on the binding's line, each field on its own line with a trailing comma, and `}` back at the binding's depth followed by `= p`, as a record literal already was. The rest marker `..` comes last on its own line and takes no comma, like a literal's `...base`. A pattern with no fields, `P {}` or `P { .. }`, stays on one line, and so does every pattern nested inside the top one. Every other position keeps a record pattern on one line: a pattern row and any other `is` test, a parameter, and a pattern inside another pattern or an `or`. `case` arms became pattern rows when `case` was removed, so their heads are `is` tests and stay on one line too. The parser and the tree-sitter grammar now accept this layout: a binding whose record pattern spans several lines, and a `..` on its own line before `}`, used to be refused as VLT0101, and tree-sitter now accepts a trailing comma after a record pattern's last field. The repository's `.vlt` is reformatted, the compiler regenerates to byte-identical Rust, and the seed is refreshed so a clean clone bootstraps the reformatted tree.

**Binary patterns match bit fields in a byte slice (#145).** `| bytes is <<version:4, ihl:4, _:8, total:16, rest @ ..>> = …` matches a `&[u8]` and binds each field, as Erlang's bit syntax does. It generates a Rust slice pattern with one element per byte, so rows on one slice still become a `match` and rustc still checks that the rows cover every case. Each field becomes a `let` that shifts and masks the bytes it covers. Fields are read in runs whose widths add up to whole bytes, each run big-endian into the smallest unsigned integer that holds it, so a field may cross a byte boundary and the whole IPv4 header fits in one pattern (`examples/binary_pattern.vlt`). A field is 1 to 64 bits and binds the smallest of `u8`, `u16`, `u32` and `u64` that holds it; `rest @ ..` binds the rest of the slice, and with no tail the slice must be exactly as long as the fields. A literal field becomes part of the pattern, never a guard: whole bytes become byte literals and a literal in the high bits of a byte becomes a range, so `4:4` is `0x40..=0x4F`. A binary pattern can be the whole pattern of an `is` test, of a binding with an `else` tail, or of a `pattern` synonym. VLT0138 refuses a run that ends inside a byte, a literal that would need a guard, a field bound twice, a binary pattern nested inside another pattern, and one used as an `or` alternative. Big-endian only. Building a byte vector with `<<…>>` is not part of this. The seed is refreshed so the example transpiles under it. No existing program changes: `<<` and `>>` never began a pattern before.

**Arguments can be labelled with their parameter names (#148).** `transfer from: a to: b amount: 10` calls `transfer from to amount` and generates the plain call `transfer(a, b, 10)`: a label is checked and then erased, so it costs nothing at run time. A label is a name glued to a `:`; the spaced `e : T` is still a type ascription, and inside `{ … }` (map keys, records, string holes) a glued `k:` is never a label. Labels must follow the order the parameters are declared in, so arguments are evaluated in the order you write them, and any of them may be labelled, including in a partial application (`scaled factor: 3`). A position has a name only when every equation of the function binds it with the same plain name. A label that names the wrong parameter, comes out of order, sits on a position with no name, or labels a function Voltaic cannot see (one not defined in the same file, a method, a macro or a path) is refused as VLT0137, naming the parameter it expected. Default arguments stay declined. No existing program changes: no file in the repository wrote a glued `e: T` where an argument can stand.

**`voltaic fmt` spaces type text everywhere, and lays ladders out like guard lists (#119).** Outside a signature, a type is now printed with one space each side of `->` and `=>`, as a signature already was: `type F = fn(u32)->u32` becomes `fn(u32) -> u32`, and the same goes for `const` and binding ascriptions, data fields, associated types, casts and typed parameters. A comma inside any type, signatures included, is printed `, `: `(u32,u32)` becomes `(u32, u32)`. Spelling and case are never changed. A ladder (`x =` followed by `| c = e` rows, or a body that is one) now follows the guard-list rule: a row whose body is one expression has it on the row, and the `=` signs of one ladder line up (`| _     = 2`). A block body, a `do`, `try`, `async` or `unsafe` block, a statement such as `return` or an assignment, and a body with a comment line above it stay indented under the row. So does the body of the last row when it carries a trailing comment, because the parser reads a comment after an inline last row as the comment of the whole statement and the emitter does not print it, so moving the body would lose the comment from the generated Rust. The repository's `.vlt` and `docs/canonical/canonical.vlt` are reformatted, and the compiler regenerates to byte-identical Rust. A type whose spacing the formatter changed is emitted with that spacing, which rustfmt prints the same way.

**A refined type carries the runtime check its author names (#52).** A `data` with one unnamed field may state a predicate about that field, `data Port u16 where it.0 >= 1 && it.0 <= 49151`, and must then name the function that checks a value where it enters the program: `@voltaic::refine check = Port::parse` on the line above. The function must return `Option Port` or `Result Port _` (`VLT0804` otherwise, and for a refined type with no check, a check with no predicate, or a type with more than one field). The predicate is written once and does three jobs: every construction `Port n` is a call the solver must prove, so `Port::parse` is checked against it and `Port 0` elsewhere is `VLT0803`; on the `Some` / `Ok` branch of a call to `Port::parse` (a ladder row `| Port::parse s is Some p =` or `(Some p) = Port::parse s else …`) the predicate holds of `p`, so a refined function such as `listen (port where port.0 >= 1)` is proved without a second check; and the sidecar publishes it as `Port refines it.0 >= 1 and it.0 <= 49151 by Port::parse`, while `voltaic sig --json` adds a `refinements` list carrying the JSON Schema keywords for single-variable bounds (`minimum`, `maximum`, `exclusiveMinimum`, `exclusiveMaximum`, `const`, `minLength`, `maxLength`) and the rest as `unmapped`. The compiler still emits no check of its own: `tests/refine/checked_port.vlt` builds to the same Rust with the type's `where` and attribute removed. This is the one exception to plan 97's erasure rule (doc 95 §10.13, `docs/DECLINED.md`); a program with no such declaration compiles exactly as before. The attribute's `key = path` form is new: `@name key = value` is `#[name(key = value)]` for any path value, as `@name key "text"` already was for a string.

**`cargo run -p voltaic-bench` writes its report again (#455).** It used to panic in the emitter on `examples/specialised.vlt`, because the throughput pass parsed and emitted each file with no analysis in between, so a `do` that the driver's `specialise` pass resolves reached the emitter unresolved. A transpile in the report now parses, analyses (without the refinement stage) and emits, as `voltaic build` does. The analysis runs at `/`, outside any workspace, so the figure does not depend on the directory the bench is run from. `benchmarks/REPORT.md` is regenerated from a real run. Its throughput is now 1.9 MB/s instead of 4.9 MB/s, because analysis is now timed. The Refinements table hand-entered in #247 is replaced with measured numbers: a cold solve is 3× the transpile time, where it was 6× when the transpile left analysis out.

**Comparisons chain (#147).** `0 <= i < n` now means `0 <= i && i < n`, and the generated Rust says exactly that. A chain can be as long as you like but must run one way: `<` and `<=` together, or `>` and `>=` together. A chain that changes direction, such as `a < b > c`, or that goes through `==` or `!=`, is refused as VLT0125, and the help shows the `&&` to write instead. When the middle operand is a name, a path or a literal it is simply written twice. Anything else, such as a call, is evaluated once into a `__vlt_m` reference inside a block, and an operand after a comparison that already failed is not evaluated. `(a < b) < c` still compares a `bool`, as before. Rust rejects every chained comparison, so no program that compiled before changes meaning. `voltaic fmt` prints a chain as written.

**`&mut it.field` keeps the receiver (#454).** In a member, a ladder row or other expression borrowing a field as `&mut it.b` used to read as a binder named `it` (`mut it`), so no `it` in that body became `self` and the generated Rust named an unbound `it`. The `mut` after `&` is now read as part of the borrow. `voltaic fmt` likewise keeps `&mut it.b` as written instead of printing `&mut self.b`.

**A build starts Z3 once (#247).** Refinement checking used to start a Z3 process for every query, and about 10 ms of each one went on startup. Now every query of a build goes to one process, each between `(push)` and `(pop)`. On `tests/refine/` a cold solve takes 8.6 ms instead of 72–91 ms, which is 6× the transpile time, inside doc 88 §4.2's 10× limit. Each query still has its own timeout. A query that times out, or gets anything but `sat` or `unsat` back, is still `VLT0802`; its process is killed and the next query starts a fresh one. The refinement cache keys are unchanged, so verdicts remembered before this release are still used. `voltaic_lattice::Session` is new, and `Solver::ask` is gone: use `Session::ask` with the script from `query`, or `Solver::prove`.

**`voltaic fmt` puts `$` before the last of several arguments (#122).** `add 1 (twice n)` is now printed `add 1 $ twice n`, as the owner's canonical corpus spells it (`dollar = add n $ add n 1`). It happens only where `$` means the same call: the function is declared in the file with at least that many parameters, the way the emitter already decides to write `add 1 $ x` as one Rust call. A call of anything else keeps its parentheses, for example `i32::max n (twice n)`, a call given more arguments than its function declares, an operand such as `1 + add 1 (twice n)`, and every position F5 already skipped. The driver now joins `f a $ x` into one call before Lattice and the other passes read it, so both spellings infer and propagate the same way. Before this, under `@!voltaic::propagate`, `scaled k $ &text` put the `?` on `scaled k` and did not compile. The repository's own `.vlt` is reformatted, the generated Rust is byte-identical, and the seed is refreshed so a clean clone bootstraps the reformatted tree.

**A refinement survives passing a name a call cannot change (#248).** Passing a parameter to a call used to forget everything known about it, so `second (xs where xs.len > 1) = get xs 1 + head xs` was `VLT0803` at `head xs`, and `get xs i` inside a loop over `0..xs.len ()` could not be proved. A parameter whose written type is a shared reference (`&[i64]`) or an integer, `bool` or `char`, and which the function never rebinds, now keeps what is known about it across a call or a method call; so does the binder of a loop over an integer range. A `&mut`, an owned value and an unannotated parameter are still forgotten when passed.

**The language server shows the inferred type of an unascribed binding (#220).** Beside `sum = a + b`, an editor with inlay hints on now shows `: u64` after `sum`, the type Lattice inferred for it. A binding written with its type (`kept : u64 = sum`) gets no hint, and neither does one whose type Lattice could not finish (it still has a `?N` hole) or one that destructures (`(a, b) = pair`). This adds to the judgement hint beside an unsigned definition, which is unchanged.

**`self` is no longer a keyword; run `voltaic migrate` (#320).** The receiver is implicit: a member under its type reads its fields by name, the whole receiver is `it`, a receiver equation names it `it` (`area (it Square) = it.side * it.side`), and a signature writes it as its type, `Self`, `&Self`, `&mut Self` or `mut Self`. `self` is refused as VLT0118 everywhere except an `import` (`import std::fmt::{self, Write}`) and a `self::` path, inside a string hole too. `voltaic migrate` respells it, `Self` in a signature and `it` elsewhere, and gates the rewrite on byte-identical generated Rust (fixture `retired_self`); `--members`, `--receivers` and `--it` still read the old spelling. The lexer has 38 keywords (39 before), and doc 86 §9.1's list is ten. The tree-sitter grammar, the Vim and VS Code highlighters and the Zed query treat `self` as an identifier. The generated Rust of every program that compiled before is unchanged.

**A comprehension's brackets choose its container (#314).** `{c | c in xs}` collects into a `BTreeSet` and `{k: v | k in xs}` into a `BTreeMap`, and a `[n | n in xs]` bound to a name with no ascription now collects into a `Vec` (emitted as `let odd: Vec<_> = …`) instead of leaving rustc to fail with E0282 "type annotations needed". An ascription still overrides the default (`{c | c in xs} : HashSet i32`), and a `[…]` used as an argument or a function's result still takes its container from there. Doc 86 §4.1's required annotations drop from four positions to three. Existing ascriptions are left as written: `voltaic migrate` does not remove them, because `: Vec i32` also fixes the element type.

**A receiver taken by value and rebound is written `mut Self` (#320).** In a signature, `mut Self` in the first position is the receiver `mut self`, as `Self`, `&Self` and `&mut Self` already were, so `bumped : mut Self -> u32 -> Self` emits `fn bumped(mut self, k: u32) -> Self`. `voltaic fmt` now prints a member's `&self.x` and `a..self.x` as `&it.x` and `a..it.x`. The compiler's own sources and `examples/` no longer name `self` in any member (one non-member line in `examples/lexical.vlt` remains); the generated Rust is byte-identical and the seed is refreshed.

**A template crosses crates (#262).** `import other_crate::module::both` now copies the template `both` from `crates/other-crate/vlt/module.vlt.sig`'s published `| ` lines, as `import crate::module::both` already did from a sibling file, and never reads the other crate's `.vlt`. A template that names an unpublished helper beside it is recorded in its sidecar as a `|! both names helper` line when the sidecar is written, and importing it from another crate is refused as VLT0135. Sidecars of files that publish templates gain those lines on the next `voltaic sig --emit` or `voltaic gen`.

**A class block can name a class with parameters (#418).** Under a `data`, a block headed `Scale f64` implements `Scale<f64>` for that type, and a second block `Scale i32` beside it is a second impl. A header must give as many type arguments as the class declares: a bare `Scale` for `class Scale t`, or `Tally f64` for a class with none, is refused as VLT0310. `voltaic fmt` prints the header in Voltaic spelling (`Scale (Vec u8)`, not `Scale<Vec<u8>>`). `voltaic migrate --members` still leaves a receiver equation named after a member of a class with parameters where it is, because the equation does not say which arguments it implements.

**`voltaic lean` models an equation group (#382).** A function written as several clauses, such as `area Dot = 0` and `area (Square side) = side * side`, used to be left out of the Lean model with "a function with several clauses has no model". It is now one `match` over its parameters with a clause per arm. A clause with a `where` block, a refinement or guards is still left out, and says so.

**An arrow nested inside a type is VLT0136 (#305).** `Vec (u8 -> u8)`, `Option (u8 -> u8)`, a tuple element, and a parameter that takes a function, `(u8 -> u8) -> u8`, used to reach rustc as invalid Rust, in a parameter or anywhere else. They are now refused as VLT0136, like an arrow outside a parameter. An arrow in Rust's own spelling, such as `Box (dyn Fn(u8) -> u8)`, is accepted wherever it sits.

**An assignment constrains its value's type (#423).** `x := v`, and `x op= v` for the arithmetic operators, now relate `v`'s type to `x`'s during inference. An unsigned member whose parameter was used only as an assignment's value, such as `bump k = side *= k`, used to fail `VLT0128` "cannot infer a signature". Its parameter now takes the field's type.

**Implicit propagation leaves a tail call alone (#417).** Under `@!voltaic::propagate`, a call in tail position whose `Result` or `Option` is the kind the function returns is now the function's value, as `return` already made it, instead of gaining a `?` that rustc rejected with E0308. The tails of `|` rows, case arms and blocks at the end of a body count too. `voltaic migrate --propagate` no longer puts `~` on such a call.

**`data` has no braces and `deriving` is gone; run `voltaic migrate` (#319).** `data P { x f64, y f64 }` is `data P` with one `name type` field per line, and `deriving (Debug, Clone)` is `@derive Debug Clone` on the line above. The braced form and the `deriving` clause are refused as VLT0118, naming the new spelling, and `voltaic migrate` respells them. Record literals and patterns keep their braces.

**Attributes are `@`; run `voltaic migrate` (#318).** `#[derive(Debug)]` is `@derive Debug`, `#[doc = "x"]` is `@doc "x"`, `#![allow(x)]` is `@!allow x`, and a glued paren (`@cfg(test)`) is passed to Rust as written. `#[...]` and `#![...]` are refused as VLT0118, naming the `@` spelling, and `voltaic migrate` respells them. `#` inside strings and `rust """` blocks is untouched.

**`export` is now `pub`; run `voltaic migrate` (#348).** `export`, `export(crate)` and `export(in path)` are written `pub`, `pub(crate)` and `pub(in path)`. `export` is refused as VLT0118, and `voltaic migrate` respells it.

**`voltaic migrate --original <binary>` (#309).** The usage text and the changelog now name the flag that lets `voltaic migrate` read generation-1 input through a 0.3.0 compiler.

**Formatting (#130).** `voltaic fmt` now decides every blank line between items: one blank line between items, a run of one-line items of the same kind and visibility stays tight, a comment directly above an item belongs to it, and the same rule holds inside `class`, `instance` and `module` bodies. Imports are printed in three groups (`std`/`core`/`alloc`, external crates, `crate`/`super`/`self`), each merged and sorted, with one blank line between groups. Layout only: every downstream `voltaic fmt --check` goes red until the consumer reformats.

**Binary construction builds bytes from fields (#466).** `<<version:4, ihl:4, tos:8, total_len:16, rest>>` in expression position is the inverse of #145's binary patterns: it packs each field into the same runs a binary pattern reads, whole bytes at a time and big-endian within a run, so a field may cross a byte boundary and a construction matched back with the same layout gives back its fields (`examples/binary_construction.vlt`). With no tail the result is a fixed `[u8; N]`; a last element with no width is the tail, whose bytes are appended, and the result is a `Vec<u8>`. The generated Rust fills a zeroed array or vector in order — a one-byte run straight into its byte, a wider run through the smallest unsigned integer that holds it and `to_be_bytes` — so each field is evaluated once, left to right, and it compiles to the same optimised IR as a hand-written `to_be_bytes` builder (`benchmarks/pairs/binary_construction`). A computed value is masked to its width, as the reading side masks it; a literal too wide for its field is refused (VLT0164). A field's value is an operand — a name, a literal, a field or a bracketed expression — and `<<` opens a construction only where an operand is expected, so `x << 2` is still a shift. VLT0163 refuses a run that ends inside a byte, a width outside 1 to 64, a run over 128 bits, a missing width before the last element and an empty construction; VLT0165 refuses a pattern's spellings, `_`, `..` and `rest @ ..`. The tree-sitter grammar reads `<<` and `>>` as their own tokens, so a shift and a construction are told apart by the parser. No existing program changes: `<<` never began an expression before.

**Data over a type constructor: `data User` with `f String` fields (#136, slice 2).** A one-constructor record whose fields apply a parameter to one argument, as `name (f String)`, has kind `(* -> *) -> *`, and is specialised away like `Monad m`: every use is one plain struct named by joining the two names. `User Option` is `UserOption` with `name: Option<String>`, `User Vec` is `UserVec`, and a remaining parameter stays a generic, so `Row Vec u8` is `RowVec<u8>`. There is no built-in identity wrapper. A type synonym may now take parameters, `type Id a = a`, and one standing where a wrapper belongs is expanded into the fields, so `User Id` is `UserId` with plain `String` fields. A synonym used only that way is not emitted. A record literal takes its struct from what Lattice expects of it: an ascription, a parameter, or the function's return. Lattice now types a field read through the receiver's wrapper, so `draft.name` is `Option<String>`. A struct name that is already a type of the file, or that two wrappers both spell, is `VLT0166`. A record whose wrapper nothing fixes is `VLT0167`. A field using the parameter bare or at two arguments, or a type given where the wrapper belongs, is `VLT0129`, and `VLT0129`'s help text changed to say a record field may apply a constructor variable. An enum over a type constructor stays declined. `docs/COPY_SIZE.md` gains a *Specialised structs* table. `examples/wrapped_data.vlt` is the draft/final case. The design and its limits are `docs/115 - 117 - Kinds Beyond One Argument.md` §5 and §9.

**Opt-in laziness: `@lazy` on a binding (#137).** `@lazy` on the line above a binding computes its value once, on its first use. A local `answer = expensive 7` becomes `let answer = std::cell::LazyCell::new(move || expensive(7));`, and `LazyCell<T, _>` when the binding is ascribed. A parameterless module-scope binding becomes `static name: std::sync::LazyLock<T> = std::sync::LazyLock::new(|| e);`. The static keeps the author's name, with `#[allow(non_upper_case_globals)]` when the name is not upper case. Lattice and the reader see `T`. Every value use reads `*name`, and a method or field reads through `Deref` as `name.len()`. `voltaic sig` prints `name : @lazy T`, and the language server's inlay hint for a lazy local reads `: @lazy T`. Moving a non-`Copy` value out is rustc's `E0507`, and a captured borrow is rustc's error too. No clone is inserted and no check is added. `@lazy` on something that is not a binding is `VLT0160`. `@lazy` on a binding of the wrong shape is `VLT0161`: parameters, more than one equation, generic, `const`/`async`/`unsafe`/`extern`, `mut`, a pattern, or an `else` fallback. No keyword is added, and the generation-2 seed already parses the attribute. Laziness by default is declined in `docs/DECLINED.md`. `examples/lazy.vlt` and `examples/lazy_static.vlt` show one evaluation across several uses. The design is `docs/116 - 118 - Opt-in Laziness.md`.

**Python bindings from signatures (#159).** `@voltaic::export <crate>` above a `pub` function writes `#[<crate>::pyfunction]`, and `@!voltaic::export <crate> module = <name>` once in the crate's root file writes one hygienic `#[<crate>::pymodule] #[pyo3(name = "<name>")] mod __vlt_python { #[pymodule_export] use super::f; }`. The author names the crate; the compiler holds only PyO3's macro names and adds no dependency. The check runs on Lattice's solved judgement, so an unsigned definition is checked too: integers up to 64 bits, floats, `bool`, `char`, `()`, `String`, `&str`, and `Vec`, `Option` and tuples of those are exportable; other references, slices, polymorphic generics, functions, user `data` and `Result` are `VLT0903` naming the parameter. A missing module name or a malformed attribute is `VLT0904`; a private function, a non-root file (pointing at #33) or a non-function is `VLT0905`. There is no maturin integration; `docs/119 - 121 - Python Bindings.md` shows the author-side setup.

**Refinements: the implied subject, `head (xs where len > 0)` (#554).** On the owner's #321 row 11c ruling, a bare lower-case name inside a parameter's `where` is a member of that parameter when it is not a parameter of the equation and not applied as a function: `len` reads as `xs.len`. The parser rewrites it as it reads the equation head (`voltaic_ast::imply_subject`), so the solver, the hypotheses, `@checked` and the sidecar see the same tree as before. The old spelling that names the parameter still parses. `voltaic fmt` prints the implied form, so `voltaic migrate` rewrites old to new. A `data`'s refinement keeps `it.0` and a postcondition keeps `result`. The tree-sitter grammar gains `refined_parameter`, which it never had. `tests/refine/implied_subject.vlt`, `crates/voltaic-cli/tests/ui/refinement_implied_unproved.vlt`, doc 95 §10.18.

**Refinements: a caller learns a function's postcondition (#555).** After `left = withdraw total cost`, where `withdraw` promises `result <= balance`, the solver now holds `left <= total`: `result` is replaced by the binder and each parameter the postcondition names by its argument. Only a binding to a direct call is read, and only when every such argument is a name or an integer literal and the binder is not among them; otherwise nothing is added, which is the safe side. A function's own postcondition is proved with the same facts. Across files, the caller reads the callee's `withdraw ensures …` lines from the `.vlt.sig` of a module it imports the function from by name. Nothing reaches the generated Rust. `tests/refine/caller_learns.vlt`, `crates/voltaic-cli/tests/ui/contract_caller_unmodelled.vlt`, `crates/voltaic-cli/tests/cross_file_contract.rs`, doc 95 §10.19.

**Methods on dependency types (#45, 45d).** `voltaic sig --import` now writes a typed row for each method of a dependency's type, `Point.norm : f64`, which is the method's return type, from inherent impls and from trait impls for that type. Lattice types `p.norm`, `p.scaled 2.0` and `.scaled 2.0 p` on such a receiver from it, so an unsigned function whose only typed anchor is a dependency's method is now inferred. Anything unmappable is still left out, and so are a method whose return type mentions a variable and a name two traits both give the type. A local method call infers as before.

**VLT0711: a `?` into a declared error type with no `From` (#45, from #28 / plan 95 leaf 4).** A function declared `-> Result T D` whose `?` raises an `E` with no `From<E> for D` now gets a Voltaic diagnostic naming both types, the `?` and the written return type, before rustc's E0277. It fires only where the set of impls is closed: `D` private to the file (with no `module`), or `D` and `E` both from the same imported dependency or `E` from `std`. The import writes `D from E` rows (`D from *` when the source has no path) for this. Never fires when no error type is written (#140's unions cover that).

**Every command that judges a file reads the imported dependency signatures (#45, leaf 45e).** `voltaic sig --emit`, `--verify`, `--require-signatures`, `--deny`, `--why`, `voltaic fmt --check` and `gen`'s sidecar now see the signatures `voltaic sig --import` cached, as `sig` and `build` already did. `--require-signatures` therefore suggests the real type of an unsigned published definition anchored on a dependency call, and `fmt --check` accepts the sidecar `sig --emit` writes. A dependency's fields are no longer republished in the importing file's sidecar. The LSP is #41's.

**`voltaic explain <fn>` and the program skeleton (#50).** `voltaic build` writes `<file>.skel.json` beside the `.vrs`: for every function, after specialisation, the tree of `bind`, `call`, `branch`, `loop`, `closure` and `unknown` nodes, each with a `.vlt` span. A call names its callee as written, how it is reached (`direct`, `method`, `value`, `argument`) and whether it resolves (to the file or to an imported dependency signature); a call to a specialised copy names its template and where that came from. `"skeleton": 1` versions the schema. `voltaic explain <fn> [paths]` prints one function's outline, `--json` the data, `--all` every function. The file is a build output and is not committed (`*.skel.json` is ignored). Doc 120 is the schema and the corpus measurement. It is the sixteenth command.

**Holes in written signatures (#46, split A).** A `_` in a function's written parameter or result type (`twice : u32 -> (u32, _, _)`, `bumped : _ -> u32`) is now a hole Lattice solves from the body. The generated Rust states the solved type, because rustc refuses `_` in an `fn` signature (E0121). A hole the body cannot solve is the new **VLT0168**, which names the function and the most Lattice could infer. A function with a hole is never generalised. Before this, `_` was read as a type named `_` and reached rustc.

`voltaic check --watch <file>`: Lattice's findings at once on every save, rustc's verdict 300 ms after the last save; a new save cancels a pending or running rustc pass. No daemon. (#39)

The language server publishes both passes: Lattice's provisional findings (`source: "voltaic-lattice"`) on every open, change and save, and rustc's verdict (`source: "rustc"`) after a debounced, cancellable rustc pass on open and save. `initializationOptions.check.debounceMs` overrides the 300 ms. (#39)

Language server: completion (names in scope; fields, methods and class members of workspace types; #316's std method table for other receivers, marked incomplete), find-references and rename. Rename refuses keywords, `__vlt_` names, non-names, names already in scope, and names also used where Lattice does not follow them (interpolations, macros, `rust` blocks). (#41)

Language server: an Evaluate lens on a closed binding inside a function body, evaluated by hoisting its right-hand side into a synthetic top-level binding. (#157)

`voltaic_lattice::Query::binder_at` and `uses_of`. (#41)

The compile cache key includes the content hashes of every upstream `.vlt.sig` the resolver can read, so a changed sidecar recompiles its dependants. (#39)

A Lattice conflict (VLT1004) is provisional: once rustc answers, it stands only if rustc also failed. (#39)

`voltaic_emit::STD_METHODS` is public. (#41)

`voltaic check`: a rustc error in the middle of a restructured line (`total = a + b` becoming `let total = a + b;`) is remapped to the same token in the `.vlt`, matched by text and occurrence, instead of shifting the column by the indentation alone, which landed several characters off (#496).

A reference among the arguments of a juxtaposed type application (`Result u8 &str`, `&'a T`, `&mut T`) is an ordinary argument; it used to end the argument run, leaving `Result<u8>` and VLT0130 at the call of a template (#553).

`voltaic fmt` no longer pulls the first row of a `const` whose value is a ladder up onto the `=` line; the rows sit on their own lines under the `=`, with the `=` signs aligned, as in any other ladder (#543).

#497: could not be reproduced (no `self` reaches the output when a binder named `it` shadows a member's receiver); `shadowed_receiver` is added as a regression guard in the fmt layout fixtures.

`voltaic-lsp` serves `.vlt.md` documents (#489). The server runs the literate translation on open and change, publishes diagnostics at Markdown positions (none for prose or fence lines), and answers hover and inlay hints inside code blocks. Formatting and semantic tokens return nothing for a literate document. The VS Code client adds `**/*.vlt.md` to its document selector.

`crates/voltaic-cli/tests/book.rs` holds the book's language pages to the compiler (#490): every `voltaic` block must be an include of a built example or inline literate source that builds as one module; `voltaic ignore` marks prose.


Docs only (#47): macro definition stays unreachable and not declined, and `docs/DECLINED.md` no longer says both; the route is a `rust` block.
**Batch 3 of the 3.0 work.**

**The debugger in Zed, and its session as a file (#43, doc 127 §9 and §10).** The Zed extension under `editors/zed` registers a debug adapter named `voltaic`, which runs `voltaic dap`: an entry in `.zed/debug.json` with `"adapter": "voltaic"` and `"request": "launch"` puts breakpoints and steps on `.vlt` lines, with the same options as VS Code and `"backend"` to name the adapter behind it. The extension now has code (`src/lib.rs`, against `zed_extension_api` 0.7.0, compiled by Zed and checked in CI), which also answers the `voltaic-lsp` command the manifest has declared since plan 49. The scripted debugger session now compares what it exchanged with `crates/voltaic-cli/tests/dap/session.transcript`, and two new sessions over `tests/dap/binders.vlt` stop inside a compiler-written closure, where `__vlt_1` is hidden by default and listed as `virtual` under `showGenerated`. No editor is driven through a session, and no screen recording was made; the transcript is the evidence.

- `sig --import` and every command that reads the dependency cache follow `CARGO_TARGET_DIR` (#45).

- `build`, `check`, `fmt`, `gen` and `cargo-check` take `--json`: one `{"schema": 1, "diagnostics": [...]}` document on stdout, shared with #38 and `explain --json` (#50, doc 120 §6.1).

- **Typed holes: depth two, dependency candidates, and the book (#53).** The fill for a `?name` hole now applies a function to the locals and parameters whose types are its arguments', so `(price order)` is offered where `(price ?cost1)` was, and an argument nothing fits stays a new hole. Items of an imported dependency are candidates once `voltaic sig --import` has given them a type, inserted under the path that reaches them (`(probe::parse text)`). The function the hole is in is no longer offered. The book's language-server page gained *Filling a hole*. `?name` is still not coloured by the editor grammars. Doc 126 §3, §5.

- **Resumable `do`: nested blocks, callee hashes and the benchmark (#54).** A row that draws from another resumable function now holds that function's state enum in its own state and steps it, one inner step per outer step, so a stored outer state carries a half-run inner block as plain data (`tests/run/resumable_nested.vlt`); a function drawing from itself is `VLT0186`. `__VLT_SHAPE` is now the definition hash, which folds in the hashes of everything the block calls, so editing a callee changes the shape and editing an unrelated function does not (`voltaic-driver/tests/resumable_shape.rs`). **The shape of every existing resumable block changes with this release.** `benchmarks/pairs/resumable_do` measures the enum against boxed closures: 0 allocation sites and 0 indirect calls against 4 and 25. Doc 125 §3.1, §5, §6.

- **`voltaic ts` prints generic `data` and `type` declarations** (#56). A generic type prints as a generic TypeScript type, and its guard takes one guard per type parameter: `isPage(value, isA, isB)`. A lifetime parameter, a phantom parameter, a field over a type constructor and a wrong argument count are still listed with a reason.
- **The TypeScript backend's round trip is tested against serde** (#56). `crates/voltaic-ts/tests/golden/contract.vlt` is compiled by `voltaic build` and by `voltaic ts`. serde encodes values with the generated Rust and the generated guards accept them; TypeScript encodes the same values, typed by the generated types, and serde decodes them. `serde` and `serde_json` are dev-dependencies of `voltaic-ts` only.
- **The book has a TypeScript declarations page** under Reference (#56).

**`voltaic lift` lifts trait impls and generics, narrows build failures to statements, and gains `--idiomatic` (#57).** A trait impl or a generic impl becomes an `instance` block, a generic function carries its parameter list in `given <…>` and its predicates in a trailing `where`, and a struct, enum or alias over plain type parameters is a `data` or `type` with lowercase parameters. `const`, `async` and `unsafe` functions, `impl Trait`, `dyn Trait`, lifetimes and `Fn(A) -> B` lift too. Over `tests/golden` the items kept whole in `rust` blocks fall from 343 to 132 of 791. A lifted statement that does not build now goes back to a `rust` block on its own; before, its whole item did. `voltaic lift --idiomatic` also rewrites `?` chains to `do`, `into_iter().map(…).collect()` to a comprehension and positional format arguments to interpolation. Each rewrite is proven by the same round trip and withdrawn for a statement where the generated Rust would differ, so it cannot be combined with `--unverified`. The book has a page, *Lifting Rust* (`www/src/reference/lift.md`), and doc 129–131 records the new census and §8 on `--idiomatic`.

- **`build --kani` exports functions with non-scalar parameters, and has a measured run (#58).** A parameter may now be a tuple, `Option`, array or plain `data` of scalars (the `data` gains `#[cfg_attr(kani, derive(kani::Arbitrary))]`), a slice or `Vec` of those, or a reference to one. A slice is every sub-slice of an arbitrary array and a `Vec` is `kani::vec::any_vec`, both of at most 4 elements, or `--kani-bound N`; such a harness also gets `#[kani::unwind(N + 1)]`. A `&mut` parameter is named in `kani::modifies`. `VLT0811` now covers only what is left (`&str`, `String`, `Box`, generics). First run, Kani 0.68.0 / CBMC 6.11.0: `exported` 2 of 2 and `exported_shapes` 7 of 7 harnesses verified, and the deliberately false `tests/kani/refuted/false_promise` refuted, 9 s in all (doc 123 §8). The nightly script now also requires every `refuted/` case to be refuted.

- **Type providers read migrations and JSON Schema, and `voltaic sig` lists what they generate (#149).** `@voltaic::provide` now takes a directory of `.sql` migrations, applied in file-name order, with `ALTER TABLE` (`ADD COLUMN`, `DROP COLUMN`, `ALTER COLUMN … SET/DROP NOT NULL` and `TYPE`, `RENAME`), `ALTER TYPE … ADD VALUE`, `DROP TABLE` and `DROP TYPE` over what an earlier statement created; and a JSON Schema `.json` file, whose `$defs` and titled root become records and enums (`required` and `null` decide `Option`, `array` is `Vec`, `$ref` is the named type, a `format` can be mapped on the attribute). Both join the cache key and `watch`. No crate was added: the JSON reader is hand-written in `.vlt`, and no `$ref` is ever fetched. `voltaic sig` runs the provider and lists each inline module's types and functions as `module::name : shape`, and `sig --json` carries them as `members`. The codes are the existing `VLT0180` to `VLT0184` (doc 124 §8 to §10).

- **Little-endian binary fields** (#467, doc 130): `length:16/le` reads a field of a binary pattern, or packs a field of a binary construction, least significant byte first. Big-endian stays the default and `/be` is accepted. A little-endian field is whole bytes on a byte boundary (`VLT0138` in a pattern, `VLT0163` in a construction, no new code); a little-endian literal stays a pattern, as byte literals in file order. `examples/binary_little_endian.vlt`.

- fix(fmt): `voltaic fmt` no longer rewrites `it.refuse` to `self.refuse` after a `'"'` char literal (the quote opened a phantom string), which broke a let-else `else` block (#497)

- **One-shot effects and `resume`** (#549, doc 125 §9): in a row of a resumable `do`, `x <- op request` on an effect's operation suspends. The suspended frame is a variant of #54's state enum holding the live values and the request; `resume frame answer` moves it back in and runs to the next bind, and `frame.pending ()` is the request while it waits. `resume` is a contextual keyword. Resuming one frame twice is the new `VLT0189`, naming the multi-shot decline (rustc cannot report it when the enum derives `Copy`); a borrow live across a suspension, or a borrowed request, is `VLT0134`. `docs/DECLINED.md`: one-shot moves from "lifted in principle" to shipped; multi-shot stays declined.

Fixed: a sibling module with no `.vlt.sig` is read from its source for call arity, so `shape (&a) $ &b` is one call, `shape(&a, &b)` (#578).

Fixed: under `@!voltaic::propagate` a fallible call into a sibling module with no `.vlt.sig` gets its `?`, the callee being read from its source (#579).

Fixed: `"{x:?}"` and `"{x:>4}"` on a bare name pass the spec through to the format string instead of emitting `let __vlt_t: ? = x` (#581).

Fixed: a member that writes `&'static str` keeps `'static` in the emitted signature (#582).

- fix(fmt): a guard ladder testing a record pattern is no longer turned into equation clauses, which changed what a wrapped (`User Option`) scrutinee builds; the wrapped_data_pattern exemptions from fmt_roundtrip and vlt-fmt.sh are gone (#584)

- fix(lattice): `Some x` and `None` have their `Option` type in `voltaic sig` for an unsigned definition, where they were left as `?n`; `Boxed (f x)`, `Vec::from [..]` and `vec! ..` are still unresolved (#585, partial)

Fixed: `Some source.to_string ()` groups the method call: `Some(source.to_string())` (#586).

- fix(lexer): a malformed attribute path (`@voltaic:8export`, `@a:b`) is refused at parse time instead of being emitted as Rust that does not parse; the ui cases for VLT0906 and VLT0907 are restored (#587)

- A prefix `&` after an application head borrows: `f &(x)` is `f(&(x))`, not `f & (x)` (#593).

- A path with lowercase leading segments, such as `crate::Severity::Error` or `std::cmp::Ordering::Less`, is a constructor after `is` (#594).

- A ladder is a record literal's field value, and a `,` ends the ladder's last row (#596).

- #597: lambda form of matches! with an if guard is now VLT0118 (RetiredSpelling), pointing at the verbatim matches!(x, Pat if guard).

- `voltaic lift` parenthesises an array argument to a call or method: `v.extend ([1, 2])` (#601).

- `voltaic lift` lifts inherent-impl members that carry `///` docs (#602).

- `eval`, `ts`, `lift`, `migrate` and `new` take `--json`, so every command that answers once prints one `{"schema": 1, "diagnostics": [...]}` document. The diagnostic shape is now `voltaic_diag::Wire`, shared by the CLI and the MCP server: `voltaic_build`, `voltaic_check` and `voltaic_fmt` answers gain `schema`, and their diagnostics gain `end_line`, `end_column` and `notes`. `docs/JSON_OUTPUT.md` is the schema; `tests/agent-tasks/` records the reference measurement (1 of 8 programs correct without the reference, 8 of 8 with it) (#38).

- `voltaic fmt` no longer changes what five fixtures build to: it keeps the parentheses in `&(x)`, puts a ladder used as a record field value on its own lines, and does not fold a ladder whose test is a path such as `crate::Severity::Error` into a clause head; the five exemptions in `fmt_roundtrip.rs` and `vlt-fmt.sh` are gone (#608)

- `voltaic fmt` writes no `.vlt.sig` unless asked: it refreshes a sidecar that exists, and the new `--sidecars` flag writes one for every file (`--existing-sidecars` is accepted and now the default) (#598)

- a `VOLTAIC_UPDATE=1` run of the `ui` test refuses to record a solver timing (`ended without answering`, `did not answer within`) as an expectation, so a loaded machine can no longer pin one (#599)

- import inference no longer reads a ladder row such as `| BinaryOp::Eq.power () > 3` as a declaration of `BinaryOp`, so the bare name keeps its `use` for the whole file (#609)

- a `VOLTAIC_UPDATE=1` run of the `port` test stages every crate and checks the whole new generation together, with each crate swapped in against the new ones before it, and writes no `src/` unless all of them compile, so a change that spans crates no longer leaves a half-written tree (#610)

- Lattice types `format!` as `String`, `concat!` and `stringify!` as `&str`, and `vec!` as `Vec<T>` of its elements (in a walked body), so a function returning one needs no signature (#615).

- `voltaic sig | head` (and every other printing command) no longer panics on a broken pipe: it exits 141 with no message (#616).

- `bootstrap.sh` names the crate the seed rejected, prints the seed's diagnostics, and exits non-zero; it also fails if the seed wrote no `.rs` for a crate (#617).

- Building a fixture under `crates/voltaic-cli/tests/run/` by hand no longer breaks `the_corpus_holds_only_cases_and_expectations`: a case's own `.vrs`, `.vrs.map`, `.skel.json` and `.vlt.sig` are accepted and `.gitignore`d (#618).

- **Regression fixtures for an inner attribute, a blank line, then `@derive`** (Industrial/voltaic#580): the shape no longer fails on the 3.0 branch, and three parser fixtures keep it that way.

- **`VLT1005` warns on `callee -b` and `callee *b`** (Industrial/voltaic#15 Q1): a space before a prefix `-` or `*` and none after, where the left operand is a function or method that still wants an argument, keeps its binary reading and says `did you mean `(-b)`?`.

- **A spaced `[` after a leading-dot method is a list argument** (Industrial/voltaic#15 Q2): `.extend [1, 2, 3] v` is `v.extend([1, 2, 3])`; `v [0]` still indexes. Previously `VLT0101`.

- **A plain string literal is not converted to `String`** (Industrial/voltaic#15 Q4): recorded in `docs/DECLINED.md` and the book. Write `Err "fixed text".to_string ()` or interpolate.

- **Generic type aliases have a GRAMMAR row** (Industrial/voltaic#20 Q1): `type Thunk v = ...` is the spelling, with a run fixture.

- **A bare mention of an imported nullary function is a call** (Industrial/voltaic#20 Q2): `twice modules` is `twice(modules())` whether `modules` is declared in the same file or imported, reading the arity from the sibling or workspace-crate `.vlt.sig`. A name with no published arity stays a value.

- **`.sdx` is no longer read** (Industrial/voltaic#35). `build`, `check` and `fmt` refuse a `.sdx` and point at `voltaic migrate`, which still reads it; directory walks skip it. The release that removes it is 3.0.0, not the 2.1.0 the deprecation note had promised.

- **`voltaic sig` and `voltaic explain` list each call whose callee row cannot be read** (Industrial/voltaic#579): under `@!voltaic::propagate`, a call into a sibling module with no `.vlt.sig` publishing it and no written signature is listed as a `note:`. The build stays quiet.

Emit: a ranged `data` that derives `Deserialize` now decodes through its checked constructor (`#[serde(try_from = "u8")]` and a generated `TryFrom`, error `String`), so `101` is refused for `0..=100` (#600).

Tree-sitter: a field or method in a signature postcondition, `where result <= xs.len`, no longer gives an ERROR node (#604). Parser regenerated at ABI 15.

- fix(emit): a parameter used only in a refinement is bound with `let _ = &name;`, so rustc no longer warns of an unused variable (#605). The erasure identity ignores exactly those lines.

Emit: a function a file defines itself is no longer re-typed by a same-named function published by a sibling module (the sibling sidecar's names reached the file by name only, so a plain `argument` gained a `?` because another module's `argument` returned `Result`) (#606).

Refinements: a `tests/refine/` program may take an `Option` parameter; the erasure test no longer rejects an `Option<` the program itself names (#607).

- The book has a chapter for `voltaic new`, *A project* (`www/src/tour/new-project.md`). Its commands are read from the page and run by `new_project.rs`. The id_effect service template moved to #614 (after 3.0), and generators that write `.vlt` are Industrial/id_effect#279 (#37).

- **Error and requirement parameters (#46, splits C and D).** A function composing two effects of a three-parameter type may write `Eff u32 _ _` or no signature; equal `E` and `R` unify, the generated Rust states the full type and `voltaic sig` prints it. Two effects whose requirements are different declared `data` types no longer end in `VLT0168`: Lattice writes what does unify and rustc reports the mismatch (`E0271`) with both types. Measured on the corpus: 70 of 664 written two- and three-parameter results are inferable from the body; the rest wait on dependency signatures (#45). Doc 92 section 12.

- **Imported signatures reach closures, generic types, an impl's associated types and path dependencies (#45).** `voltaic sig --import` now maps four things it left out:
  - an `impl Fn(A) -> R` argument, or a variable bound by `Fn`, `FnMut` or `FnOnce`, is the arrow `(A -> R)`, so `probe::apply (\x -> x) + k` has a result (`apply : (u8 -> u8) -> u8`);
  - a field or method of a generic type is written with the type's variables by position and read at the receiver's arguments: `Wrapper.inner : a`, `Option.unwrap : a`, `std::collections::HashMap.get : Option<&b>`, `Vec.pop : Option<a>`;
  - `Self::Item` in an impl is the type that impl gives it, so `.next` and `.into_iter` are typed where the impl declares them (`std::vec::IntoIter.next : Option<a>`, `Vec.into_iter : std::vec::IntoIter<a, b>`);
  - a workspace path dependency (no `source` in `Cargo.lock`) is imported like any other, unless it is written in Voltaic and publishes its own `.vlt.sig`.

  The standard library's import stays opt-in (`--std`): with it, every compiled program is unchanged, but seven committed sidecars and two `voltaic sig` verdicts are not (doc 112 §11.5). Provided trait methods such as `.map` are still unresolved (§11.6). Re-run the import to get the new rows: a cached signature file is not rewritten.

- **An instance over a trait answers for an imported type that implements it (#583).** With the standard library's signatures imported, `std::future::ready a` is `std::future::Ready<a>`, and a call or `do` at it looked for an instance of `Ready` and refused with `VLT0130`, although the program declared `instance Monad Future`. `voltaic sig --import` now writes one `Owner implements Trait` row per trait impl (`std::future::Ready implements std::future::Future`, `Circle implements probe::Area`), the driver reads them into `Declarations::implements`, and specialisation resolves a constructor with no instance of its own through the one declared instance whose trait the type implements. Two candidate traits stay unresolved. Signature files written before this have no such rows: run `voltaic sig --import --std` again (and delete a dependency's cached file to re-import it).

**Removed: `voltaic lean` and the `voltaic-lean` crate (#500).** The command emitted a Lean 4 model of a file's pure fragment, and every theorem about that model had to be stated and proved by hand. The owner's rule is that a proof costs the author nothing, so the command, the crate, `scripts/lean-check.sh`, the `:lean-check` gate, the CI `lean-check` job, `docs/LEAN.md` and the hand-written proofs in `crates/voltaic-diag/proofs/` are gone. `docs/DECLINED.md` has the row. `voltaic-lean` is not published for 3.0.0. The CLI has 18 commands.

**Refinements are experimental in 3.0.0 (#500).** Refined parameters, refined `data` (#52), contracts (#155), ranged integers (#156) and the wider fragment (#134) keep working as they did. They are marked experimental because the solver reasons over unbounded integers: `i + 1 < xs.len` proves `i < xs.len` even where `i + 1` wraps. `crates/voltaic-cli/tests/refine_overflow.rs` pins the three known cases. A refinement is erased, so no generated Rust depends on such a proof. `docs/134 - The Invisible Solver.md` §3.2 and §6.

**Automatic panic obligations were built, tested on `voltaic-lexer` and removed (#500).** Under `voltaic sig --deny panic` the solver was asked about every index, slice range, division and integer overflow with no annotation written. On the lexer it generated 79 obligations and proved none: 30% would have needed a written predicate (the owner's threshold was 10%) and 18 were false alarms no guard could fix (the threshold was zero). Solve time passed, at 0.1× of analysis warm. `--deny panic` is unchanged from 2.x. Inferred preconditions and counterexamples move to a follow-up. `docs/134 - The Invisible Solver.md` has the numbers.

- **Fixed: a refinement proof now accounts for integer overflow** (Industrial/voltaic#612). The solver reasoned over unbounded integers, so `| i + 1 < xs.len () = get xs i` proved `i < xs.len`, which is false at `usize::MAX`. Arithmetic in an expression Rust evaluates (a guard, a loop range, an argument, a result) is now recorded with its integer type: in a hypothesis it holds only where it fits, and in a goal it must be proved to fit. A parameter with a written integer type is within its type's range, and `usize::MAX` is a symbol, so a proof holds at every pointer width. Such a call is refused with `VLT0803`, and the message names the arithmetic that may overflow. **A program that relied on the old behaviour stops building**: add the guard that rules the overflow out, as in `| i < xs.len () && i + 1 < xs.len () =`. Arithmetic on a local with no written type has no range and proves nothing. Every program in `tests/refine/` is proved as before, and solve time is unchanged within noise (doc 134 §7).

- **A pattern test is a value (#595, doc 133).** `scrutinee is Pattern` is a `bool` wherever a `bool` may stand: `ready = head is Some _ && armed`, `\s -> s is Shape::Dot`, `!(x is None)`, an argument, either side of `&&` and `||`. It lowers to `matches!(scrutinee, Pattern)`. `is` binds as `==` does, tighter than `&&` and looser than arithmetic. Outside a ladder condition the pattern may not bind a name: `VLT0140` says to make the test a ladder row, where the name is in scope. Ladder conditions are unchanged and still bind. New `Expr::Is` node, a tree-sitter `is_test` node, and formatter support.

- **Fixed:** `voltaic sig` now gives a type to the result of `Some x`, `None`, a user's generic constructor (`Boxed (f x)`), `Vec::from ([..])` and `vec! \-> ..`, so an unsigned function that returns one gets a signature. A receiver member's written result is kept as written when its body would be judged differently (`Option (&T)` over `Some binder`) (#585).

- **Fixed:** a function inside an inline `module` is now inferred. Before, an unsigned one was emitted without its types and `voltaic build` still exited zero. Its judgement is published under its path (`db::next`), and code outside the module that calls it is typed from it (#603).

- **Added:** inline evaluation now offers an **Evaluate** lens on a closed argument of a call and on a closed branch (a guard's arm, a ladder's row, an `if` block, a `case` arm) inside a function body. The value is shown at the end of the expression. Lattice's `Query::type_of span` gives the type of any expression the walk visited, which is what made this possible (#157).

- **Fixed: Lattice reads a generic record's field at the record's type arguments** (Industrial/voltaic#619). `op.seed` on an `Op i32` is `i32` and `op.f` is `fn(i32) -> i32`, where both used to keep the declaration's own `T`. Only records with an applied parameter (`f a`) were instantiated; every generic `data` is now, including a parameter spelled inside a type Lattice keeps as text (`fn(t) -> t`).

- **Fixed: `voltaic sig` reports a conflict between two scalars as the program's** (Industrial/voltaic#620). A number, a `bool`, a `char` and a `str` are never one another, behind a reference or not, so a mismatch between two of them is a contradiction wherever it surfaces: `double flag` with `double : i32 -> i32` and `flag : bool` is an error now, where it was counted among "obligation(s) Lattice could not discharge, which is a gap in Lattice". The same rule decides `VLT1004` at build, and a contradiction at a call names both types. The note for what is left no longer assigns blame: each is "a gap in Lattice or a question for rustc". `docs/136 - What Sig Claims.md` §2.

- **`voltaic sig` marks a position Lattice left undecided as `_`** (Industrial/voltaic#628), in the plain listing and in `--json`'s `type`. `shout text = text.to_uppercase ()` is `_ -> _`, where it was `?0 -> ?2`; `picked : bool -> i32` whose body returns a `&str` is `bool -> _`, where it was `bool -> &str`. A note on stderr says what `_` means and how many there are, and `--json` adds `"undecided": <count>` to each definition that has any. A free hole (`pair left right = (left, right)`) keeps its `?N`, and the `.vlt.sig` sidecar is unchanged. `docs/136 - What Sig Claims.md` §3.

- **Documented, not changed: adjacent guard lines are one ladder** (Industrial/voltaic#621). Consecutive `| cond = ...` rows are one if/else; a blank line or another statement separates two. The `if`/`else` row in `docs/GRAMMAR.md`, the book's bindings chapter and the run fixture `ladder_adjacency` say so.

- **Fixed: `given` as a binding or parameter name reports `VLT0114`** (Industrial/voltaic#622), the reserved-word code, with a hint, instead of a generic `VLT0102`/`VLT0103`.

- **Fixed: `voltaic fmt` keeps the parentheses `clippy::precedence` needs** (Industrial/voltaic#625): around an arithmetic operand of a shift or bitwise operator, and a shift or bitwise operand of an arithmetic one, so `u128::MAX >> (128 - bits)` keeps them. Parentheses within one operator class, such as `(a * b) + c`, are still removed.

- **Fixed: refinements (experimental) prove a bit-operation predicate over `usize` or `isize` at 16, 32 and 64 bits** (Industrial/voltaic#626), and it must hold at all three, instead of at a fixed 64.

- **Fixed: refinements (experimental) read `len` as a length only for a slice, array, `Vec`, `str` or `String`** (Industrial/voltaic#627). A user type's `len` field or method is no longer read as a non-negative `usize`. A `len` on a value with no written collection type, such as an unannotated `xs = vec! ...`, no longer gets the non-negative fact either.

- **`format! \-> "a {}" \-> x` parses and emits `format!("a {}", x)`** (Industrial/voltaic#629). An empty string hole `{}`, or one that starts with a spec (`{:?}`, `{:>3}`), is a positional placeholder filled by the later `\->` arguments. A plain `"a {}"` literal with no arguments now emits `format!("a {}")` rather than being refused with `VLT0102`, so a missing argument is reported by rustc.

- **`docs/MIGRATION.md` is the 2 → 3 guide** (Industrial/voltaic#294). §3.11 has one entry per #289 wave and #321 ticket: the 2.0 spelling, the 3.0 spelling and the `voltaic migrate` pass that rewrites it, or "manual" and why, plus the 3.0.0 changes with no transform (`.sdx`, `voltaic lean`, experimental refinements and the overflow-aware proof of #612). Every example is a `{{#include}}` of a fixture `migrate.rs` runs, and the new `crates/voltaic-cli/tests/migration_guide.rs` holds the guide to that, to the flags `voltaic migrate` reads and to the paths it cites. §6.1 and §6.2 now say what shipped: `do` is kept (and the migrator still refuses a file that holds one), and nested optionals are not flattened.

- **The book teaches the 3.0 surface (#295).** Every chapter under `www/src` uses the 3.0 spellings, and a removed construct appears only in a "removed in 3.0" note: `self`, `export`, `#[...]`, `#{...}`, braced `data`, `deriving`, `Vec<T>`, `|>`, `try`, `catch` and `??`. *Your first program* starts from `print` and an interpolated string. New sections cover `x is P` as a value, sections with `_` and `(.f)`, mode ascription (`x@clone`), labelled arguments, bracket-chosen containers, compound assignment, the three kinds of hole, resumable and fused `do`, literate files, `--json` and the MCP tools, and refinements, marked experimental; `voltaic lean` is listed as removed. Four examples with goldens and run expectations back the new sections: `print`, `pattern_test`, `short_lambda` and `modes`. Corrected along the way: there is no `voltaic run`, no `%w` literal, no `and`/`not` operator and no relational pattern, the keyword count is 38, one Rust construct is unreachable (not eight), and a `rust """` fence doubles its braces.

- docs: the reference documents are regraded for 3.0 (#296): `DECLINED.md` gained the call-site parentheses row (`f(x, y)`, #321 proposal 12) and is final for 3.0, no `GRAMMAR.md` row cites #289 as pending, doc 89 Milestone 16 is met at the measured 38 keywords, and plans 93-99 and 102-104 carry dated closing notes.

- **`voltaic migrate` takes a 2.0 file whose strings and spellings both changed, and no longer refuses a `do` block** (#632). A file with an old `#{x}` hole or a literal brace in a string *and* another retired spelling was refused by both passes. The default pass now tries the file as written and, when the gate refuses that, with its strings read by the 2.0 rules, and writes whichever the old Rust proves; `--interpolation` reports such a file as *left for the default pass* instead of refusing it. A line ending in `do` no longer makes a file `manual`: `do` is unchanged in 3.0, so the spellings beside it migrate. The non-strict gate now compares the inside of a string literal character for character — it used to drop braces, commas and whitespace there too, so a 2.0 literal `{n}` in a macro's string could pass as a 3.0 hole. The usage summary and the `--original` messages name 2 → 3 and 2.0.0, and the summary lists all thirteen flags. Fixtures: `do_block.vlt`, `mixed_hole.vlt`, `mixed_brace.vlt`, `mixed_literal.vlt`; `manual.vlt` is gone. `docs/MIGRATION.md` §3.11 and §6.1 drop both workarounds.

- `voltaic fmt` no longer rewrites the placeholder sections `(_ * 2)`, `(_ - 2)` and `(_ & 2)` to `(* 2)`, `(- 2)` and `(& 2)`, which parse as a dereference, a negation and a borrow and build to different Rust (E0614). It keeps the `_` when the operator also opens a prefix form (#633).

- The tree-sitter grammar parses labelled arguments after a number (`transfer from: 1 to: 2`): `1 to` was read as a quantity with the unit `to`. `examples/labels.vlt` covers it (#634).

- **emit**: a method chain of two or more links longer than rustfmt's 60 columns (receiver included) is now written one link per line, and a `println!`/`format!`-style macro whose arguments are all plain names, paths or fields puts the format string on its own line and the arguments together on the next, so both are rustfmt-clean (#635).

- **3.0.0 release documentation** (#297): `docs/RELEASING.md` lists the twelve published crates (with `voltaic-dap`, `voltaic-ts` and `voltaic-lift`, new in 3.0.0); the editor extensions version independently of the language (`editors/README.md`); the interpolation rows of `docs/GRAMMAR.md` spell `"{x}"`; the language-server reference says dependency members are completed once imported; the README headline no longer lists pipelines and composition.

- CI: the gates job has 60 minutes; the batch 5 suite outgrew 45.


- **`voltaic migrate` takes the 2.0 examples to 3.0** (#640): 54 of the 57 programs of the `v2.0.0` tag now migrate through the gate and print what they printed, up from 42, and the other three are reported `manual` with a hand migration that `docs/MIGRATION.md` §6.7 gives and a test runs. The default pass respells a retired spelling inside a string hole (`|>`, `??`, `Vec<u64>`), a lower-case type head in a signature (`m<a>`), a type application in argument position (`nickname (Option String)`), and a receiver that was not first (`minus : u32 -> &self -> u32` and its equations). It leaves the text of `given <…>` alone, keeps a guard ladder as a ladder instead of rewriting it to equations (`voltaic fmt` does that afterwards), accepts `x = x + v` becoming `x += v` against a recorded 2.0 build as it already did against the original, no longer calls an `if` inside a verbatim macro body `manual`, and `--interpolation` no longer doubles the braces of `format! { … }`. A file holding `??`, `catch` or `try` is refused as `manual` with the reason: 3.0 lowers them differently, so no respelling keeps the Rust. A gate refusal for source that does not compile now prints the diagnostics. Fixed in the compiler: a member of an `instance` block declared inside a function body that names its receiver `it` emitted `match it`, which is not Rust.

- **`voltaic migrate --interpolation` is gated** (#654): it compares the rewritten file's Rust with the `.vrs` beside the file or with what `--original <binary>` builds, and refuses a difference as the default pass does. It used to write any result that parsed. A file with neither a recorded `.vrs` nor `--original` is now refused, so `voltaic migrate --interpolation src/` on a 2.0 tree needs `--original`. Running the pass over source that is already 3.0, where it would double the braces, is refused and writes nothing.

- **The README teaches 3.0** (#641). Its samples were Voltaic 1 and 2 spelling (`self`, the `instance` header, `deriving`, `|>`, `case … of`, `#{name}`), most of which no longer compiled and one of which printed the wrong text. Each is now an excerpt of a program under `examples/`, and `crates/voltaic-cli/tests/readme_samples.rs` fails if a `voltaic` block stops being an excerpt of an example or a `rust` block of a golden.

- A string literal with `#` right before a hole (`"hi #{name}"`, the Voltaic 2 spelling, which prints the `#`) now warns `VLT1006`, naming `{name}` and the literal escape `#{{`; `voltaic migrate --interpolation` output and raw strings are silent. `examples/parallel.vlt` had one such string and printed `#27`; it now prints `27` (#642).

- `voltaic-lsp` and `voltaic-mcp` are published to crates.io: `cargo install voltaic-cli voltaic-lsp voltaic-mcp` installs the compiler, the language server and the MCP server (#643).

- `voltaic-lsp` exits after `shutdown` + `exit` (code 0), and with code 1 on `exit` without a prior `shutdown`; it used to stay alive (#644).

- `VLT1004` for a call whose arguments disagree now names the callee, prints no raw type variable and spans the call rather than the whole function (#645).

- Every subcommand answers `--help` and `-h` with its own usage (`voltaic new --help` no longer creates a package); LSP hover on a local, parameter or argument shows that name's type and range; `voltaic explain file.vlt` explains the file; `voltaic-mcp` reports its own name and version in `serverInfo` (#646).

**A member that calls a `&mut self` method of `std` on a field gets `&mut Self` (#647).** `data Stack` with `items (Vec i32)` and `push x = items.push x` was emitted with `&self`, and rustc answered `E0596`; only an assignment (`value += 1`) raised the receiver. Lattice now raises an inferred receiver when the body calls a method the standard library declares with `&mut self` on a declared field of type `Vec`, `String`, `VecDeque`, `HashMap`, `BTreeMap`, `HashSet`, `BTreeSet`, `BinaryHeap` or `Option` (`push`, `pop`, `clear`, `insert`, `sort`, `iter_mut`, `take`, …; the table is `STD_UNIQUE` in `crates/voltaic-lattice/vlt/std_receiver.vlt`), through nested fields, an index on a `Vec`, and a closure. The rule goes by the field's declared type, not by the method's name: a member that only reads (`len`, `iter`, `get`) stays `&Self`, a method of the program's own type is not touched, and a written `&Self` is still a pin. Doc 94 §10.12.

**`else` reads a written type (#647).** `held : Option u32 = …` followed by `(held else 7)` was `VLT0701`; `else` now reads the type Lattice solved for the value on its left where no call gives it a row, so a binding or parameter with a written `Option` or `Result` type is enough. A call into the standard library still has no signature (`(std::env::var "X" else …)`, `((m.get "a").copied () else 9)`): `VLT0701` and `VLT0704` now say to write `.unwrap_or` / `.unwrap_or_else`, or to bind the value with its type first. Doc 93 §10.18.

**A project's `src/` is its crate root (#647).** `import crate::store::{Inventory, empty}` then `mut inv = empty` emitted `let mut inv = empty;`: the driver read a crate's sibling files only under a directory named `vlt`. It now reads them under the `src/` beside a `Cargo.toml` too, so a bare imported function that takes nothing is the call it is in its own file, and a member declared in a sibling file with a sidecar has a type for `else` (`(inv.remove "gear" 3 else 0)`).

- **comprehensions**: a generator may draw a pattern that matches every element, `[k + 1 | (k, _) in pairs]`, in list, set, map and `par` comprehensions; it lowers to the closure's parameter. It used to be read as a guard and **dropped**, emitting a one-element array that could compile to the wrong program when the names were in scope. A pattern that can fail (a literal, a range, an alternative) and a comprehension with no generator at all are `VLT0101` instead of a dropped qualifier (#648).
- **`else`**: `n = e else v` with a plain-name pattern is the value `else` (`.unwrap_or`), not a let-else rustc rejects with E0308; `Some x = e else break` and every `else` followed by a line break, `return`, `break`, `continue` or a label are unchanged. A binding whose whole value is parenthesised, `a = (x else v)`, no longer emits the parentheses rustc's `unused_parens` warns about (#648).
- **argument labels**: a label inside a string hole, `"{clamp_to low: 0 high: 10 value: 15}"`, is checked and erased like the same call outside the string. It used to be read as an ascription and emit a `let` rustc rejected. This reverses GRAMMAR's "a glued `k:` in a string hole is never a label" (#648).
- **bound clauses**: a second `=>` in a signature, `Describe a => Describe b => …`, is `VLT0120` naming `(Describe a, Describe b) =>`, where it emitted a parameter typed `Describe<B> => &A` (#648).

- `voltaic new` writes a `.gitignore` holding `/target` (#649).

- Beginner mistakes now carry a hint (#649): `let n = 3` says a binding is `n = 3`, `match x` with arms under it points at pattern rows, and `xs.len` read as a field says `xs.len ()`. `voltaic new` writes a `.gitignore` holding `/target`. `VLT0601` says "the receiver" where it said `self`.

- **cli**: `main` calls `run::run` once and matches on the bound outcome, instead of naming the call in two guards (#650).

- **comprehensions**: nested generators over the same borrowed local, `[(a, b) | a in xs.iter (), b in xs.iter ()]`, build and run. Every closure used to be `move`, so the outermost moved `xs` away from the inner source and from the code after the comprehension (E0505). Only the inner closures are `move` now, to carry the names drawn outside them; the outermost borrows. `par` is unchanged in what it does: its worker closure never was `move` (#657).
  Three or more generators over one borrowed local still fail: the middle closure must be `move`.



## [2.0.0] - 2026-12-08

**Voltaic 2.** The language-generation turn: the compiler now infers and generates what Voltaic 1 made the author write, and the surface contracts to match.

**Breaking:**

- Deleted keywords: `otherwise`, `until`, `when`, `guard`, `while`, `if`, `case`, `of`, `for`; the operators `>>>` and `<<<`; `deriving template`; the `instance` header for Voltaic classes and inherent blocks; the `P : T ->` arm ascription.
- `VLT0301` on the `__vlt_` prefix.
- `VLT0901` for a missing or stale sidecar under `vlt/`.
- `sig --semver` prints widened/narrowed.
- Refinements need z3.

Run `voltaic migrate` (see docs/MIGRATION.md). The rest of the surface contraction is Voltaic 3 (#289).

### Added

- **Specialised classes in the examples** (Industrial/voltaic#86, doc 103 §6.2).
  `examples/specialised.vlt` shows `class Monad m` with an `Option` instance in statement
  form, a `Result` instance in closure form, an `Iterator` instance, a `parameter`
  instance, a template copied at two constructors and a comprehension draw, with its
  golden and run expectation. The g2 seed was refreshed for it, once, from the tree that
  carries milestone 2: the previous blob refused the draw.
- **Specialised classes: a comprehension draw has its source's element type**
  (Industrial/voltaic#106, doc 103 §10.4). In a program with a higher-kinded class, `x in xs`
  with `xs` a `Vec`, `VecDeque`, set or `Option` (or a reference to one) types `x` as the
  element, through a new `Element` obligation in Lattice, so a template call on `x` is
  copied instead of refused as `VLT0130`. `.map` closures stay refused until #45.
- **Specialised classes: a unit row in a `do` is a Voltaic error** (Industrial/voltaic#89,
  doc 103 §10.4). A row before the last that certainly has no value (`println!` and the
  other printing and asserting macros, `()`, an `if` whose branches end in one) is
  `VLT0131` at the row in both lowering forms, instead of rustc's `E0277` / `E0599`
  against generated code. Unit rows stay rejected, as decided.
- **Specialised classes: templates cross files within a crate** (Industrial/voltaic#79,
  child of #60, doc 103 §6.6). A file's higher-kinded classes, their instances and its
  exported templates are published verbatim in its `.vlt.sig` as `| ` lines, and an
  `import crate::a::both` copies `a.vlt`'s template in the importing file, read fresh
  from the sibling's source, with the import of the erased name dropped. A template that
  names an unpublished item of its home file is the new `VLT0135 TemplateEscape` rather
  than a copy that could silently call the caller's item of that name. `compile_dir`'s
  cache key covers the imported text. Across crates is a follow-up.
- **Specialised classes: a `Future` instance over `.await`** (Industrial/voltaic#76,
  child of #60, doc 103 §6.7). `instance Monad Future` with `bind m f = f m.await` under
  `#[voltaic::lowering(statement)]`: a `do` that is a function's body makes it
  `async fn … -> X` (from `impl Future<Output = X>`), a template copy at `Future` is an
  `async fn` over `impl Future` parameters, and a `do` anywhere else is an `async move`
  block. `Future` is the second trait special case beside `Iterator`.
- **`voltaic migrate --headers` removes the `instance` header** (Industrial/voltaic#31,
  plan 98). Every block for a class declared in Voltaic, and every inherent block,
  becomes receiver equations, `Type::name` members and owned constants and types;
  foreign traits, `* -> *` and multi-parameter classes, `unsafe`, constrained and
  attributed blocks keep their header. The rest of the file is left byte for byte
  (docs/MIGRATION.md §1.2).
- **Adjacent equations for different receivers split** (Industrial/voltaic#31).
  `area (self Square) = …` directly above `area (self Circle) = …` used to parse as one
  two-clause function in the first impl; each now goes to its own.
- **A receiver of a primitive type**, `describe (self u8) = …` (Industrial/voltaic#31).
- **tree-sitter reads the plan 98 forms** (Industrial/voltaic#31): receiver patterns
  with type arguments or `impl`, `Type::name` signatures and equations, and the owner of
  a `const` or `type`.
- **Associated functions spelled the way they are called** (Industrial/voltaic#31,
  plan 98, owner decision Q10). A member that takes no `self` is defined as
  `Type::name args = …`, for example `Sidecar::new : Self` then
  `Sidecar::new = Sidecar { … }`. It attaches to a class or to the inherent
  impl by the same rule as a receiver equation (doc 96 §10.14).
- **Receiver forms for constants, associated types and constraints**
  (Industrial/voltaic#31, plan 98 leaves 2 and 4). `SIDES Square = 4` gives a
  class's constant, `type Item Square = f64` an associated type, and
  `const CORNERS Square : u32 = 4` an inherent constant. A receiver may carry
  lifetimes and type variables, as in `(r Reader<'a>)`. `describe (s impl
  Display) = …` is the blanket `impl<S: Display> Describe for S` (doc 96
  §10.12).
- **Effect variables on higher-order parameters** (Industrial/voltaic#28,
  plan 95 leaf 5). A parameter whose type is an arrow carries a variable,
  printed `e`, then `e2` and so on, on the parameter and in the row:
  `map_all : (u64 -> u64 ! e) -> Vec<u64> -> Vec<u64> ! e`. Each call site
  replaces it with the argument's row, including a lambda's body. This is
  analysis-only: nothing reaches the emitter. `Judgement::read` splits a
  sidecar line at the top-level ` ! `. Leaf 4 (`From` on join) moved to #45
  (doc 93 §10.15).

- **Receiver patterns** (Industrial/voltaic#31, plan 98 leaf 2). An equation
  can name its receiver's type in a parameter, `area (s Square) = s.side *
  s.side`, instead of sitting inside an `instance` block. It attaches to the
  class declared above it that requires the name, or to the type's inherent
  impl, and emits exactly what the `instance` block would. Associated
  constants and types, applied or borrowed receiver types (`VLT0104`) and
  foreign traits still need the block (doc 96 §10.9). A type that gets some
  of a class's members this way and not all of them is `VLT0310`, naming the
  missing ones (doc 96 §10.10). A class in another file attaches the same
  way once its sidecar publishes its requirements (doc 96 §10.11).

### Removed

- **`for` is deleted, and `in` is contextual; a loop over a cursor is the `for`**
  (Industrial/voltaic#32, plan 99 wave 2). `for x in e` is `mut it = e.into_iter ()`, then
  `loop` whose first statement is `Some x = it.next () else break`, with the body under
  it. The parser folds that shape into the node `for` built, dropping the `.into_iter ()`,
  so the Rust is the same `for x in e`; a cursor read anywhere else keeps the loop. 793
  uses migrated (753 in the compiler), every crate regenerates byte for byte, and the g2
  seed is refreshed through an intermediate blob (`seed/SEED.md`). `for` is `VLT0118`.
  `in` is read by its text in a comprehension's draw and in `export(in path)`. 43 → 41
  keywords.
- **`case … of` is deleted; rows on one scrutinee are the `match`** (Industrial/voltaic#32,
  plan 99 wave 2). Each arm `P -> body` is the row `| e is P = body`, a guard `P | g ->` is
  `| e is P && g =`, and `_ ->` is `| _ =`. Two or more rows that all test one scrutinee
  by pattern, the last optionally `_`, fold into the node `case` built, so they lower to a
  `match` and rustc still checks exhaustiveness. That includes ladders written as `if let …
  else` chains before: 29 of them in the compiler now emit `match`, and a statement chain
  with no `_` row needs one (one compiler site). `case … of` is `VLT0118`. A lone arm is a
  binding (`(a, b) = pair n`), and an arm's `: T` ascription is a typed binding at the top
  of the row. A bracketed `||` joined to a pattern test now keeps its brackets in the Rust.
  The g2 seed is refreshed through an intermediate blob (`seed/SEED.md`). 45 → 43 keywords.
- **`if` is deleted; the ladder is the conditional** (Industrial/voltaic#32, plan 99
  wave 2). A ladder written where a statement is, `| c =` rows with `| _ =` as the
  `else`, replaces `if … else if … else`; as a value it is indented under `x =`, as
  before. A blank line ends a ladder, so two adjacent `else`-less conditionals stay two.
  The rows fold into the node `if` produced, so the Rust is unchanged. `if` at the start
  of a statement is `VLT0118` and names the rows. An `if` in argument position has no
  replacement: bind it first. The g2 seed is refreshed (`seed/SEED.md`). 46 → 45 keywords.

- **The `instance` header, for a class declared in Voltaic and for an inherent
  block** (Industrial/voltaic#31, plan 98). Each member names its type itself:
  `area (self Square) = …`, `Square::unit = …`, `const SIDES Square : u32 = 4`,
  `type Item Square = f64`. A remaining header is `VLT0118`, and
  `voltaic migrate --headers` rewrites a tree (docs/MIGRATION.md §1.2). A foreign
  trait, a `* -> *` or multi-parameter class, `unsafe instance`, a constrained or
  `given` instance and a block with an attribute keep the header. The corpus, all
  fourteen crates included, is migrated; the generated Rust is byte-identical but
  for a comment above a header now sitting inside its `impl`, and two headers for
  one type joined into one `impl` (doc 96 §10.15).
- **`while` is no longer a keyword** (Industrial/voltaic#191, child of #32,
  plan 99 wave 2). Write a `loop` whose first statement leaves the loop:
  `while c` is `loop`, then `if !(c)` and `break`; `while e is p` is `loop`,
  then `p = e else break`. The emitter folds such a loop back into Rust's
  `while` and `while let`, so the generated Rust is unchanged: all 110 uses
  were migrated, and the refreshed g2 seed regenerates every crate
  byte-identically. The old spelling is `VLT0118`, naming the replacement.
  `Expr::While` is gone from `voltaic-ast`. A `loop` written by hand that opens
  this way now also emits as `while` / `while let`. 46 keywords remain
  (doc 97 §10.52).

- **`deriving template` is deleted** (Industrial/voltaic#31, plan 98, owner
  decision Q9). Breaking change. A class-constraint receiver,
  `describe (s impl Display) = …`, writes one blanket impl for every type
  satisfying a constraint. Forwarding to each declaration's own fields
  (`Field0`, `Fields`, `FieldNames`) has no replacement and is recorded in
  `docs/DECLINED.md`: write the impl per type. An item-position `deriving` is
  `VLT0118`, naming both. `VLT0122` is retired with the construct, and
  `examples/template.vlt` is now `tests/unreachable/template.vlt` (doc 96
  §10.13).

- **`>>>` and `<<<` are no longer operators** (Industrial/voltaic#32, plan 99
  wave 3). Forward and backward composition are written as a lambda that
  applies both functions: `f >>> g` is `\x -> g (f x)`. The retired operators
  are `VLT0118`, naming the replacement. `$` stays (owner decision on #32 Q3).
  The `>>>` token still closes three nested generics (`Vec<Vec<Vec<i32>>>`).
  No compiler source used either operator, so the generated Rust of every crate
  is unchanged; `examples/compose.vlt` now spells its compositions as lambdas
  and prints the same output (doc 97 §10.50).

- **`guard` is no longer a keyword** (Industrial/voltaic#189, child of #32,
  plan 99 wave 2). `guard e is p else …` is written `p = e else …`, the
  binding's `else` tail, which lowers to the same Rust let-else. The old
  spelling is `VLT0118`, naming the replacement; `guard` is an ordinary name
  again. All 130 uses in the compiler, the examples and the benchmarks were
  migrated, and the g2 seed regenerates every crate byte-identically from the
  migrated source. `Expr::Guard` is gone from `voltaic-ast`; the tree-sitter
  grammar's `guard_statement` and the editor highlighters followed.
  47 keywords remain (doc 97 §10.49).

### Changed

- **`GRAMMAR.md` and `DECLINED.md` regraded against the merged surface**
  (Industrial/voltaic#36, plan 104 §10.13). Rows still quoting `if`, `if e is P`, the
  `instance` header for Voltaic classes and inherent impls, `type Item = f64` in an
  instance, *"`\|` in an arm"* and a mandatory signature line now quote the ladder, a
  pattern row, receiver patterns, `type Item Square = f64`, `&& g` after a row's test
  and the optional signature. No grade moved. **Refined parameters** gained the row row
  97 never had, with a `construct_coverage` witness. The or-pattern row is re-measured
  (`\| n is 1 \| 2` is `VLT0101`), and each gap row names its owner: row 99 wave 9 (#32)
  for or-patterns, `as` and `ref`, #133 for `as`'s spelling, #284 for raw borrows.
  `DECLINED.md` gained the raw-borrow row and stopped calling macro invocation
  unreachable.
- **The README quotes no test count** (Industrial/voltaic#36, owner decision Q4). Its
  `moon run :test` line said *"884 tests across 13 crates"*, which nothing checked and
  `STATUS.md` declines as a quality measure, so it is deleted rather than gated.
  `status.rs`'s README check no longer skips that line by name: any count before the
  word `tests` now fails it, beside the example count, crate count and seed name it
  already checked.
- **`STATUS.md` corrects frozen documents, measured** (Industrial/voltaic#36, owner
  decisions Q1 and Q3). A new *Corrections to frozen documents* section carries doc
  35–40's stale *no hover, no go-to-definition*, with the language server's providers
  read from `crates/voltaic-lsp/vlt/capabilities.vlt`, so adding one changes the
  generated document. The Generations paragraph no longer says g2 is `built by: g1`.
  Doc 100 §1.2's application, plan 104 §10.10–§10.12 and register row 104 record that
  refreshing the g2 seed from the g2 tree is legal, retiring the *frozen against
  additions* claim; raw borrows moved to #284, and the or-pattern, `as` and `ref` gap
  rows stay with row 99 wave 9 (#32).
- **`voltaic sig --semver` reports *widened* and *narrowed* instead of
  *altered*** (Industrial/voltaic#33, plan 100 criterion 4). A changed
  judgement is a narrowing, and breaking, when its type text changed, its row
  gained an effect, a parameter's mode asks for more (`shared` < `unique` <
  `owned`) or its parameters changed; otherwise it is a widening, reported and
  not breaking. A script matching `altered` in the output must match the two
  new words; the exit status still means "a breaking change was found".

### Added

- **Refinements: `(name where predicate)` is checked at every call and erased**
  (Industrial/voltaic#30, plan 97 leaves 3, 5, 6 and the surface). An equation
  head may refine a parameter, `head (xs where xs.len > 0) = xs[0]`, and every
  call must establish the predicate from what is known there (branch
  conditions, early exits, `case` arms, ranges, list literals, the caller's own
  refinements). Three new codes: `VLT0801` (outside the QF_LIA-plus-`.len`
  fragment, naming the subterm), `VLT0802` (the solver could not answer, or is
  missing: never a pass) and `VLT0803` (not established, or the function used
  as a value). The generated Rust is byte-identical to the unrefined program's.
  Verdicts are cached by the query's hash (`VOLTAIC_REFINE_CACHE`, else
  `~/.cache/voltaic/refine`); `voltaic build --no-refine` skips the stage.
  `voltaic-bench` reports doc 88 §4.2's thresholds: an 83% warm-edit hit rate,
  and a cold solve at 78× transpile, recorded as a design finding (#247).
  Staged in `tests/refine/` and the UI corpus, not yet in `examples/`.

- **The refinement solver: Z3, pinned, and a timeout that is an answer**
  (Industrial/voltaic#30, plan 97 leaf 2). `voltaic_lattice::Solver` runs Z3
  4.16.0 (MIT) as a separate process speaking SMT-LIB2: `encode` writes the
  hypotheses and the negated goal over QF_LIA, and only `unsat` is
  `Verdict::Proved`. `sat` is `Refuted`; `unknown`, a timeout (Z3's `-t` plus
  a caller-side kill 1 s later) or a crash is `Unanswered`; a solver that
  cannot start is `Missing`. None of the last three is ever a pass. Found
  through `VOLTAIC_SOLVER` or `z3` on `PATH`; pinned as `pkgs.z3` in the dev
  shell and by sha in CI (`Z3_VERSION`, the `install-solver` input of
  `setup-voltaic`). Startup measured at 9.7 ms of a 10.8 ms query, so the
  cache is sufficient (`docs/COMPILER.md` §6). **The refinement fragment
  narrows to QF_LIA plus `.len`**: indexing moves to #134 (doc 86 §7.3).
  Nothing of Z3 is linked into the compiler or named by generated Rust.

- **A class's requirements are published in its `.vlt.sig`, and an instance in
  another file or crate is signed from them** (Industrial/voltaic#33, from
  #31's triage Q5). Each requirement adds a `Class.member requires <signature>`
  line; `voltaic build` and friends read the lines of every sidecar an `import`
  reaches, so `describe self = "a square"` in another file now emits the class's
  `-> &'static str` instead of an inferred `-> &str` rustc refused. Older readers
  skip the new lines. Run `voltaic fmt` to refresh existing sidecars.

- **`voltaic fmt --check` reports a stale sidecar as `VLT0901`**
  (Industrial/voltaic#168, plan 100 criterion 3). A `.vlt.sig` that disagrees
  with its source fails the check wherever it sits, and a missing one fails it
  for a file under a crate's `vlt/` directory, which is the published API;
  examples and fixtures elsewhere need none. The diagnostic names the fix,
  re-running `voltaic fmt`. The three fixture workspaces under
  `crates/voltaic-cli/tests/` with `vlt/` directories gained their sidecars.

- **Three more path constraints for refinements** (Industrial/voltaic#30,
  plan 97 leaf 4). `voltaic_lattice::hypotheses` now also learns from a `case`
  arm whose pattern is an integer literal or range (`n == 0` inside it,
  `n != 0` after skipping it, the bounds or their negation for a range), from
  an `if` with no `else` whose body ends in `return`, `break` or `continue`
  (the statements after it hold the negation), and from a `for` binder over
  `a..b` or `a..=b` (`a <= i`, `i < b`) when the body assigns neither bound.
  A guarded literal arm that is skipped still says nothing (doc 95 §10.4).

- **`VLT0301`: a name that begins with `__vlt_` is an error** (Industrial/voltaic#34,
  plan 101; owner decision on #34 Q5). The prefix is reserved for the names the
  compiler generates (`AGENTS.md`), and nothing checked it: a hand-written
  `__vlt_1` could collide with a closure parameter in the emitted Rust. Every
  identifier and label is checked before parsing, each use reported at its own
  span. The first code in doc 87 §17's `03xx` name-resolution band, pinned by
  `tests/ui/reserved_identifier.vlt`.

- **Specialised classes: an `Effect` instance in closure form** (Industrial/voltaic#78,
  child of #60, doc 103 §6.5). The new `closure, static` modifier says a bind's
  continuation must be `'static`, as id_effect's `flat_map` requires. A `do` at a concrete
  `Effect<…>` lowers to the `.flat_map(move |a| …)` chain; a name whose written type is a
  non-`'static` reference, used after the first row, is `VLT0134 ContinuationCapture`
  instead of rustc's `E0521`; and a template is not copied at a `static` instance
  (`VLT0131`), because its copy would need `Send + 'static` bounds nothing writes.

- **Specialised classes: an `Iterator` instance in closure form** (Industrial/voltaic#77,
  child of #60, doc 103 §6.4). `instance Monad Iterator` with `bind m f = m.flat_map f`
  lowers a `do` to a `.flat_map(move |a| …)` chain, and a template copied at it writes
  `m<x>` as `impl Iterator<Item = X>`. The new `closure, repeated` modifier says the
  continuation runs once per element, and under it a row whose source is a name bound
  outside the closure that runs it is the new `VLT0134 ContinuationCapture` instead of
  rustc's `E0507` (never a clone). Lattice now reads `impl Trait<Assoc = X>` as the trait
  applied to `X`, printing it back as written.
- **Specialised classes: one transformer stack, parameter over statement**
  (Industrial/voltaic#75, doc 103 §6.3). `#[voltaic::lowering(parameter, mut, Result)]`
  names a statement-form base after the access: the instance's `bind` is `f m?`, its type
  carries the element, the state and the base's other arguments, and
  `Parse<char, Input, String>` lowers to `fn(…, &mut Input) -> Result<char, String>` with
  rows `let a = next(__vlt_state)?;`. Any other stack is `VLT0131`.

- **`#[voltaic::opaque]` keeps a definition out of its `.vlt.sig`**
  (Industrial/voltaic#33, plan 100 leaf 6). The definition stays `pub` in the
  generated Rust; only its published judgement is withheld, so a Voltaic
  consumer cannot rely on its inferred type, and `--require-signatures` does
  not ask for one. The emitter consumes the attribute, which never reaches
  rustc.

- **`voltaic sig --deny <effects> <paths>`, a row bound for CI**
  (Industrial/voltaic#131, plan 95). It fails when any definition's inferred
  row holds a denied effect, and reports the file, the line, the definition and
  its row. A configuration crate can say "nothing here has `io`" this way. Any
  of the seven effects can be denied, comma-separated (`--deny io,panic`).
  A directory is walked for every `.vlt` below it. Doc 93 §10.12 lists the
  blind spots the gate inherits from the row, such as `rust` hatches and
  crates outside the IO table.

- **Specialised classes: the parameter form** (Industrial/voltaic#75, child of #60,
  doc 103 §6.3). `#[voltaic::lowering(parameter, mut)]` and `(parameter, ref)` lower a
  state or reader instance by passing the state as a parameter: every function whose
  declared return type is the instance's (`State<u32, Counter>`) gains the state as its
  last parameter (`&mut Counter`, or `&R` for `ref`) and returns the element, a `do`
  that is its body becomes `let` rows passing the state on, and a body that is a lambda
  over one name is a primitive whose parameter is the state, so `get`, `ask` and `tell`
  are the author's own functions. The instance's type is never declared or emitted, and
  nothing is cloned. A stateful value anywhere it has no state is the new
  `VLT0133 ParameterPosition`; a `parameter` attribute without `mut` or `ref` is
  `VLT0131`. Transformer stacks follow in a second PR.

- **`voltaic migrate`** (Industrial/voltaic#35, plan 103 leaf 8). Rewrites
  Voltaic 1 source as Voltaic 2 in place, file by file, and refuses any file
  whose generated Rust would change. Each file is classified `auto`, `review`
  or `manual` from its code with string literals blanked; a `manual` file is
  named with its construct and line and left untouched. `--dry-run` classifies
  and writes nothing. A `.sdx` is renamed to `.vlt`. The rewrite is the `|>`
  collapse plus the canonical form `voltaic fmt` prints; each later deletion of
  plan 99 adds its own transform. A changed inferred signature is reported for
  review rather than refused, because the Rust is already proven identical.
  `--simplify` (pass 2) is registered and answers that it is not built yet.
  `migrate` is the eleventh subcommand (doc 86 §8.8).
- **`voltaic migrate` refuses composition as `manual`** (Industrial/voltaic#35,
  after #235 deleted `>>>` and `<<<`): no lambda reproduces Voltaic 1's
  `|__vlt_1| …` lowering byte for byte, so the file is named with its line and
  left for a person (`docs/MIGRATION.md` §6.4). A `>>>` that closes nested
  generics is not counted.
- **`voltaic migrate` respells `if`** (Industrial/voltaic#35, after #274):
  a statement `if c` becomes the row `| c =`, `else if d` becomes `| d =` and
  `else` becomes `| _ =`. Two adjacent `else`-less conditionals get the blank
  line that keeps them apart; that line reaches the generated Rust, so such a
  file is refused by the identity gate. A value-position `if` is left to the
  parser's `VLT0118`.
- **`voltaic migrate` respells `for`** (Industrial/voltaic#35, after #287): `for p in e`
  becomes `mut it = e.into_iter ()` over a `loop` that opens with
  `Some p = it.next () else break`, nested cursors numbered `it1`, `it2`. The Rust
  is byte-identical against the recorded `.vrs`.
- **`voltaic migrate` respells `case`/`of` and value-position `if`**
  (Industrial/voltaic#35, after #281 and #274): `case e of` becomes pattern
  rows `| e is P =`, a guard joining with `&&` and a typed arm binding its name
  as the row's first line; `x = if c` becomes `x =` over rows two columns
  further in, a trailing comment moving after the row's `=`. Both were measured
  against the last seed that reads the old spellings (`c65532f`): the Rust is
  byte-identical. An `if` inside an argument, an `if` whose condition spans
  lines and a one-arm `case` are now `manual`, each named with its line
  (`docs/MIGRATION.md` §6.5, §6.6), instead of reaching the parser.
- **`voltaic migrate --simplify`, pass 2** (Industrial/voltaic#35, plan 103
  leaf 7): deletes each signature line whose absence leaves the generated Rust
  byte-identical, moves its `export` to the first equation, and reports how many
  were load-bearing. Over the compiler: 125 of 1,732 deletable, 93%
  load-bearing. **`--review <file>`** writes a `- [ ]` checklist of every
  construct a person still has to read (leaf 4).
- **`voltaic migrate` respells `while`** (Industrial/voltaic#35, after #253):
  `while c` becomes a `loop` whose first statement is `if !(c)` and `break`,
  and `while e is p` becomes `loop` then `p = e else break`; the emitter's fold
  writes the same Rust `while` and `while let` generation 1 recorded. A let
  chain is left for the parser to refuse.
- **`voltaic migrate` respells `otherwise`, `guard` and `until`**
  (Industrial/voltaic#35, plan 103 leaf 2): `| otherwise =` becomes `| _ =`,
  `guard e is p else` becomes `p = e else`, and `until c` becomes `while !(c)`,
  on the token stream before the parse. Such a file is gated against the `.xrs`
  or `.vrs` recorded beside it, since the compiler no longer reads it, and is
  refused without one.
- **`.sdx` prints a deprecation note** naming `voltaic migrate` from `build`
  and `check` (doc 91 §10.10). **Voltaic 2.1.0 stops reading `.sdx`.**
- **The row engine's half of discharge: `voltaic_lattice::{Discharge, Lowering}`**
  (Industrial/voltaic#28, plan 95 leaf 3). For each of `e else v`,
  `e else x -> body`, `e.must` and `~e`, it gives the row left after the form
  and the Rust lowering the form picks: `unwrap_or`, `unwrap_or_else`, a `match`,
  `unwrap`, or nothing for `~`. The choice is made from the subject's and the
  fallback's rows (doc 93 §10.13). No surface reaches it yet; row 99 wave 7
  wires the spelling.

- **The language server shows inferred signatures, and writes them**
  (Industrial/voltaic#220, child of #33, plan 100 leaf 7). `voltaic-lsp` now
  answers `textDocument/inlayHint`: every definition with no written signature
  gets its inferred judgement beside its name, the same text `voltaic sig`
  prints. And `textDocument/codeAction` offers *Write the inferred signature*
  on such a definition, inserting `name : <type>` above it and moving a leading
  `export` onto the signature line. It writes the type alone, because modes and
  rows have no written form: pasting the whole judgement emits broken Rust,
  while the type alone emits the same Rust as the unsigned definition. It is not
  offered while the type still has holes. The server now advertises nine
  capabilities; Neovim's `setup` turns the hints on (`inlay_hints = false` to
  opt out).
- **A record literal has its type** (Industrial/voltaic#216, found by #214).
  A record literal of a `data` type declared in the file — `Named { label }`,
  `Shape::Rect { w, h = 1.0 }`, `Outer { size = 1, ...base }` — has that type,
  its generic parameters instantiated afresh per literal through #207's
  constructor table, and each field's value, punned or written, meets the
  field's declared type; a spread base meets the record's type. So
  `wrap label = Named { label }` is now `String -> Named` instead of
  `?0 -> ?2`, in the plain walk and the wider one alike. An update,
  `base { size = 4 }`, has its base's type, each field read as a member of it.
  A record of a type not declared in the file keeps its hole, as before. An
  instance method's ascription now reads `Self` as the owner while the body is
  walked, which is what kept `examples/receiver.vlt`'s
  `start : u32 -> Self` / `start n = Counter { … }` from becoming a false
  `VLT1004`. `generate.vlt`'s receiver- and row-raising pass moved to its own
  `raise.vlt`, unchanged, to keep the generated `generate.rs` under the
  1,500-line cap.
- **Lattice takes tuples apart** (Industrial/voltaic#200, follow-up of #139).
  `p.N` on a tuple is its N-th element, so `first n = (pair n).0` with
  `pair : u32 -> (u32, bool)` is now `u32 -> u32` instead of `u32 -> ?8` and
  `VLT0128`; through a reference it is the element itself, as Rust auto-derefs
  a field. A tuple pattern binds each name to its element — `(a, b) = pair n`,
  `case p of (a, _) -> …`, nested patterns and `whole@(a, _)` — and a pattern
  matched through a reference binds a reference to the element, as match
  ergonomics does. Three cases keep
  their holes on purpose: an index past the end (rustc reports it, Lattice adds
  no check), a pattern with `..` in it, and a pattern against a name Lattice
  cannot see through (`Span`), which is still no mismatch, as #139 ruled.
  Patterns are typed wherever Lattice binds them, which today is the wider walk
  a higher-kinded class switches on; the plain walk binds no locals yet. Lambda
  tuple parameters (`\(a, b) -> …`) do not parse, so they are not covered. No
  sidecar outside `voltaic-lattice` changed, and the seed still agrees with the
  tree byte for byte. `crates/voltaic-lattice/tests/tuples.rs` and
  `crates/voltaic-cli/tests/run/tuple_access.vlt` are the tests.

- **A definition may be named after a Rust keyword, and `struct`, `enum`,
  `trait` and `await` are no longer Voltaic keywords** (Industrial/voltaic#183,
  child of #32, plan 99 wave 4). The emitter now writes a raw identifier
  (`r#match`) at every name it emits, not only binders, reads, members and
  paths: functions and their parameters, fields, constructors, types, classes
  and their members, methods, constants, modules, lambda parameters and loop
  binders. A function named `ref` or a field named `box` used to emit Rust
  that rustc rejected. With nothing left for them to shield, the four
  shield-only keywords were culled: 52 → **48**. `x.await` is now a member
  named `await` (Voltaic's await is `<-`). Proof:
  `crates/voltaic-cli/tests/run/keyword_definitions.vlt`; doc 97 §10.48. The
  seed is unchanged and still agrees with the tree byte for byte.

- **An unsigned instance member now takes its signature from the class's
  requirement, in the driver; the parser's `class_heads` is gone**
  (Industrial/voltaic#187, child of #31, plan 98 leaf 5's same-file half).
  `ClassDecl` keeps each signed member's head as written (`SignatureHead`
  moved into `voltaic-ast`), `voltaic_lattice::Requirement` carries it, and
  `voltaic_driver::settle_members` lends it to the unsigned members of a
  later `instance` of that class, through `voltaic_parser::sign_member`.
  `analyse_at` runs it first; `voltaic sig` and `voltaic lean` call it too.
  The generated Rust is byte-identical: `across_the_turn` agrees with the g2
  seed on every crate and example, and fails if the lending is switched off.
  A class in another file still lends nothing until requirements are
  published in `.vlt.sig` (#33). Doc 96 §10.8 and register row 98 record it.

- **The cross-file instance trap is measured, and the docs that described it
  are corrected** (Industrial/voltaic#185, child of #31). An `instance Shape
  Square` with no `class Shape` in its file no longer fails with a `VLT0101`
  cascade: since doc 97 §10.44 an unsigned member falls through to
  `unsigned_equations`, under the tree's compiler and the g2 seed alike, and is
  inferred without the class — `VLT0128` where the body does not settle its
  type, rustc's signature mismatch where it settles a different one.
  `crates/voltaic-parser/tests/cross_file_instance.rs` pins it beside the
  same-file control. AGENTS.md's gotcha, the two `www` language pages, doc 96
  §10 (new §10.5–§10.7) and register row 98 now say so, and also record that
  leaf 3 is a predicate with no caller, leaf 6 is done in meaning
  (`class Debug => Tally`), and §6's question is answered: `examples/template.vlt`
  uses `FieldNames` and `Fields`, so it moves to `tests/unreachable/`.

- **Every construct `docs/GRAMMAR.md` grades reachable is now exampled**
  (Industrial/voltaic#181, child of #32, plan 99 criterion 7).
  `construct_coverage.rs`'s `ALLOW` list is empty and `ALLOW_AT_MERGE` is 0.
  The five rows it skipped now have running examples in the files the grammar
  cites: a unit struct (`data Marker = Marker`) in `examples/data.vlt`, a raw
  pointer read in an `unsafe` block in `examples/reachability.vlt`, and
  `impl Trait` (argument and return), `dyn Trait` and a `move` closure in
  `examples/generic.vlt`. The `move` row's citation moves from
  `examples/async.vlt`, which never contained one, to `generic.vlt`'s `adder`,
  and its witness now requires `move` followed by a lambda. All of it is
  surface the current g2 seed already parses; no seed refresh.

- **Plan 99's keyword cull and `r#` escaping are recorded**
  (Industrial/voltaic#179, child of #32). Doc 97 gains §10.46 (55 → 52
  keywords, 2dbd1af, and why `struct`/`enum`/`trait`/`await` stay) and §10.47
  (`rust_word` at the binder and the read, 5ebe420; members and paths since
  11a8832; definition sites still verbatim). Register row 99 records both, doc
  97's `Status:` now reads `in-progress` as the register does, and
  `keyword_usage.rs`'s header no longer says Voltaic has no raw-identifier
  escaping.

- **`README.md`'s example count, crate count and seed name are gated**
  (Industrial/voltaic#175, child of #36, plan 104). `status.rs` gained
  `the_readme_quotes_the_tree`, which checks every "N programs" against
  `examples/*.vlt`, every "N crates" against `crates/`, that the Layout table
  names every crate, and that every `seed/*.wasm` the README names exists. The
  README said 37 programs (58), thirteen crates (15), and `seed/voltaic1.wasm`
  (`seed/voltaic-g2.wasm`), and its Layout table lacked `voltaic-lattice` and
  `voltaic-lean`; all fixed. The test-count line is excluded by name until #36's
  Q4 decides whether it is deleted or gated.

- **`voltaic sig --json`** (Industrial/voltaic#173, plan 100 leaf 3). Prints
  one JSON document, `"format": "voltaic-sig/1"`, listing per file and per
  definition its `name`, inferred `type`, `row` (effects, one string each) and
  `modes` (`{parameter, mode}`). Contradictions still go to stderr and fail the
  command; `--json` is refused beside `--why`, `--verify`, `--emit`, `--semver`
  and `--require-signatures`. The shape is documented in doc 98 §10.10 for
  Industrial/voltaic#38 to adopt or supersede.

- **A consumer builds from an upstream sidecar alone, and the compiler crates
  are gated by `--require-signatures`** (Industrial/voltaic#169, plan 100 §3
  demonstration 3 and leaf 5). `cross_crate.rs` deletes the upstream `.vlt`
  after `voltaic fmt` and still sees `p.depth()`; `require_signatures.rs` runs
  `voltaic sig --require-signatures` over every crate in `seed/GENERATION`
  (132 files, none unsigned) beside a positive control that must be refused.

- **`VLT1004` names its fix and states the inferred signature**
  (Industrial/voltaic#166, plan 101 leaf 6, begun). When the conflict comes
  from an ascription, the help names both edits that would remove it, with the
  types filled in: change the written type, or change the expression it pins.
  A new note line, `` `wrong`'s inferred signature is `bool` ``, states the
  judgement the author did not write. `voltaic_diag::Diagnostic` gains a
  `notes : Vec<String>` field for it (a struct literal must now set it), printed
  as `= …` lines before the help, folded into miette's help in the graphical
  renderer and appended to the message by the language server.

- **Path constraints for refinements** (Industrial/voltaic#164, plan 97 leaf 4).
  `voltaic_lattice::hypotheses` returns the fragment predicates that hold at a
  program point: an `if` condition in its branch and its negation in the
  `else`, a `case` or ladder guard in its arm with the failure of the guards
  above it, a `while` condition in its body. The rules are one-sided: a
  condition outside the fragment contributes nothing, and anything that may
  rebind or change a name drops what was known about it. Engine only: there is
  no `where` surface or solver yet, and no program changes meaning.

- **`unsafe class`, `unsafe instance` and `extern "C"` exports**
  (Industrial/voltaic#44). `unsafe class Plain` emits `unsafe trait Plain` and
  `unsafe instance Plain Rgb` emits `unsafe impl Plain for Rgb`; `export` goes
  first, as for any class. A signature takes `extern "C"` (any ABI string)
  after `const`, `async` and `unsafe`, so `callme : extern "C" i32 -> i32`
  emits `extern "C" fn callme(…)`, which is the FFI export direction plan 45
  left out. Three `UNREACHABLE` rows of `docs/GRAMMAR.md` become `SUGARED`,
  with `examples/unsafe_class.vlt` and `examples/extern_export.vlt` running
  them, and `docs/STATUS.md`'s gap table drops from eight to five. Until now
  all three needed a `rust` block. `as` casts are the one gap of #44's title
  left: their spelling is asked in #133.

- **`io` is inferred for std's IO paths** (Industrial/voltaic#19). A closed,
  type-free table beside the printing macros, keyed on path text: `std::fs`,
  `std::net`, `std::process::Command`, `std::env`'s readers and writers,
  `std::io::{stdin, stdout, stderr}`, `SystemTime::now` / `Instant::now`,
  `std::thread::sleep`, and their `tokio` counterparts. A full path, or one
  reached through an `import` (renames and brace lists included), now puts
  `io` in the row, and callers inherit it: `reads = std::fs::read_to_string …`
  was `reads : String` and is `reads : String ! io`. Sixteen rows in ten of the
  compiler's own sidecars gained `io`. The blind spots — `rust """ … """`
  hatches, verbatim macro bodies, methods on an IO value received from
  elsewhere, glob imports, crates outside the table — are listed in
  `docs/93 - 95 - Effect Rows.md` §10.9. The row bound the same issue asks
  for is #131.

- **Compound bitwise assignment: `^=`, `&=`, `|=`, `<<=`, `>>=`**
  (Industrial/voltaic#20). Rust's five, beside the five arithmetic forms.
  `b ^= 1` was `VLT0102`, and the `b := b ^ 1` it forced trips clippy's
  `assign_op_pattern` on the emitted Rust. `|=` does not clash with a guard,
  whose `|` is followed by its condition and never by `=`. `examples/control.vlt`
  runs all five; tree-sitter and `docs/GRAMMAR.md` follow.

- **Two more specialised-class bench pairs, and the flat-`?` machine-code
  claim gated** (Industrial/voltaic#84). `benchmarks/pairs/specialised_option`
  specialises `specialised_try`'s template at `Option` in statement form, and
  `benchmarks/pairs/specialised_closure` is a `closure` instance over a user
  type, `data Parser`; both compile to the same optimised IR as their
  hand-written helper, as every pair must. New in `crates/voltaic-bench`:
  `function_asm`, the optimised machine code of one function with directives,
  comments and local label numbers dropped, and
  `the_specialised_copies_are_flat_machine_code`, which asserts that a pair
  with a flat twin under `benchmarks/flat/` compiles to that twin's machine
  code. `specialised_try` (the 47 lines doc 103 §10.2 measured once by hand)
  and `specialised_closure` are gated. `specialised_option` is not, because
  it is not identical: against `?` written flat, one `test` instruction has
  its two registers in the other order. `the_machine_code_comparison_can_fail`
  checks the comparison against the `unequal` pair. `vlt-fmt.sh` excludes the
  closure pair for #18, like the driver fixture it is modelled on. No compiler
  code changes.

- **A code-size report for specialised copies, `docs/COPY_SIZE.md`**
  (Industrial/voltaic#83). Generated by `crates/voltaic-cli/tests/copy_size.rs`
  from every run and law fixture that declares a template: how many copies each
  template produces, and each copy's lines and bytes in the generated Rust
  beside the template's own `.vlt` lines. Over today's corpus 34 templates, 160
  lines of Voltaic, produce 39 copies, 190 lines of Rust (1.2×). It is
  informational: no size threshold is gated, but the document is compared byte
  for byte as `docs/STATUS.md` is, so a change that grows or multiplies the
  copies reaches review as a diff to the table. Machine code is not measured;
  `benchmarks/pairs/specialised_try` already gates the optimised IR. No
  compiler code changes.

- **`voltaic lean`: a Lean 4 model of the pure fragment of a `.vlt` file**
  (Industrial/voltaic#65). A new crate, `voltaic-lean`, prints the model from the
  parser's syntax tree, so a theorem about it is a theorem about the source for
  every input, checked by Lean before any Rust exists. Records become structures,
  variants become inductive types, and functions and plain instance members
  become definitions. Machine integers are bounded: arithmetic that can overflow
  returns `Voltaic.Run`, so a function that can panic says so in its return type
  and one that cannot does not. Every declaration left out is reported with its
  reason. `voltaic lean --prelude` prints the one Lean file a model imports; it
  needs core Lean only, no Mathlib.

  Over the compiler's own 1,601 declarations it models 153 (9.6%), and Lean
  accepts the model of all 129 files. Sixty percent of what is left out is a
  type defined in another file; `docs/LEAN.md` has the breakdown and the
  fragment. `moon run :lean-check` runs Lean over the golden models and the
  proofs about them. The devenv shell pins Lean 4, and `:lean-check` is in the
  push gate and in CI.

- **A Lean proof that a source map survives being written and read back**
  (Industrial/voltaic#67). `crates/voltaic-diag/proofs/` models `render_map` and
  `parse_map` by hand and proves `parse_map (render_map m) = Ok m` for every
  well-formed map, with one counterexample per precondition. No compiler code
  changes. The proof found that a source path ending in `\r` reads back with no
  error and a different path, and that a blank line inside a map is skipped but
  still counted; neither is fixed here. `moon run :lean-check` now checks every
  `crates/*/proofs/*.lean`.

- **`voltaic build --verifiable`: a second lowering an outside verifier can
  read** (Industrial/voltaic#66). Opt-in; the default output is unchanged. Under
  the flag a function-level `?` is written as the `match` it means, for `Option`
  and for `Result`, and an iterator chain of `filter` and `map` collected into a
  `Vec` is written as a `for` that pushes. A `?` inside a closure, and a chain
  whose closure cannot be inlined, are left alone. On
  `SourceMap::synthetic_lines` the Aeneas verifier goes from five unmodelled
  functions and Lean that does not compile to none and Lean that does; on
  `SourceMap::origin` from three to one. The run corpus is built both ways and
  must print the same. `docs/LEAN.md` has the table and what is left alone.

- **A template with two higher-kinded constructor variables is specialised**
  (Industrial/voltaic#91). `zipped : Monad m, Monad n => m<a> -> n<b> -> …` was
  refused; it is now copied once per pair of constructors it is called at, named
  for both in the order its bounds name them (`__vlt_zipped_option_result`), and
  each `do`, member and template call inside a copy resolves at its own
  constructor. Lattice records one constructor per variable at each call site.
  A pair whose two instances would share an argument name — `Result` for both,
  giving the two error types one `E` — is `VLT0129`, since milestone 1 renames
  neither. Programs with no higher-kinded class are unchanged.

- **A template called in a comprehension, a section, a `where` function or the
  function `over` applies is specialised** (Industrial/voltaic#87). Lattice did
  not walk these, so such a call had no site and was `VLT0130` even when a
  captured value or a typed parameter fixed its constructor. It now walks them:
  a comprehension's draws are bound, a section's operand is typed, a `where`
  function is typed from its own signature, and the lambda `over` applies takes
  the selected field's type, so a template `t` in `over (.held) (\x -> t x x) s`
  resolves from the field alone. A call fixed only by an iterator's element type —
  `.map (\x -> both x x)` or `[ both x x | x in xs ]` — is still `VLT0130`, and
  is Industrial/voltaic#106. Programs with no higher-kinded class are unchanged.

- **An explicit `bind m f` is lowered under a `statement` instance**
  (Industrial/voltaic#80). It was `VLT0131`, lowered only through a `closure`
  instance. It is now `f(m?)`, the instance's own `bind m f = f m?`: written
  bare at the tail of a function whose declared return is the constructor, and
  inside a `try` block anywhere else, as a `do` is. A lambda `f` binds its
  parameter instead, `let n = m?;` then its body, since rustc cannot infer a
  closure's parameter from the call. A `bind` given anything but two arguments
  is still `VLT0131`. Programs with no higher-kinded class are unchanged.

- **The monad laws are tested per instance, over the specialised copies**
  (Industrial/voltaic#82). `crates/voltaic-cli/tests/laws.rs` compiles each
  fixture under `crates/voltaic-cli/tests/laws/` with rustc and runs it: one
  instance each, `Option` and `Result e` in `statement` and `closure` form, and
  each side of left identity, right identity and associativity written as a
  template, so what runs is the copy the specialiser wrote. Every sample must
  print equal sides under the default and `--verifiable` lowerings, every law
  must be sampled on a success and a short circuit, and the Rust must hold a
  `__vlt_` copy of every side and none of the templates. No compiler code
  changes.

- **`@` mode ascription: `a@clone`, `a@shared`, `a@unique`, `a@owned`**
  (Industrial/voltaic#29, plan 96 leaf 5, doc 86 §6.5). A mode name glued to
  an operand with `@` ascribes that mode at the use. `a@clone` emits
  `a.clone()` and is the only way a clone reaches the generated Rust.
  `a@shared` emits `&a` and `a@unique` emits `&mut a`, and Lattice types them
  as `&T` and `&mut T`. `a@unique` is a `unique` demand on `a`'s root binding.
  `a@owned` emits `a` and pins it by value. The four names are contextual, not
  keywords: a spaced `x @ p` is still the binding pattern and a bare `@name` is
  still `self.name`. `voltaic fmt` keeps the glued form.

- **An inferred signature names `'__vlt_a` where Rust's elision fails**
  (Industrial/voltaic#29, plan 96 leaf 4, doc 86 §6.3). When a definition
  with no written signature infers a borrowed return, and its inputs do not
  give exactly one lifetime with no `&self` / `&mut self`, the emitted
  signature now carries `<'__vlt_a>`. The lifetime goes on the return and on
  each borrowed input that the escape walk says reaches it, or on every
  borrowed input when the walk cannot say. Before this, such a definition got
  `fn longer(a: &str, b: &str) -> &str`, which rustc refused as `E0106`.
  Lattice still infers no lifetimes, and rustc's borrow checker still decides.

- **`VLT0601`: a written mode below what the body needs is an error**
  (Industrial/voltaic#29, plan 96 leaf 5). A signature that writes `&self`, or
  a parameter of type `&T`, is a pin. When the body writes through it, or calls
  a member that needs `&mut self`, no mode assignment satisfies both. Voltaic
  now says so and names the pin and the use, where it used to emit Rust that
  rustc rejected as `E0594`/`E0596`. It never copies a value to make a pin
  hold. `VLT0601` opens the `06xx` mode band. Only a `unique` demand fires it:
  an `owned` demand comes from escape analysis, which is conservative by design
  (plan 96 leaf 3), so it would refuse correct programs.

### Changed

- **Diagnostic codes `VLT0300`–`VLT0999` are open, as doc 87 §17's named
  bands** (Industrial/voltaic#34, plan 101 leaf 1). The shipped codes keep their
  numbers (owner decision on #34 Q1): no existing code changes. New codes for
  name resolution (`03xx`), type inference (`04xx`), ambiguity and visibility
  (`05xx`), modes (`06xx`), effect rows (`07xx`), refinements (`08xx`) and the
  sidecar (`09xx`) now pass `code.vlt`'s range test; `02xx` stays unassigned.

- **The language server's *Write the inferred signature* action now writes
  exactly what `voltaic sig --require-signatures` suggests, and works on
  methods** (Industrial/voltaic#226, follow-up of #220 and #222). The action
  calls `voltaic_lattice::signature_of`, the function the command uses, instead
  of formatting the type itself, so the editor and the command cannot suggest
  different lines. It is now offered on instance members too, with the receiver
  spelled from its inferred mode (`depth : &self -> f64`), and the line it
  inserts keeps the member's indentation so the equation stays in its block.
  Methods also get the inferred-judgement inlay hint. A protocol test compares
  the action's text with the command's committed output for the same fixture,
  and checks that writing every suggestion in emits byte-identical Rust.
- **Plan 103's document is reconciled with what shipped**
  (Industrial/voltaic#177, child of #35). Its header now reads `in-progress`,
  as the register does; a new §10.15 records leaf 6 — all fourteen crates moved
  to generation 2 in `321270c` … `eae08fc` — and the five defects that move found
  while the identity gate stayed green, which until now were recorded only in
  commit messages; §10.4 no longer says the identity gate is unbuilt, and notes
  that `docs/MIGRATION.md` §1 documents a `voltaic migrate` command that does not
  exist yet. Doc 89's row 103 cites §10.15 instead of §10.14.

- **`docs/MIGRATION.md` §7 no longer describes refinements as shipped**
  (Industrial/voltaic#164). `voltaic check --no-refine` and `VLT0802` were
  written as if they existed; neither does yet, and the section now says they
  are planned.

- **`voltaic fmt` prints one layout for signatures, one-expression bodies and
  guard rows** (Industrial/voltaic#119, the owner's decisions F1, F2 and F3
  from #21). A signature line is normalised instead of copied: its tokens keep
  their spelling and are joined by single spaces, with one space each side of
  the name's `:`, every `->` and every `=>` (`f : u32->u32` prints
  `f : u32 -> u32`). A `:` inside `given <…>` or a `where` keeps its spacing. A
  function body of one expression sits on the `=` line wherever the author
  broke it; a body of several statements, or of one statement form such as
  `if`, a binding or a loop, stays indented. A guard list keeps each body on
  its row and aligns the rows' `=` signs to one column (`| _     = 0`); a block
  body stays indented. The parser reads both layouts as the same program: a
  lone indented expression in a guard row is that expression, and a trailing
  comment on a lone indented body moves to the `=` line. The formatter also
  stops dropping a trailing comment on a function's `=` line. Ladders
  (`x =` then `| c = e` rows) and type text outside signatures are unchanged:
  both wait on the owner's confirmation. The repository's `.vlt` is
  reformatted, and every ported crate regenerates to byte-identical Rust.
  Every downstream `fmt --check` gate goes red until the consumer runs
  `voltaic fmt`.

- **`voltaic fmt` prints one layout for single-constructor `data`, `union`
  headers and imports** (Industrial/voltaic#121, the owner's decisions D1, D2
  and D5 from #21). A single constructor named after its type is always
  headless, `data Point {`, even when the source broke the line before
  `= Point`; a constructor row that carries a comment keeps its own line,
  because a headless line has nowhere to put it. A `union` is headless the same
  way, `union Bits {`. A run of imports becomes one brace group per module
  path, sorted: `import std::fmt::Display` and `import std::fmt::Write` print
  as `import std::fmt::{Display, Write}`. Only imports with the same visibility
  and no `as` alias merge; an import with an attribute, a nested brace group or
  an inner `as` stays on its own line. A comment attached to an
  import travels with it into its group, comments and blank lines above the
  run stay on top, and blank lines inside a run are dropped. The repository's
  `.vlt` is reformatted. The generated Rust differs only in its `use` lines,
  which merge and reorder the same paths, and in the blank lines that keep
  source-map lines aligned. Every downstream `fmt --check` gate goes red until
  the consumer runs `voltaic fmt`. D6 (blank lines between items) is not in
  this change; it waits on a question to the owner.

- **`voltaic fmt` prints a final compound argument with `$`, and a method
  call receiver first** (Industrial/voltaic#122, the owner's decisions F5 and
  E4 from #21). `g (h x)` is printed `g $ h x`, and `.len xs` is `xs.len ()`,
  `.insert k v m` is `m.insert k v`. Both rewrite the tree rather than the
  whitespace, so each is applied only where the Rust stays the same. `$` is
  used for a call's **only** argument, where nothing binds tighter: `a + g (h
  x)`, the last of several arguments (`add 1 (h x)`), a list's first element,
  an operand of a condition that holds a pattern test, a pipeline and an
  argument holding a `_` hole all keep their brackets. A method call stays in
  head position where its receiver is not written or is supplied later: a
  pipeline stage (`|> .insert k`), a section (`(.trim _)`), `over`'s function,
  a method call that is itself called (`(.insert k) m`, `.insert k $ m`), an
  operand of `>>>` or `<<<`, and a receiver that is a number, `()` or `..`.
  `crates/voltaic-fmt/tests/tree_rewrites.rs` holds a fixture pair for each
  rewrite and for each of those positions, each checked to emit the same Rust.
  The `closure` lowering of a higher-kinded instance now also reads its bind
  receiver first, `bind m f = m.method f`, which is what the formatter makes of
  `.method f m`; both spellings are accepted. The repository's `.vlt` is
  reformatted, and every ported crate regenerates to byte-identical Rust.
  Every downstream `fmt --check` gate goes red until the consumer runs
  `voltaic fmt`.

- **`voltaic fmt` prints one layout for comprehensions, ranges, `else`-`if`,
  `case` arms and trailing comments** (Industrial/voltaic#120, the owner's
  decisions E5, E6, C1, C2 and C4 from #21). A comprehension's brackets are
  tight, `[x * 2 | x in xs]`. A range is tight, `0..10` and `0..=n`, except
  before a right operand that starts with `.`: `0 .. .len xs` keeps its spaces,
  because `0...len xs` lexes as `...`. An `else` holding only an `if` is printed
  nested and never folded to `else if`. A one-expression `case` arm is always
  indented under its `->`. The trailing comments of one block, one `where` list
  or one `case`'s arms share a column, two spaces past the longest code line
  that carries one. To make the indented arm the same program as the inline
  one, the parser now reads an indented arm body of one plain expression or
  assignment as that expression, and moves a trailing comment written on it
  to the arm. Generated Rust is unchanged except where a source already wrote
  an assignment arm indented: `_ =>` then `{ x = y; }` is now `x = y,`. The
  repository's `.vlt` is reformatted, and the g2 seed is refreshed so that it
  and the tree emit the same Rust for those arms. Every downstream `fmt --check` gate goes
  red until the consumer runs `voltaic fmt`. E3 (record patterns) is not in
  this change; it waits on a question to the owner.

- **Statement form reaches every clause of a multi-clause function**
  (Industrial/voltaic#92). A `statement` instance's `do` at a function's tail
  was written as `let p = e?;` statements only when the function had a single
  clause with irrefutable patterns; at the tail of any clause of a multi-clause
  function it fell back to a `try` block, an immediately invoked closure. Each
  clause's tail `do` is now spliced into that clause's `match` arm as `?`
  statements, in ordinary functions and in a template's copies alike. A guarded
  clause's rows still use a `try` block. The program means the same either way;
  programs with no higher-kinded class are unchanged.

### Fixed

- **A higher-kinded instance's members are signed at the instance's type**
  (Industrial/voltaic#282, doc 103). `settle_members` lent `instance Monad Option`'s
  `pure` the class's `A -> M<A>`, with `M` an open generic, so `voltaic sig` printed
  `bind : M<A> -> …` for every instance. It now substitutes the constructor the way a
  template's copy is spelled: `Option<A>`, `Result<A, E>`, `impl Iterator<Item = A>`;
  a `parameter` instance at its element (its type is never a Rust value, §6.3) and a
  stacked one at its base. Generated Rust is unchanged, since these instances are
  erased. `inferred.rs` now compares `pure` and `bind`; only the template `both` stays
  exempt (§2.3).
- **Effect rows see inside loops, `case`, comprehensions, bindings and
  conditions** (Industrial/voltaic#238, plan 95 leaf 2). `expr_row_with` had no
  arm for `for`, `while`, `loop`, `case`, guard ladders, comprehensions,
  bindings, tuples, lists, records, string interpolation, unary operators, user
  operators or `over`, and the `if` arm skipped its condition. All of them fell
  through to an empty row, so IO inside a loop body passed
  `voltaic sig --deny io` unseen. 81 sidecars gained effects and none lost one.
  A loop catches its own `break` and `continue`. A `case` scrutinee, a pattern
  condition and a binding consume a `Result` or `Option` as a value, so they
  discharge `fail` and `none` the way `try` and `catch` already did. A lambda's
  body stays out of the enclosing row (doc 93 §10.14).

- **`voltaic sig --require-signatures` suggests a signature that builds**
  (Industrial/voltaic#222, found by #220). The `write  name : …` line printed
  the full judgement, `τ ! ε @ μ`. There is no surface for a written mode or
  row, so pasting it emitted `@ N OWNED` into the Rust signature. It now
  prints the type alone, and a method's receiver is spelled the way it is
  borrowed (`&self -> f64`, not `Point -> f64`, which would emit
  `self: Point`). The type comes from `voltaic_lattice::signature_of`, which
  the language server's write-signature action can share. A type that still
  has a hole (`?N`) gets no suggestion, and the refusal explains why.
  `require_signatures.rs` pastes each suggested line into
  `tests/require_signatures/suggested.vlt`, then checks that the result passes
  `voltaic check` and the demand and emits byte-identical `.vrs`. How a
  written `@ mode` should behave is still #29 Q3.

- **Every committed `.vlt.sig` is gated, not only the compiler crates'**
  (Industrial/voltaic#218). `sidecars_current.rs` walked only the
  `seed/GENERATION` crates' `vlt/`, so the five fixture sidecars under
  `crates/*/tests/` had no currency check, and
  `crates/voltaic-lattice/tests/kinds/field_escape_rejected.vlt.sig` had sat
  stale since #109's parenthesised arrow (`A -> M<B> -> M<B>` for
  `(A -> M<B>) -> M<B>`) — rewritten by every `voltaic sig --emit` over the tree
  and reverted by hand. It is regenerated, and the gate now walks the whole
  repository for `*.vlt.sig`, reports a sidecar with no `.vlt` beside it, and
  runs the binary cargo built for the test instead of skipping when
  `target/debug/voltaic` is absent. The other 137 committed sidecars already
  agreed with their source. The user-facing half, `fmt --check` reporting a
  stale sidecar as `VLT0901`, stays #168's.

- **Mode inference walks every field of a record literal** (Industrial/voltaic#214,
  found by #212). A punned field (`Named { label }`) was skipped, because the
  walk read a field only when it had a written value, so the punned variable
  demanded nothing and `voltaic sig` published `label shared` where the written
  form `{ label = label }` published `label owned`. A pun now demands what its
  written form does. Separately, `collect_calls` had no record-literal arm, so a
  `&mut self` call inside a field (`Pair { left = self.bump (), … }`) never
  raised the caller's receiver: the member was emitted with `&self` and rustc
  rejected it as E0596. Both walks now cover the record literal, as they already
  covered a tuple. 34 sidecars change on 68 definitions, and every change raises
  a parameter that the body puns into a record from `shared` to `owned`. No
  receiver mode changed, no mode went down, and nothing else in a signature
  changed. The compiler's generated Rust is
  byte-identical (`across_the_turn`). `crates/voltaic-cli/tests/run/record_field_receiver.vlt`
  runs the receiver case, and `voltaic-lattice`'s `modes.rs` pins both halves.
- **Arithmetic on a primitive number reads a reference operand through, and a
  payload matched through a reference is bound by reference**
  (Industrial/voltaic#212, found by #207). Lattice's arithmetic rule unified
  both operands of `+ - * / %` and gave the expression the left operand's type,
  so `2.0 * x` with `x : &f64` was `&f64`, where rustc's `T op &T`,
  `&T op T` and `&T op &T` impls give `f64`. For the primitive numbers
  (`i8`…`i128`, `isize`, `u8`…`u128`, `usize`, `f32`, `f64`) an operand that is
  a single reference is now read through and the result is the owned number,
  through a new `Obligation::Arithmetic`. When either operand is still a hole
  it waits, and if it is still a hole once nothing else moves, the old rule
  applies, so an operand that later turns out to be `&f64` is not first forced
  to `f64`. Any other type keeps the old rule, and two fully known operands
  with no reference to a number are still a plain unification at generation
  time. With that in place a constructor payload matched through a single
  reference binds as `&T`, as match ergonomics does, which #207 had to leave a
  hole: `area s = case pick s of Circle r -> 3.0 * r * r …` is now
  `&Shape -> f64`, and `examples/juxtaposed.vlt`'s written `area` still agrees
  with what is inferred. No sidecar lost information or weakened a mode (two
  renumber a hole); the compiler's generated Rust is byte-identical
  (`across_the_turn`). `crates/voltaic-cli/tests/run/borrowed_arithmetic.vlt`
  runs the case and `voltaic-lattice`'s `locals.rs` pins each form.

- **A type flows out of a guarded clause's pattern row and a constructor
  pattern's payload** (Industrial/voltaic#207, follow-up of #204). A guarded
  clause's row `| pair n is (m, true) = m` walked its condition but bound
  nothing, and every constructor pattern (`if make n is Circle r`,
  `case parsed n of Err e -> e`) gave its payload a fresh hole, in both walks.
  A pattern row now binds its pattern for the row's body, as `if … is` and a
  guard ladder already did. A constructor of a `data` type declared in the
  file, and `Some`/`Ok`/`Err` where the file declares no constructor of that
  name, bind each positional payload to its field type, through a new deferred
  `Obligation::Payload` that fires only once the scrutinee resolves to that
  type (`Option<T>`/`Result<T, E>` for the prelude ones). A scrutinee nothing
  has typed stays untyped, so #93's rule that only a file declaring a
  higher-kinded class types `Some`/`None`/`Ok`/`Err` *expressions* is
  unchanged. A payload matched through a reference stays a hole: binding it as
  `&f64` is what rustc does, but Lattice's arithmetic rule would then give
  `3.0 * r` the type `&f64` (`examples/juxtaposed.vlt`'s `area`). No sidecar
  lost information or weakened a mode (three renumber a hole); the compiler's
  generated Rust is byte-identical (`across_the_turn`).
  `crates/voltaic-cli/tests/run/plain_patterns.vlt` runs the case and
  `voltaic-lattice`'s `locals.rs` pins each form.

- **A type flows through a `where` binding, an `if … is` pattern and a lambda
  body in every file** (Industrial/voltaic#204, follow-up of #202). #202 left
  these three binding sites to the wider walk, so outside a file declaring a
  higher-kinded class `whered name = held where held = keep name` inferred
  `?6 -> ?8`, `if pair n is (m, true)` gave `m` a fresh hole, and a lambda's
  body was not walked at all. The plain walk now binds a `where` clause's
  bindings for the body, binds an `if` condition's pattern to the tested value
  inside the `then` block (walking the condition as the wider walk does), and
  walks a lambda's body with its parameters bound. A lambda itself is still a
  fresh hole, as in the wider walk. No sidecar lost information or weakened a
  mode (two renumber a hole); the compiler's generated Rust is byte-identical
  (`across_the_turn`). `crates/voltaic-cli/tests/run/plain_sites.vlt` runs the
  case and `voltaic-lattice`'s `locals.rs` pins each form.

- **A type flows through a plain binding and a `case` in every file**
  (Industrial/voltaic#202, found by #198 and #200). Lattice bound locals and
  walked `case` only in its wider walk, which runs in files declaring a
  higher-kinded class; everywhere else `moved name = held = name; keep held`
  inferred `?6 -> usize` and the build refused it with "cannot infer a
  signature", and a `case` was a fresh hole.
  The plain walk now binds a binding's pattern to its value's type (with the
  same binder the wider walk uses) and walks `case`: the scrutinee, each arm's
  pattern and guard, and each arm unified with the result. Walking binding
  values exposed a `given <…>` signature being read as rigid names (a false
  `VLT1004` on `examples/binder.vlt`'s `n : u64 = widen 5u32`), so a `given`
  clause's type parameters are now a scheme instantiated per use, like a
  `=>`-generic's. No compiler sidecar lost information (three renumber a hole);
  the compiler's generated Rust is byte-identical (`across_the_turn`).
  `crates/voltaic-cli/tests/run/plain_locals.vlt` runs the case and
  `voltaic-lattice`'s `locals.rs` pins each form.

- **A mutating use inside a binding's value or an `if` condition makes an
  unsigned receiver `&mut self`** (Industrial/voltaic#198, found by #189).
  Lattice's mode inference walked a binding's value only when the binding had
  an `else` tail, and never walked an `if` or `while` condition or a `break`
  value, so `first = self.bump ()` raised nothing and an unsigned member was
  emitted with `&self`, which rustc rejected as E0596. Both of its walks now
  visit those sub-expressions. Eight compiler sidecars publish stricter modes
  (never weaker); the compiler's generated Rust is byte-identical, which
  `across_the_turn` checks. `crates/voltaic-cli/tests/run/statement_receiver_modes.vlt`
  runs the case, and `voltaic-lattice`'s `modes.rs` pins each statement form.

- **An effect row reaches every caller, however deep the call chain**
  (Industrial/voltaic#196, found by #162). `raise_rows` stopped after eight
  rounds, and each round carries an effect one call hop, so in a chain more
  than eight calls deep the outer callers printed without the effect:
  `voltaic sig` showed the top three of a twelve-deep chain over
  `std::fs::read_to_string` as pure. The bound is now the number of
  definitions plus one, which every shortest propagation path fits inside, and
  the loop still stops at the first round that changes nothing. Doc 95 §10.10
  has the argument; `crates/voltaic-lattice/tests/rows/deep_chain.vlt` is the
  regression test.

- **A guard row with an indented block body may be followed by more rows**
  (Industrial/voltaic#194, found by #119). In a function's guard list and in a
  ladder, a block-bodied row parsed only as the last row: the block was read
  as an expression, so the next row's `|` continued it as bitwise or and the
  row after it was `VLT0101`. The parser now reads the indented body as the
  row's block, the same tree a last-row block already had, so the emitted Rust
  is unchanged where it parsed before. The tree-sitter grammar's `guard` takes
  the same indented body (`test/corpus/guard_block_rows.txt`).
  `crates/voltaic-cli/tests/run/guard_block_rows.vlt` runs every row, and
  `crates/voltaic-fmt/tests/fmt/guard_blocks.vlt` holds the formatter to it.

- **A comment after a block's head is kept** (Industrial/voltaic#192). A
  comment at the end of a line that opens an indented block, such as
  `0 ->  -- …`, `if n > 0  -- …`, `else  -- …` or a loop head, was discarded
  by the parser: it never reached the `.vrs`, and `voltaic fmt` deleted it.
  It is now the block's first line, in the Rust and in the formatter's output.
  A narrow `if` / `else` whose branch holds a comment is no longer folded onto
  one line of Rust, which had dropped that comment too.
  `crates/voltaic-cli/tests/run/head_comments.vlt` and the
  `head_comments` fixture pair in `crates/voltaic-fmt/tests/fmt/` cover both.

- **`voltaic fmt` keeps `export` on an unsigned definition**
  (Industrial/voltaic#170). A signed definition's `export` lives on its
  signature line, which the formatter copies; an unsigned one has none, so the
  marker was dropped and `pub fn` became `fn`. The visibility is now written
  before the first equation. `crates/voltaic-fmt/tests/fmt/unsigned_exports.vlt`
  covers top-level and instance members, `export(crate)` and a multi-equation
  definition, and `crates/voltaic-cli/tests/require_signatures/` is formatted
  by `vlt-fmt.sh` again.

- **Receiver modes reach the top of a deep call chain** (Industrial/voltaic#162,
  plan 96). Lattice raises a caller's `self` to its callee's mode in rounds,
  and stopped after four. Written callers first, a chain carries one level per
  round, so in a chain five calls deep the top member was emitted with `&self`
  over a call needing `&mut self`, and rustc rejected it (E0596). The bound is
  now derived from the call graph (`2 × edges + 1`), which the fixed point
  cannot reach. `tests/run/deep_receiver_chain.vlt` is the regression test.
  A new `no_clone` test also checks plan 96's no-clone rule: no generated
  Rust in `tests/golden/` or `benchmarks/pairs/` has more `clone` calls than
  its source.
- **Lattice types tuple expressions** (Industrial/voltaic#139, found by #46).
  A tuple used to give Lattice a fresh hole, so `pair a b = (inc a, inc b)`
  with `inc : u32 -> u32` reached `?3 -> ?4 -> ?6` and `voltaic build`
  stopped at `VLT0128`. It is now `u32 -> u32 -> (u32, u32)`, and the emitter
  writes `fn pair(a: u32, b: u32) -> (u32, u32)`. `Ty` gained a tuple shape,
  and a written `(A, B)` reads element by element instead of as one opaque
  name, so the two meet; `(a,)` keeps its comma. Two cases keep the old
  answer on purpose: a tuple that meets a name Lattice cannot see through —
  `Span`, an alias in another crate — keeps the name rather than failing, and
  a written tuple naming a lifetime (`(&'static str, String)`) stays one name,
  because reading its reference would drop the `'static`. No sidecar outside
  `voltaic-lattice` changed. `crates/voltaic-lattice/tests/tuples.rs` covers
  both of Lattice's walks.

- **A typed lambda parameter that is not the last no longer swallows the
  ones after it** (Industrial/voltaic#123). `\x : u32 y -> x + y` emitted
  `|x: u32 y|`, because the parameter's type ran on to the `->`. It now ends
  where a constructor's juxtaposed argument type ends — after one complete
  type, at the next space — so `Vec<u32>` and `&mut T` stay whole and the
  closure is `|x: u32, y|`. tree-sitter reads typed lambda parameters for the
  first time, as `typed_parameter`. `crates/voltaic-cli/tests/run/typed_lambda_params.vlt`
  runs it; `tree-sitter-voltaic/test/corpus/typed_lambda.txt` and the
  formatter's `lambda_params.vlt` hold it too.

- **Two formatter and parser defects from the canonical-layout review**
  (Industrial/voltaic#21):
  - **`voltaic fmt` broke a typed lambda parameter.** `\x : u32 -> x + n` was
    printed as `\(x : u32) -> x + n`, which the parser refuses (`VLT0103`), so
    a formatted file stopped building. The printer now writes the spelling the
    parser reads. Its `\mut x ->` arm could never be reached, because no
    parser produces a `mut` parameter: `Param.is_mut` is removed from the
    AST, with the arms in the printer, the emitter, Lean and the driver that
    read it. `crates/voltaic-fmt/tests/fmt/lambda_params.vlt` is the fixture.
  - **`over` in a value position is refused.** `f = over (.addr.city)
    .to_uppercase u` parsed as a call to a function named `over` and emitted
    `over((|__vlt_1| __vlt_1.addr.city).to_uppercase, u)`, which rustc
    rejected far from the cause, and `voltaic fmt` printed it as
    `(.addr.city).to_uppercase`. `over` assigns through the place and has no
    value, so it is now `VLT0127` wherever an expression starts with
    `over (.` (`crates/voltaic-cli/tests/ui/over_value.vlt`). A statement
    `over` is unchanged.

  The ticket's third defect, a guard's indented body printed ten columns
  deep, was already fixed by #18.

- **`fn(…)` pointer types, and calling a function held in a field**
  (Industrial/voltaic#20). Both produced wrong Rust rather than an error:
  - **`fn` was taken for a type variable.** A field `f (fn(t) -> t)` emitted
    `struct Op<FN, T> { f: FN(T) -> T }`, and a signature taking
    `(fn(u8) -> u8)` grew a `<FN>` that rustc refused (`E0214`). `fn`, `unsafe`
    and `extern` are no longer collected as type variables. In a record field
    and a constructor's argument, the `->` after `fn(…)` now belongs to the
    type, so `f fn(t) -> t,` and `| Fold fn(t, t) -> t` need no parentheses.
    The arrow spelling of a parameter, `(u8 -> u8)`, is unchanged and is
    #113's decision.
  - **`(m.f) 1` emitted `m.f(1)`**, a method call (`E0599`). A parenthesised
    field read applied to arguments now emits `(m.f)(1)`; `m.f 1` is still the
    method call. `voltaic fmt` keeps the brackets, which it used to drop.
  - `examples/function_pointer.vlt` covers all three positions and the call,
    and closes the "Function pointers and `Fn` bounds" gap in
    `construct_coverage.rs` (its allow-list pin falls from 6 to 5).

- **`voltaic fmt` no longer changes what a program means**
  (Industrial/voltaic#18). Two constructs were rewritten into a different
  program:
  - **A `data` field's type variable was printed as the Rust generic.** The
    parser stores `T` in a field's text when it generalises `data Def { value t }`
    to `struct Def<T>`, and the formatter printed that text, so `value t` became
    `value T` and the formatted file built a struct with no type parameter
    (`cannot find type T`). The same held for tuple fields (`Fn(t, t) -> t`) and
    nested types (`Option<t>`). A data field's type is now printed as the source
    spells it, as a signature already was; a parenthesised function type in a
    tuple field (`| Keep (t -> t)`) keeps its parentheses too, where it used to
    lose them and stop parsing.
  - **A guard whose body is an indented block got an inconsistent dedent.** The
    block's first line was indented once for the statement and again for the
    block, so the output did not re-parse (`VLT0002`). Equation guard lists and
    ladders (`r =` then `| c = …` rows) now both print the block one level below
    the `|`.

  The fixes are proven on the files that were excluded for them:
  `vlt-fmt.sh` formats `field_escape_rejected.vlt`, `closure_form.vlt` and
  `benchmarks/pairs/specialised_closure.vlt` again, and
  `crates/voltaic-fmt/tests/properties.rs` drops its `MEANING_CHANGES`
  exemption for `copy_name_collision.vlt` and checks meaning preservation over
  those three files and two new fixture pairs, `generic_fields` and
  `guard_blocks`, which `crates/voltaic-fmt/tests/meaning.rs` also pins to
  their canonical form.

- **A `deriving` clause on an error `data` is no longer dropped**
  (Industrial/voltaic#15). A `data` whose variants carry a message goes
  through the `errors` emitter, which wrote `#[derive(Debug)]` and ignored the
  clause, so `deriving (Debug, Clone, PartialEq)` gave an enum with no `Clone`
  and no `PartialEq` and rustc failed far from the cause. The clause is now
  merged with the `Debug` the `Error` impl needs, a `deriving template` on an
  error type is expanded as on any other `data`, and a hand-written
  `#[derive(..)]` attribute no longer collides with the generated one
  (`E0119`). `examples/error_data.vlt` clones and compares one.
- **`break`, `continue` and `return` can be a `case` arm's body on the arm's
  line** (Industrial/voltaic#15). `None -> break` was `VLT0102`, *"expected an
  expression"*, and needed the body indented on the next line. Each now parses
  to the same one-statement block the indented spelling does, so the emitted
  Rust is unchanged; `voltaic fmt` prints the indented form. The tree-sitter
  grammar accepts it too.
- **A named function passed to an `impl Fn(..) -> m<..>` template parameter
  fixes the constructor** (Industrial/voltaic#109). Lattice read
  `impl Fn(u8) -> m<u8>` as an arrow from the opaque name `impl Fn(u8)`, so a
  function `u8 -> Option<u8>` passed straight to it never unified and the call
  was `VLT0130`; only a parameter already typed `impl Fn(u8) -> Option<u8>`, or
  an `m<_>` argument, resolved it. An `impl Fn`, `impl FnMut` or `impl FnOnce`
  with arguments and a return type now reads as the arrow it is called as, so
  `left_bound a doubled` is copied at `Option`. The law fixtures drop their
  `left` / `applied` wrappers and call the templates directly. A function type
  in argument position now prints in parentheses, `(char -> bool) -> Span`,
  and reads back the same way, so `.vlt.sig` sidecars no longer flatten a
  closure parameter into the arrow spine.

- **A local named like a class member hides it only where it is in scope**
  (Industrial/voltaic#90). The specialiser took any name a function bound —
  a `pure = …` binding, a lambda parameter, a pattern — to be that local
  everywhere in the function, so a member call written *before* the binding,
  or outside the lambda that binds the name, was left unlowered and rustc
  reported `E0425`. Each binder now covers only its scope: the rest of its
  block, the lambda's body, the `case` arm, the loop or `if` body. Such a call
  is lowered like any other. Programs with no higher-kinded class are
  unchanged.

- **A `loop { break g }` row of a `do` binds under statement form**
  (Industrial/voltaic#88). The closure form wrote it as
  `loop { … }.and_then(move |_| …)`, but statement form wrote a bare
  `loop { … }` statement, which Rust types as `()`, so rustc rejected it with
  `E0308`. A `loop` row whose `break` carries a value, to it rather than to an
  inner loop, is now a bind like any other row and is written
  `(loop { … })?;`. A `loop` that breaks with no value stays an ordinary
  statement. Programs with no statement-form `do` are unchanged.

- **`scripts/validate-crate-packaging.sh` verifies the current source, not an
  earlier run's build** (Industrial/voltaic#96). Re-run after the code changed
  under a version already packaged on the same machine, it compiled the earlier
  run's crates, because cargo treats a registry version as immutable: 0.4.0 hit
  it as `E0425` for a function that was in the tree. The script now packages into
  a throwaway target directory, fresh per run, and reads the archives from
  there. `docs/RELEASING.md` has the detail; CI was never affected.

- **`voltaic fmt` keeps a `---` comment as written** (Industrial/voltaic#95).
  `---` is a line comment whose text starts with a dash, and the formatter put a
  space after every `--`, so it came back as `-- -` above a class, an instance,
  a `data` declaration, a function or a statement. A comment written with no
  space after `--` is now printed with none, so `---` and `-----` survive
  byte for byte and `-- -` stays `-- -`.
  `crates/voltaic-fmt/tests/fmt/comment_markers.vlt` holds the cases, and a new
  property checks that formatting rewrites no comment line anywhere in the
  corpus.

- **tree-sitter: brackets and braces in a block-level signature**
  (Industrial/voltaic#94). Inside a `class` or `instance` block,
  `f : [u8; 4] -> u8` parsed as an expression statement with no `ERROR` node,
  and `f : Grid<{ N + 1 }> -> u8` was an `ERROR` that swallowed the rest of the
  block. Both now parse as a `signature`: `[ … ]` and `{ … }` are delimited
  groups in a signature, as `( … )` became in #22. Module-scope trees are
  unchanged. `test/corpus/signature_groups.txt` holds the cases.

- **A source map reads back every source path, and skips blank lines**
  (Industrial/voltaic#73). The `.map` format is now version 2: its header escapes
  `\`, a line break and a carriage return in the source path (`\\`, `\n`, `\r`, as
  JSON does), so a path holding a line break no longer writes a map that cannot
  be read, and one ending in `\r` no longer reads back without it. Version 1 maps
  still read, their path taken as written. A blank line between records is now
  skipped instead of shifting every later record's number. The docs now say
  that a map does not store spans. The Lean round-trip proof drops its two path
  preconditions.

- **`Origin::map_col` no longer overflows on a crafted source map**
  (Industrial/voltaic#64). A `.map` record whose source column is near `usize::MAX`
  parsed, and resolving a column on that line then added past the end of `usize`:
  a panic in a debug build, and column 0 in a release build, in a format whose
  columns are 1-based. The sum now saturates. Found by the Lean proof of `map_col`
  in Industrial/voltaic#59; none of the file's tests reached it.

- **A template call is specialised when its arguments fix only the constructor**
  (Industrial/voltaic#61). `both (Some 1) (Some 2)` was `VLT0130`, and so was the
  same call with suffixed literals or inside a `println!` interpolation: Lattice
  gave `Some`, `None`, `Ok` and `Err` no type, so nothing fixed the constructor.
  Under a higher-kinded class they are now typed (unless the file declares a
  constructor of that name), and the specialiser grounds a call on the
  constructor's name alone, so `Ok 5` picks the `Result` copy with its error
  type still open. Programs without a higher-kinded class infer exactly as
  before.

- **The port regenerates crates in dependency order** (Industrial/voltaic#62).
  `seed/GENERATION` listed `voltaic-fuzz`, `voltaic-bench`, `voltaic-mcp` and
  `voltaic-lsp` above `voltaic-emit` and `voltaic-driver`, which they depend on,
  so `VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test port` checked them
  against the old emit and driver and refused any change that added an AST
  variant. The list is reordered, and a test now checks it against each
  crate's `Cargo.toml`.

- **nextest's configuration is read, and retries the `watch` flake**
  (Industrial/voltaic#62). The root `nextest.toml` was never loaded, because
  nextest reads `.config/nextest.toml`. It is replaced by a
  `.config/nextest.toml` that keeps nextest's defaults and retries
  `voltaic-cli`'s `watch` tests twice, so their load-dependent 20-second
  timeout no longer fails the pre-commit gate. A retried pass is still
  reported as FLAKY.

## [0.4.0] - 2026-12-01

Specialised higher-kinded classes (Industrial/voltaic#22, plan 105, doc 103). A class
can range over a type constructor, code generic over it is specialised away before
emission, and one plain `do` binds through whichever instance the types select. This is
a minor release because it is new surface. Every example and every crate of the compiler
emits byte-identical Rust under 0.4.0 (the seed gate). An unannotated function that calls
a generic one may now be inferred more precisely: see *Fixed*. The new surface is staged: it is exercised by the test corpora and a
bench pair, and no golden example uses it until generation 3 (doc 103 §1).

### Added

- **Higher-kinded classes.** A class whose single parameter is applied in its member
  signatures ranges over a `* -> *` constructor:

  ```
  class Monad m
    pure : a -> m<a>
    bind : m<a> -> (a -> m<b>) -> m<b>

  #[voltaic::lowering(statement)]
  instance Monad (Result e)
    pure a = Ok a
    bind m f = f m?
  ```

  The applied argument fills the constructor's first type argument, so `Result e`
  means `Result<_, e>`. The compiler ships no instances: you write them, and the
  prelude stays closed (doc 86 §7.4).
- **Templates.** A function with a written signature bounded by such a class is
  emitted once per constructor it is used at, as `__vlt_<fn>_<ctor>`, and its callers
  are rewritten to the copy. The class, the instance and the template are erased, and
  their comments move onto the next item that is emitted. A call at `Result<_, String>`
  and one at `Result<_, ParseIntError>` share one copy that is generic over `E`.
- **Plain `do`.** `do` followed by an indented block of `<-` rows binds through the
  instance the types select. The constructor comes from the template, the declared
  return type, an ascription, or the rows themselves. A row with no `<-` that is not
  the last binds and discards its value, under either lowering, so it must itself be
  monadic: a `println!` or other unit-valued row is rejected by rustc in both forms.
  Under statement form a `name = value` row is an ordinary binding; the closure form
  cannot lower one. Outside a template, a constructor with an instance of more
  than one such class is refused rather than resolved by declaration order.
- **`#[voltaic::lowering(statement | closure)]`** picks how an instance's bind is
  written in Rust:
  - `statement` (`bind m f = f m?`) writes `let a = ma?;` rows straight into the
    function body, or a `try` block when the `do` is not the body's tail;
  - `closure` (`bind m f = .method f m`) writes the same `.method(move |x| …)` chain
    `do .method` writes.

  `benchmarks/pairs/specialised_try` asserts identical optimised IR between the
  specialised output and its twin, and the twin is the hand-written equivalent of the
  generic helper the specialiser generates. What it gates is that the class, instance,
  template and `do` add nothing over writing that helper. That the caller's machine code
  is also identical to flat `?` was measured once (47 of 47 lines) and is not gated.
- **Diagnostics.**
  - `VLT0129`: a constructor variable used at the wrong kind, or a copy whose
    generated name or generics would clash.
  - `VLT0130`: no instance, or more than one, could be selected for a `do`, a member
    call or a template.
  - `VLT0131`: an instance whose lowering attribute, `bind` or `pure` has the wrong
    shape.
  - `VLT0132`: specialisation that cannot terminate.
- **tree-sitter:** plain `do`, parenthesised instance targets such as `(Result e)`,
  and the parenthesised groups described under Fixed.

### Changed

- **`VLT0114` is about `do` used as a name.** It now says "`do` is reserved for
  do-notation and cannot stand here", where it used to say `do` "names no construct".
- **`DECLINED.md` lifts higher-kinded abstraction and general monadic comprehension**
  for the admitted fragment. Higher-rank types, kinds beyond `* -> *`, implicit
  cloning and compiler-shipped instances stay declined.

### Fixed

- **A generic function's written signature is now instantiated afresh at every use.**
  Before, its type variables were rigid names shared by every caller. That raised false
  `VLT1004` contradictions when the arguments were untyped, and it hid genuine ones when
  they were typed. This applies to every program, not only to ones with a higher-kinded
  class: an existing program whose unannotated functions call a generic one can be
  inferred differently under 0.4.0, and can gain or lose a `VLT1004` warning.
- **tree-sitter parses a parenthesis in a block-level signature as a signature.**
  `bind : m<a> -> (a -> m<b>) -> m<b>` inside a class used to parse silently as an
  expression with no `ERROR` node.

## [0.3.0] - 2026-11-21

`voltaic fmt` has one layout per construct, and it is the multi-line one.
This is a minor release because it changes the canonical form: every `.vlt`
that passed `voltaic fmt --check` under 0.2.1 and holds a pipeline or a
record now fails it until it is formatted again. The language is unchanged.
Every layout below already parsed.

### Changed

- **Every pipeline is broken, one stage per line**, whatever its width. The
  60-column `PIPELINE_WIDTH` rule is gone, and so is joining a pipeline that
  was written broken but fitted:

  ```
  doubled numbers = numbers
    |> .iter
    |> map (\n -> n * 2)
    |> count
  ```

  A stage is formatted one level in, so a pipeline nested inside a stage
  indents beneath it rather than at the same depth.
- **Every record is one field per line, with trailing commas**, both declared
  (`data`, and a constructor's `{ … }` inside a sum) and built (`P { x = 1 }`).
  `{` stays on the header's line, `}` dedents back to the header, and a
  `deriving` clause stays indented. A comma-first layout is reflowed:

  ```
  export data NarInfoFile {
    export info NarInfo,
    export url String,
  }
    deriving (Debug, Clone, PartialEq)
  ```

  A `...base` spread is last and takes no comma. An empty record stays `{}`.
- Every `.vlt` in the repository is reformatted to the new layout.

### Fixed

- **A guard's `=` body that follows a multi-line condition stays inline.** The
  formatter compared the guard's start with its body's, so a condition broken
  across lines turned an inline body into an indented one on the second pass.
  It now asks whether the body continues the `=`'s line.
- **The tree-sitter grammar reads a line break inside brackets.** The scanner
  had no token for one there and the internal lexer could not skip it, so
  every record written one field per line was an `ERROR` from its first brace.
  A new `_bracket_break` extra covers it, and an inconsistent dedent is still
  an error. A record's last field may now take a trailing comma, too.
- **The tree-sitter grammar reads a `where` after a broken pipeline**, at the
  stages' own depth.

### Known

- A rustc error inside a broken pipeline is reported against the pipeline's
  first line, with the whole pipeline underlined. The source map is per line
  and the chain lowers to one Rust line, so the column that used to land on the
  stage now has nowhere to land. `tests/check/moved_selector.vlt` records it.

## [0.2.1] - 2026-11-21

What a first real downstream user needed: heimdall, a Dioxus and id_effect
application. Every item below was hit while writing real code and has a probe
under `tests/probes/` (`moon run project-template:probes`); all 36 are green.

### Added

- **`voltaic gen`** (doc 86 §8.5): transpile a whole `.vlt` tree to mirrored
  `.rs` + `.rs.map`, or every crate with `--workspace` (`crates/*/vlt` →
  `crates/*/src`, and `crates/*/tests/**/*.vlt` beside themselves).
  - Sidecars are written before builds.
  - Unchanged outputs are not rewritten, so mtimes stay stable.
  - Outputs of deleted sources are swept: only files with a `.rs.map` beside
    them, and a hand-written `.rs` is refused rather than overwritten.
  - `--check` writes nothing and exits 1, listing `stale:` / `missing:` /
    `orphaned:` paths one per line.
  - `--rustfmt` formats each output and re-aligns its map.
  - `compile_dir` no longer rewrites a cache hit.
- **`voltaic cargo-check [cargo args]`** (doc 86 §8.6): runs `cargo check
  --message-format=json` and reports each diagnostic against the `.vlt` through
  the `.rs.map` beside the generated file. A span in a `rust` hatch maps to the
  hatch's line. `--plain` is consumed, everything else is forwarded, and cargo's
  exit code is passed through.
- **Verbatim macro bodies.**
  - `name! { … }`, `name!( … )` and `name![ … ]`, and an indented block under a
    bare `name!`, pass through as Rust token trees with their bracket kind
    kept. `rsx!`, `effect!` (with its `~` binds), `matches!` and `vec!` are
    writable without a hatch.
  - Nothing inside is Voltaic; `//` comments survive.
  - Each body line maps to its own `.vlt` line.
  - An unbalanced body is `VLT0012` at the opener.
- **`async move`** blocks (doc 03 §14.3 and doc 31, both amended): a future that
  owns its captures, for `use_resource(move || async move { … })` and
  `from_async`. `async move` on a non-block is an error naming it.
- **Instances define associated types**: `type Item = T` and `type Pair<T> =
  (T, T)`.
- **Keywords as member and path names**: `.catch`, `.with`, `.union`,
  `Effect::catch`, and so on. A member or path segment that Rust reserves is
  emitted raw (`r#type`).
- **`\() -> e`**, the unit-pattern lambda.
- **Path-headed instances**: `instance std::fmt::Display T`.
- **Struct update** through doc 03 §9.1's spread, `P { x = 1, ...base }`.
- **`(..)`** as the full range in argument position.
- **`where` after a multi-line body.**
- **`voltaic sig --emit`** publishes exported consts and statics, so
  cross-crate resolution sees them.

### Changed

- **Equations name their parameters from the source.** A multi-equation function
  takes, per position, a lower-case binder from any equation (`fn Badge(count:
  u32)` rather than `__vlt_a0`). It falls back to `__vlt_aN` only when that name
  would be ambiguous or would leak into an arm that does not bind it. Required
  class members still use `__vlt_aN`.
- **Attributes and comments on case arms, on later equations and on associated
  members** reach the Rust. They were silently dropped.
  - `#[cfg]` works on imports, items, statements, case arms and methods.
  - On the only equation of a function it is `VLT0103`, because it belongs
    above the signature.
- **An attributed parameterless binding is a function, never a `const`**, so
  `#[component]` and `#[inline]` land on what they are written for.
- **Generated code is quieter under clippy**: plain-identifier format arguments
  are inlined (`"{x}"`), the `();` unit tail is gone, and the error-data glob
  `use` is allowed.

### Fixed

- **Silent miscompiles:**
  - `newtype N = N (export T)` emitted `struct N<EXPORT>(…)`, and a
    parenthesised field type got double parentheses.
  - `caps![…]` in a type was taken for a type variable.
  - A `.name` straight after a closure or `..` argument was attached to the
    argument. It is now `VLT0115`, with the bracketed spelling in its help.
  - A nested macro argument (`assert_eq! \-> env! "X" \-> …`) emitted
    `env!()("X")`.
- **`voltaic fmt` no longer changes meaning:**
  - `f (())` became the zero-argument `f ()`.
  - The parentheses in `((x)?).m ()` were dropped, giving the retired `?.`.
  - The parentheses in `(t.0).0` were dropped. `t.0.0` now also parses, as
    two tuple indices.
  - Its meaning-preservation test now covers the formatter's own fixtures.
- Associated consts in an instance keep `export`, their doc and their attributes.
- Error-data variants keep their `-- |` docs.
- The README's guard example uses `| _ =`.
- A `rust """` hatch after a blank line mapped as synthetic.

### Internal

- The g2 seed is refreshed for the new surface.

## [0.2.0] - 2026-11-14

Generation 2: an inference engine, and the surface contraction it pays for.

Voltaic 1 could not know a type, so every type had to be written. Measured over
the whole compiler, that charter was not a tax on the terseness claim but its
**ceiling** — the line saving was 1.544× and the character saving 1.002×,
because what the surface deleted was punctuation and what it could not delete
was types. `docs/90 - 92 - The Charter Reversal.md` is the argument.

### Added

- **`voltaic-lattice`, the inference engine.** Rank-1 Hindley–Milner over a
  constraint store that keeps provenance, so a failure can name the chain that
  produced it. It infers types, **parameter modes** (`&`, `&mut`, owned) and
  **effect rows** (`io`, `panics`, `suspends`), and writes all of them into the
  generated Rust explicitly. What it computes is what the emitter writes down;
  deciding whether a program is *well-typed* stays rustc's, and there is still
  no borrow checker and no exhaustiveness checker. A program Lattice accepts and
  rustc rejects is a bug in Voltaic, filed as one.
- **Signatures are optional.** `voltaic sig` prints the inferred judgement —
  `doubled : u64 -> u64 @ n owned`, `main : () ! io` — with modes after `@` and
  the effect row after `!`. What decides whether one may be omitted is
  **inferability, not visibility**: an `export`ed definition needs none either,
  and an unsigned `main` compiles. A definition reaching no written type
  anywhere is `VLT0128`.
- **Inherent `instance` members infer too**, receiver mode included:
  `current self = self.value` emits `fn current(&self) -> u32` and
  `bump self = self.value += 1` emits `fn bump(&mut self)`. Doc 63 had held this
  impossible because an inherent instance names no class — true of the
  *resolver*, which looks a signature up, and silent about the *solver*, which
  computes one.
- **Signature sidecars.** 110 committed `.vlt.sig` files, written by
  `voltaic fmt`, read by cross-crate resolution, and gated for currency — a
  stale sidecar answers confidently about a program that no longer exists.
- **The guard ladder reaches value position**, pattern rows may be ladder arms,
  and a binding carries an `else` tail (`Some v = .pop (&mut rest) else break`,
  Rust's let-else stated explicitly).
- **Operator declarations**: `infixl 6 <+> = merge` gives an existing function a
  spelling and a fixity over a closed set of twelve forms, emitting no item.
- **`given <…>`**, the verbatim generic parameter list, for the six binder
  shapes synthesis cannot reach.

### Changed

- **`.` is inverted.** `x.f y` is `f(x, y)` — the receiver **first** — so a
  chain reads left to right and needs none of `|>`, `>>>`, `<<<` or `$`.
  Generation 1 chose receiver-last because it was the only way to make partial
  application and pipelines share a spelling without types; inference removed
  the constraint. A `.` in head position is still receiver-last, so `.len xs`
  remains live. The whole compiler — 8,479 call sites — is written in the new
  form.
- **Derives are computed.** The eight standard derives come from the
  intersection over a declaration's fields, and `deriving (…)` is no longer
  written; `data !Copy Token { kind u64 }` opts out by name. Generation 1 wrote
  the clause on 109 of 128 declarations, every one restating what the fields
  already implied.
- **Fields are `name Type`**, juxtaposed, freeing `:` for ascription. The `:`
  form still parses.
- **Self-hosting crossed to generation 2.** All fourteen crates, one crate per
  reviewable commit, each gated byte-identical before it landed. There is one
  seed blob, `seed/voltaic-g2.wasm`; `voltaic-g1.wasm` is retired, and
  `seed/SEED.md` now *checks* rather than states doc 100's invariant — a blob
  whose `built by` names the generation in its `compiles` is refused.
- An identifier that is a Rust keyword now emits `r#name` rather than invalid
  Rust.
- The book covers the generation-2 surface, and every example in the corpus is
  now cited by a chapter — a gate, because the existing provenance check
  structurally could not see an *absent* citation.

### Removed

- **Six keywords, 58 down to 52**: `otherwise` (now `_`), `until`, `when`, and
  wave 4's first cull. `cond` and `switch` were never keywords despite being
  named as constructs to delete — the wave list had been written from the
  languages being drawn from rather than from Voltaic's lexer.
- **The `errors` declaration**, deleted as a construct and kept as a shape: a
  `data` whose variants carry a trailing string literal is an error type, and it
  goes through the same emitter. It was the only construct in the language that
  emitted more than one Rust item.
- **nixpkgs is no longer a distribution channel.** The submission was declined
  by nixpkgs' maintainers, so `nix/nixpkgs-package.nix`, `docs/NIXPKGS.md` and
  the `nixpkgs` version-bump job in `publish.yml` are all gone, along with the
  `NIXPKGS_PR_TOKEN` secret the job needed — delete that secret if it is still
  set on the repository. **`flake.nix` is unaffected and is the Nix route**:
  `nix profile install github:Industrial/voltaic`, or the flake input shown in
  the book's Install chapter. It builds from the seed, so a clean checkout needs
  no previously installed Voltaic.

## [0.1.1] - 2026-11-13

### Added

- **A visual identity.** `design/` holds two sources — `geometry/pile.json` for
  the mark and `tokens/tokens.json` for the palette — and `design/build.sh`
  emits everything else: seven SVG masters in two optical cuts, a
  `prefers-color-scheme` favicon, `tokens.css` and `tokens.toml`.
  `design/rasterize.sh` renders 31 platform files from those masters — favicon
  and ICO, apple-touch, PWA icons including maskable and monochrome, an iOS
  appiconset with the dark and tinted appearances, a macOS `.icns`, a Windows
  `.ico` with MSIX tiles, and the Linux `hicolor` tree. Output is
  byte-reproducible across runs.
- **A documentation site.** `www/` is an mdBook of 22 chapters deployed to
  GitHub Pages by `.github/workflows/pages.yml`. Every code sample is
  `{{#include}}`d from `examples/`, which CI already compiles and runs against
  a recorded expectation, so a sample cannot drift from the compiler. Ctrl-K
  quick search ranks over mdBook's own index rather than building a second one.
  `llms.txt`, `llms-full.txt`, `sitemap.xml`, JSON-LD and per-page canonical
  links make it legible to crawlers and language models.
- **Editor themes for all five integrations** — VS Code, Zed, Helix, Neovim and
  Vim — generated from the same palette by `design/themes.sh`, plus a `.vlt`
  file icon for VS Code.
- Seventeen gates covering the above, each falsified before being trusted:
  generated assets match their sources, every ICO frame is the size it claims,
  no page scrolls sideways at either of two widths in either theme, and every
  palette pairing clears WCAG AA.

### Changed

- **Two optical cuts replace one scaled drawing.** Five stacked plates above
  32px, three below, because five collapse into a smear at favicon size. Each
  raster frame renders from the cut appropriate to its size rather than being
  downsampled from 1024.
- Three palette values moved for legibility. `ink-faint` was 2.69:1 on the code
  surface and is now 4.56:1; the syntax `string` class moved off `zinc`
  entirely, since zinc is 2.93:1 on white and solving for a readable variant
  landed within one hex of `ink-faint`. Zinc is the mark's second metal and is
  no longer used for text anywhere.

### Fixed

- The MIT switch was incomplete. `README.md` still carried a CC-BY-SA badge and
  licence section, `CONTRIBUTING.md` still told contributors their work was
  CC-BY-SA, and `deny.toml` still allowed `CC-BY-SA-4.0` in the dependency
  list. All three now say MIT. The references under `docs/` are left alone:
  they are plan documents recording what was true when written.

### Known

- `deny.toml` is read by nothing — no gate runs `cargo-deny`, and `:audit` runs
  `cargo audit`, which is the advisory database rather than the licence policy.
  That is why its licence entry survived the switch unnoticed.
- Every page of the book carries two `h1` elements: mdBook's
  `<h1 class="menu-title">` plus the page's own. Not a WCAG failure, and fixing
  it means forking `theme/index.hbs` and carrying it across mdBook versions.
- The book loads its typefaces from Google Fonts rather than self-hosting them.

## [0.1.0] - 2026-11-13

### Added

- A release pipeline. `.github/workflows/publish.yml` runs the gate, packages
  every published crate, writes a CycloneDX SBOM per crate, attests the lot with
  SLSA Build L3 provenance, publishes to crates.io in a derived dependency
  order, re-downloads each crate and checks it against the signed provenance,
  creates the GitHub Release, and then opens the nixpkgs version-bump PR.
  `docs/RELEASING.md` and `docs/NIXPKGS.md` are the prose.
- `scripts/validate-crate-packaging.sh` — derives the publish order by
  topological sort of the workspace manifests, checks the dependency rules, and
  proves each packaged crate contains Rust and compiles from its own archive.
- `crates/voltaic-cli/tests/publish_metadata.rs` — the manifest half of those
  rules, in the ordinary gate, so a broken manifest is reported on the commit
  that caused it rather than at the next release.
- `nix/nixpkgs-package.nix` — the nixpkgs expression, for the one-time
  submission described in `docs/NIXPKGS.md`.
- `.github/actions/setup-voltaic` — the pinned toolchain, wasmtime, tree-sitter,
  moon and the seed bootstrap, in one place instead of once per job.
- `include` keys on the eight published crates, which is what makes them
  publishable at all: `src/` is generated from `vlt/` and is `.gitignore`d, and
  `cargo package` enumerates files from git, so without `include` a published
  crate contains no Rust and uploads cleanly anyway.
- `description`, `repository` and `homepage` metadata; crates.io rejects a
  publish with no description.
- A root `LICENSE` file, which did not exist.

### Changed

- **The licence is now MIT**, replacing `CC-BY-SA-4.0`. CC-BY-SA is a content
  licence: it carries no patent grant and its copyleft scope over linked code is
  untested, which is a poor fit for libraries meant to be depended on.
- Intra-workspace dependencies are declared once in `[workspace.dependencies]`
  and inherited with `<crate>.workspace = true`, so each runtime dependency
  carries a version. `cargo publish` refuses a path dependency without one.
  Dev-dependencies deliberately stay path-only, which is the opposite rule and
  matters for the same reason.
- **The project was renamed from Redox to Voltaic**, including all thirteen
  crates and the `voltaic` binary. Not everything carries the new name yet: the
  `VLT####` diagnostic codes and the `__vlt_` generated-identifier prefix still
  use the old one, because each needs its own build → regenerate → reseed cycle.
  A diagnostic still reads `VLT0101`. The `.vlt` and `.vrs` extensions never
  encoded the old name and are unchanged by design.

### Fixed

- `AGENTS.md` placed `build.rs` under the CLI crate. It is at
  `crates/voltaic-driver/build.rs`, and it is the only tracked hand-written
  Rust left under `crates/`.

### Not published

`voltaic-bench`, `voltaic-fuzz` and `voltaic-seed` are internal; `voltaic-lsp`
and `voltaic-mcp` are binary-only and delivered through nixpkgs and
`flake.nix`. All five carry `publish = false`.

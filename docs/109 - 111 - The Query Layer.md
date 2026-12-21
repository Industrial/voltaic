# 109 — Plan 111: The query layer

Industrial/voltaic#39: *a fast check loop, a resident `voltaic check` that reports Lattice's
findings without calling rustc*. This document covers its first slice, the query layer (§2–§4), then the check loop (§5) and the language server (§6). The
ticket's own triage split the work this way (Q6), because completion (#41), hole filling (#53)
and inline evaluation (#157) need the query layer and not the check loop.

## 1. The owner's rulings (2026-12-12)

The 2026-12-06 triage and its 2026-12-12 update were accepted as written.

| | Ruling | Where |
|---|---|---|
| Q1 | A `query.vlt` in `voltaic-lattice` with `type_at`, `scope_at` and `definition_of`, and no language-server types. `type_at` generalises `Store::locals ()` instead of adding a second span table, and `voltaic-lsp/vlt/inferred.vlt` moves onto it in the same PR. | This slice, §2 |
| Q2 | Lattice's findings are provisional until rustc answers. A file is never reported clean before rustc has answered. | Slice 2, §5 |
| Q3 | The driver's cache key includes the content hashes of the upstream `.vlt.sig` sidecars, and doc 86 §8.5's bypass goes. | Slice 2, §5 |
| Q4 | No new daemon. Residency means the long-lived `check --watch` and language-server processes keeping the driver in memory. | Slice 2, §5 |
| Q5 | The rustc pass is debounced by about 300 ms, and a new save kills the running child. | Slice 2, §5 |
| Q6 | Split the work, query layer first. | This document |

## 2. The interface

`Query::of program` walks a parsed program and solves it, once. Every question after that
reads the solved store and costs no further inference:

| Method | Answers |
|---|---|
| `type_at offset` | The name under the offset, with its span, its type after solving, its effect row if it names a definition, and its mode if it names a parameter. |
| `type_of span` | The solved type of the expression with exactly that span: an argument, a branch, a whole call. The walk records one for every expression it visits (`Store::expressions`); a span no expression has answers `None`. Inline evaluation's lens on an argument reads this (#157). |
| `scope_at offset` | Every name visible at the offset, each with a `Scheme`. A top-level definition's scheme is its judged type generalised; a local's is monomorphic. Sorted by name. |
| `definition_of name` | The span of the top-level definition's name. |
| `lets` | The unascribed `let`-style bindings and their solved types: what inlay hints draw. |

The query holds the `Report` and the `Outcome` it was built from, both public, so a caller
that needs a definition's whole judgement (the language server's *write the inferred
signature* action) reads it from the same solve.

`Query::of` takes a program that is already settled. `voltaic_driver::settle_members` runs
before it in the language server, and stays the caller's job, because Lattice cannot depend
on the driver.

## 3. One table, generalised

`Store::locals ()` used to hold `(Span, Ty)` for every unascribed binding, and nothing else.
It now holds a `Local` for every name the walk binds or reads:

| `Site` | Recorded where |
|---|---|
| `Defined` | A function or method, at its name. |
| `Parameter` | A parameter of a function or a lambda. |
| `Let` | A binding whose pattern is a single name. `written` says whether it was ascribed. |
| `Matched` | Every other name a pattern binds: a `case` arm, `if … is`, a guard row, `for`, a comprehension's draw, `<-`. |
| `Reference` | Every identifier and path the walk looks up, with the type the lookup gave it. |

Each binder carries `visible`, the span it can be seen in: the definition for a parameter,
the enclosing block for a binding, the arm for a pattern, the lambda for a lambda parameter.
The walk's scope already knew which of these it was in; it now also carries the extent, so
recording one costs a field and not a second walk. A binding is in scope from the end of its
name to the end of its extent. A definition is in scope everywhere in its extent, so a
function can call itself and its later siblings.

The walk and its scope moved apart to make this fit: `Scope`, `bind_pattern` and `lookup`
are now `voltaic-lattice/vlt/scope.vlt`, because `generate.vlt`'s generated Rust stood at
1,484 lines, sixteen under the cap.

## 4. Known limits of this slice

- A name bound by a pattern Lattice does not model (the fall-through arm of `bind_pattern`,
  which knows the names but not their spans) is in scope for inference but not recorded, so
  `scope_at` does not list it.
- `scope_at` lists no constants: `Report::constants` has no spans and holds only published
  ones.
- An instance method is recorded and answers `type_at`, but `scope_at` and `definition_of`
  leave it out, because it is not a bare name.
- `type_at` takes the narrowest recorded span covering the offset. An offset between two
  names covers none, and the answer is `None`.

## 5. Slice 2: the check loop

### 5.1 Two passes

`voltaic_driver::check` is now two passes that can be run apart:

| | What it does | Ends with |
|---|---|---|
| `provisional path source` | parse, settle and solve through Lattice, lint, emit | a `Provisional`: the diagnostics so far, whether the file already failed, and the emitted Rust when it did not |
| `RustcPass::start provisional` | writes the emitted Rust to a scratch directory and **spawns** `rustc --emit=metadata`, stderr to a file | a running pass: `poll`, `wait` or `cancel` (kill) |

`check` is the first followed by `wait` on the second, and prints what it printed before.
The split exists so a long-lived caller can show the first pass at once and kill the second.

**What is provisional (Q2).** A Lattice conflict (`VLT1004`, `voltaic_driver::is_provisional`)
is a warning that waits for rustc. `confirmed lattice verdict` is what is shown once rustc
has answered: every other finding, plus the Lattice conflicts **only if rustc also failed**,
plus rustc's own. So a file is never shown clean before rustc says so, and a Lattice
conflict rustc does not share is cleared rather than left standing. The hard errors before
rustc are the parser's and the emitter's own refusals (`analysis.open`), which end the pass
with no Rust to compile, as Q2 recommended.

### 5.2 `voltaic check --watch`

```
voltaic check --watch <file.vlt> [--plain]
```

It watches the file's directory (not the file, for `watch.rs`'s reason: an editor's save
replaces the inode), for a change to a `.vlt`, a literate file or a `.vlt.sig`. Each save:

1. cancels whatever is pending or running for the previous save: the debounce is dropped
   and a running rustc is killed;
2. runs the provisional pass at once and prints `lattice: N finding(s), provisional (T ms)`
   with the findings;
3. 300 ms after that save, with no newer one, starts rustc, and prints
   `rustc: clean|failed (T ms)` with the confirmed findings when it answers.

Events that arrive within one 10 ms tick are one save, so an editor's write-then-rename
runs one pass and not three. `VOLTAIC_CHECK_DEBOUNCE_MS` overrides the 300, which is what
lets `crates/voltaic-cli/tests/check_watch.rs` make the cancellation test independent of
load. There is no daemon (Q4): the process that watches holds the driver, and ends with
ctrl-c.

### 5.3 The cache key (Q3)

`compile_dir`'s key (`cache.vlt`'s `cache_key`) now hashes, after the source and its
imported templates, every upstream sidecar the resolver can read: every `.vlt.sig` under
the file's own `vlt/` directory except its own, and every one under each workspace crate's
`vlt/` (`voltaic_driver::upstream_sidecars`), each as its canonical path and the BLAKE3 of
its content. That is a superset of what `upstream`, `upstream_requirements` and
`qualified_in` read, which is the safe direction: a sidecar that did not matter can only
cost a miss. A file outside a workspace and outside any `vlt/` directory has none, and its
key is what it was.

`crates/voltaic-driver/tests/sidecar_cache.rs` compiles a two-file crate in a scratch
workspace, changes the sidecar of the file the other imports, and asserts the importer
recompiles and the file whose sidecar changed does not.

**Doc 86 §8.5's bypass is gone (#570).** `gen` skipped the cache first because the key did
not cover upstream sidecars, and then, once it did, for two smaller reasons: an entry held
the Rust and the map but not the lint warnings `gen` prints, and the store lived in the
output tree, where `gen.rs` asserts no `.voltaic-cache` may be left. Both are fixed, and
`gen` now calls `voltaic_driver::emit_file_cached`:

- **The warnings are part of the entry.** `<key>.warnings` holds every diagnostic
  `emit_file` returned, one `d` line (severity, span, code) followed by `m`, `h`, `n` and
  `r` lines for its message, help, notes and related spans, escaped so a field is one line
  (`cache.vlt`'s `encode_warnings` / `decode_warnings`). The source text is not stored: it
  is in the key, so a hit re-reads it from the file it came from. An entry whose warnings
  file is missing or does not parse is a miss.
- **The store is outside the output.** `gen_cache_dir` picks `VOLTAIC_GEN_CACHE` if it is
  set, then `target/voltaic/gen` under the directory holding the output's `Cargo.lock`
  (doc 112 §4's convention, so `cargo clean` removes it), then `$XDG_CACHE_HOME/voltaic/gen`
  or `~/.cache/voltaic/gen`. `compile_dir`'s store is unchanged: it is a build script's
  `OUT_DIR`, which is cargo's to manage.
- **The key names the label.** `gen` labels each map with the source's path under the
  workspace root, so the key is the label, the source and its imported templates, the
  upstream sidecars and the compiler's fingerprint. Two outputs labelled differently never
  share an entry.

`crates/voltaic-cli/tests/gen.rs`'s `gen_reuses_the_cache_and_replays_its_warnings` proves a
hit by tampering with the stored Rust, and asserts the second run prints the same `VLT1001`
as the first.

### 5.4 Limits of this slice

- ~~The rustc pass is bare `rustc` on one file.~~ Since #571 a file inside a Cargo project
  gets the Cargo variant, §5.5. `voltaic check` (one-shot) is still bare `rustc`.
- Dependency sidecars (`dependency.vlt`'s rustdoc-derived ones) are not in the key; they
  are named by the dependency's version, so a different version is already a different
  file, but a regenerated one under the same name is not noticed.
- The latency, on the largest example and the compiler's largest file, is in
  `benchmarks/REPORT.md` *Check loop latency*. It is reported, never asserted.

### 5.5 The Cargo-project variant (#571)

Q5 recommended a warm `cargo check` for a file inside a Cargo project and bare `rustc` for a
lone file. `RustcPass::start_warm` is that choice, and `check --watch` and the language
server both start their second pass through it; `RustcPass::start`, which `voltaic check`
uses, is unchanged.

**Which files.** `voltaic_driver::cargo_project` climbs from the file to the first directory
holding a `Cargo.toml`. If that crate's `build.rs` calls `voltaic_driver::compile_dir` (the
layout `voltaic new` writes, and `examples/cargo-project/`), the file is that crate's, and
the pass runs `cargo check --message-format=short --color=never --quiet` there, warm on the
project's own `target/`. Anything else, including a crate generated by `gen` into a tracked
`src/`, keeps bare `rustc`: cargo would check the `src/` on disk, which is only as fresh as
the last `gen`, so its verdict could describe text that is gone. `VOLTAIC_CHECK_CARGO=0`
turns the variant off.

**Which messages.** cargo reports on the whole crate. A message is kept only if the
generated file it names has a `.rs.map` beside it whose source is this `.vlt` (the build
script's `OUT_DIR` files are named absolutely, so the map is found without guessing), and it
is remapped through that map with `remap_file`, then given the typestate help the rustc
pass gives. A message in another file is dropped: the verdict is this file's, and `failed`
counts only its own errors. A cargo that fails and names no file at all, a build script
refusing another `.vlt` for instance, is an error, so the provisional set stands, as it
does when rustc cannot be run.

**Short, not JSON.** Q5 said to reuse `cargo_check_command`'s JSON parser. That parser is
`voltaic-cli`'s and uses `serde_json`; the pass lives in the driver, which the seed compiles,
and doc 112 Q3 keeps the seed free of new dependencies. `--message-format=short` prints the
same `path:line:col: level[code]: message` lines `RustcMessage::parse` already reads for
the bare pass, and each message's line and column are all `remap_file` needs.

**What it reads.** cargo reads the file on disk. `check --watch` only ever checks a saved
file, and the language server starts the second pass on `didOpen` and `didSave` only (§6),
so the text on disk is the text the provisional pass judged. `check --watch` names the pass
it ran: `cargo check: clean (T ms)` instead of `rustc: …`. The language server keeps the
`rustc` source label, since the messages are rustc's either way.

`crates/voltaic-driver/tests/cargo_check.rs` stands cargo in with
`tests/cargo_check/fake-cargo.sh` through `CARGO`, and checks the four outcomes: an error in
this file, a clean run, an error only in another file, and a failure that names no file.
Killing the pass kills cargo; a `rustc` cargo has already started may finish on its own.

## 6. Slice 3: the language server publishes both passes

`voltaic-lsp/vlt/checks.vlt` is the same loop as §5.2, inside the server:

| Notification | Published at once | Then |
|---|---|---|
| `didOpen` | the provisional pass of the opened text | rustc on that text after the debounce |
| `didChange` | the provisional pass of the new text | any pending or running rustc pass for the document is cancelled: its verdict would describe text that is gone |
| `didSave` | the provisional pass of the saved text | rustc on it after the debounce, cancelling the previous one |
| `didClose` | nothing | the document's pass is cancelled |

Every publish replaces the document's whole set, as the protocol requires. The provisional
set is `voltaic_driver::provisional`'s, so it now includes the emitter's refusals, which
the old parse-and-lint set did not. Each diagnostic says where it came from in `source`:
`voltaic-lattice` for a Lattice conflict, `rustc` for rustc's, `voltaic` for the parser's,
the emitter's and the linter's. The verdict is `confirmed` (§5.1), so a Lattice conflict
rustc does not share disappears when rustc answers. If rustc cannot be run, the provisional
set stands.

One worker thread holds every pending and running pass, keyed by document, polls them every
10 ms and sends the verdict itself; the request loop never waits on rustc. Ending the server
kills any rustc still running. `initializationOptions.check.debounceMs` overrides the
300 ms.

`crates/voltaic-lsp/tests/check.rs` drives it over the protocol: a conflict is published
as `voltaic-lattice` first and confirmed with rustc's `E0308` after; a clean document is
published empty twice; and with a long debounce, a change and a save before rustc runs leave
exactly one verdict, the saved text's.

## 7. What remains of #39

Nothing of the ticket's three slices. Two narrower things were first recorded rather than
done, and both have since landed: §5.3's `gen` bypass is gone (#570), and §5.5 is the Cargo-project pass (#571).

## 8. Completion, references and rename (#41)

Industrial/voltaic#41's rulings (2026-12-06, amended 2026-12-12) were accepted as written.
All three requests are answered from one `Query`, built per request from the open text
after `settle_members_at`; the server keeps no resolver of its own (Q2).

### 8.1 Completion (`voltaic-lsp/vlt/complete.vlt`)

| Where the cursor is | Offered |
|---|---|
| after a name's start, or on nothing | `scope_at`: every local, parameter and top-level definition visible there, each with its type; plus the file's constants, `data` types and constructors |
| after `receiver.`, receiver typed as a `data` of the workspace | its record fields; its methods (receiver equations, `T::f`, inherent and class blocks); the members of every class it has an instance of in this file; the fields and methods `voltaic_driver::upstream` reads from the sidecars of the workspace crates the file imports |
| after `receiver.`, any other receiver | #316's `STD_METHODS` (`voltaic_emit::STD_METHODS`, now public), each marked *std method, from a partial list*, and the list `isIncomplete` |

The text under edit rarely parses: `x.` is not an expression. Completion tries the text as
it is, then with the partial word (and its `.`) removed, then with `()` in its place, and
answers from the first that parses. Positions before the cursor are the same in all three.

**Not offered**, as Q1 ruled: members of dependency types, which wait on #45's methods
slice; keywords, which the 2026-12-12 restatement of Q1 dropped. A member of a type
declared in **another file of the same crate** is not offered either: `upstream` clears
same-crate members (it keeps only their fallible shapes), and reading them is the same
change #45 makes for dependencies.

### 8.2 References and rename (`voltaic-lsp/vlt/rename.vlt`)

`Query` gained two methods (`voltaic-lattice/vlt/query.vlt`):

- `binder_at offset`: the binder of the name under the offset, itself if it is one;
- `uses_of binder`: the binder's span and every reference whose binder is it, so a
  shadowing `let` keeps its own uses (`crates/voltaic-lattice/tests/query.rs`).

A top-level definition's signature name is its binder, and its equation heads are not
recorded names, so the server adds each equation's head from the syntax tree. References
honour `includeDeclaration`.

Rename refuses, as a JSON-RPC `RequestFailed` error whose message is
`error[VLT07nn]: <reason>`:

| Code | New or old name | Refusal |
|---|---|---|
| `VLT0713` | one of the lexer's 38 keywords | ``"`data` is a keyword"`` |
| `VLT0713` | not exactly one identifier token | ``"`9lives` is not a name"`` |
| `VLT0714` | beginning `__vlt_`, either way | generated by the compiler |
| `VLT0714` | a specialised template (a signature with a class bound) renamed so that its copies' names, `__vlt_<template>_<constructor>` (doc 103 §3.3), could be spelled by another template's | the copies would collide, which is `VLT0708` at the next build |
| `VLT0715` | already in scope at the binder | ``"`counted` is already in scope here"`` |
| `VLT0716` | the old name is also written where Lattice does not read it (a verbatim macro body, a `rust` block) | renaming would miss a use |
| `VLT0716` | the old name is published in the file's `.vlt.sig` and another `.vlt` of the workspace imports it | the rename cannot edit that file |

The `VLT0716` rows are not in Q4's list and are the ones the slices found. `{(total sq)}`
inside a `println!` was the first: Lattice did not walk an interpolation or a macro
argument, so an edit set built from `uses_of` would have left it behind. Since #567
Lattice records those uses (`voltaic-lattice/vlt/scope.vlt`'s `mention`), so they are
renamed with the rest. The server still lexes the document and refuses when the name
appears as an identifier no recorded name covers, inside a `{…}` hole of a string that
no recorded name covers, or anywhere in a verbatim macro body or a `rust` block. A name
after a `.` is a field or method, not a use, and does not count. Plain text in a string is
not a use either.

**Q4 is done.** A rename refusal is a protocol error, not a build diagnostic, so `tests/ui`
(which builds programs) cannot hold it. Its corpus is
`crates/voltaic-lsp/tests/rename/vlt/` instead: each case is a `.vlt`, a `.rename` (the
text the cursor follows, then the new name) and the `.stderr` the server answers, run by
`crates/voltaic-lsp/tests/rename_refusals.rs`, and `code_coverage.rs` reads that
directory as a fifth corpus so VLT0713–VLT0716 are reached like every other code.

### 8.3 Tests

`crates/voltaic-lsp/tests/navigate.rs`, over the protocol, on `tests/navigate/shapes.vlt`:
the members after a workspace receiver (a field, a method, a class member) and no `std`
method; the partial `std` table after a `Vec`; the names in scope inside a body and not a
sibling's parameter; references with and without the declaration; a rename that edits a
signature, an equation head and two calls; and each refusal.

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

**Doc 86 §8.5's bypass stays, for a different reason than the one it gave.** `gen` skipped
the cache because the key did not cover upstream sidecars, which is no longer true. It
still skips it because a cached entry holds the Rust and the map and not the lint warnings
`gen` prints, and because `gen.rs` asserts that no `.voltaic-cache` is left in its output.
Routing `gen` through the cache needs the store moved out of the output tree and the
warnings stored with the entry; that is not this slice.

### 5.4 Limits of this slice

- The rustc pass is bare `rustc` on one file, as `voltaic check` is. Q5's warm
  `cargo check --message-format=json` for a file inside a Cargo project is not wired in;
  `voltaic cargo-check` remains the crate-wide answer.
- Dependency sidecars (`dependency.vlt`'s rustdoc-derived ones) are not in the key; they
  are named by the dependency's version, so a different version is already a different
  file, but a regenerated one under the same name is not noticed.
- The latency, on the largest example and the compiler's largest file, is in
  `benchmarks/REPORT.md` *Check loop latency*. It is reported, never asserted.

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

Nothing of the ticket's three slices. Two narrower things are recorded above rather than
done: §5.3's `gen` bypass, and §5.4's Cargo-project rustc pass.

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

Rename refuses, as a JSON-RPC `RequestFailed` error with the reason:

| New or old name | Refusal |
|---|---|
| one of the lexer's 38 keywords | ``"`data` is a keyword"`` |
| beginning `__vlt_`, either way | generated by the compiler |
| not exactly one identifier token | ``"`9lives` is not a name"`` |
| already in scope at the binder | ``"`counted` is already in scope here"`` |
| the old name is also written where Lattice does not walk (a string interpolation, a macro argument, a `rust` block) | renaming would miss a use |

The last row is not in Q4's list and is the one this slice found: `{(total sq)}` inside a
`println!` is not a reference Lattice records, so an edit set built from `uses_of` would
leave it behind and the program would stop compiling. The server lexes the document and
refuses when the name appears as an identifier no recorded name covers, or as a word in a
string. A name after a `.` is a field or method, not a use, and does not count. This also
covers Q4's *names inside a `rust` block*.

**Not done of Q4.** A VLT code and a `tests/ui` fixture per refusal: a rename refusal is
a protocol error, not a build diagnostic, so `tests/ui` (which builds programs) cannot hold
it and `code_coverage.rs` would fail a declared code no UI case reaches. The refusals are
pinned by `crates/voltaic-lsp/tests/navigate.rs` instead, and VLT0713–VLT0716 stay unused.
Also not done: refusing a name exported through `.vlt.sig` and used by another crate, and
#22's specialisation copy names (generated with a `__vlt_` prefix are refused already).

### 8.3 Tests

`crates/voltaic-lsp/tests/navigate.rs`, over the protocol, on `tests/navigate/shapes.vlt`:
the members after a workspace receiver (a field, a method, a class member) and no `std`
method; the partial `std` table after a `Vec`; the names in scope inside a body and not a
sibling's parameter; references with and without the declaration; a rename that edits a
signature, an equation head and two calls; and each refusal.

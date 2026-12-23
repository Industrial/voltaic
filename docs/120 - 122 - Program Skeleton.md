# 120 — Plan 122: The program skeleton

Industrial/voltaic#50. Doc 89 row 122. Written 2026-12-19.

For every function, `voltaic build` writes a **skeleton** beside the generated Rust: the
tree of binds, calls, branches, loops and closures in its body, with `.vlt` spans and the
callee of every call, as versioned JSON. `voltaic explain <fn>` prints one. Nothing in the
skeleton, and nothing in the compiler, names a library: a library that describes a program
as a value reads the skeleton to see inside the closures it is handed.

## 1. Rulings this plan implements

The owner accepted every recommendation of the 2026-12-12 triage update on #50, with one
change (Q7).

| Q | Ruling | Where |
|---|---|---|
| 1 | Six node kinds, each with a `.vlt` span; `call` carries `callee`, `via` and its arguments | §2 |
| 2 | A callee outside the crate that cannot be resolved is recorded as written, `"resolved": false` | §3 |
| 3 | A top-level `"skeleton": 1`; new fields only add | §2 |
| 4 | Built **after** specialisation, recording the origin of a copy | §4 |
| 5 | An uncommitted build output, `<file>.skel.json`; never folded into `.vlt.sig` | §5 |
| 6 | The command is `voltaic explain <fn>` | §6 |
| 7 | Measured once on Voltaic's own corpus (`examples/`, `tests/`, the compiler's `.vlt`) | §7 |
| 8 | `--json` shared with #38 if it exists. It does not, so `explain` has its own `--json` | §6 |

## 2. The schema

```json
{ "skeleton": 1, "file": "tests/skeleton/shapes.vlt.md", "functions": [
  { "name": "main", "file": "…", "span": {…}, "origin": {…}?, "body": [ node, … ] } ] }
```

A **span** is `{"line", "column", "end_line", "end_column"}`, 1-based, in the `.vlt`. It is
`null` only for code that is not in this file: a template imported from another crate's
published section is re-parsed past the end of the file (`publish::inject`), so its offsets
name no line here. `origin.from` says where it came from instead.

Every node has `kind` and `span`. The six kinds:

| kind | carries |
|---|---|
| `bind` | `form` (`let`, `arrow` for `<-`, `draw`, `fn` for a local function), `names`, `value` (nodes), and `method` when an `arrow` binds through a named method (`and_then`, `flat_map`, `?`, `await`) |
| `call` | `callee` (as written, or `null`), `via`, `resolved`, `arguments` (one node list per argument); `receiver` for a method; `path` when an `import` gives the callee a longer name; `through` (the local name) when `callee` is `null`; `target` when the callee is an expression; `instance` when the callee is a specialised copy |
| `branch` | `condition` (nodes), `arms` (each `{span, nodes}`) |
| `loop` | `form` (`for`, `loop`, `comprehension`), `source`, `body` |
| `closure` | `params`, `body` |
| `unknown` | `reason` |

**`via`** is one of four values, and RQ 2 is answered by the last two:

- `direct`: a name or path that is not a local; `resolved` is `true` when the file defines
  it or an imported dependency signature (doc 112) declares it;
- `method`: `x.m args` or `.m args x`; `resolved` is `true` when some declared member,
  the file's or a dependency's, has that name;
- `value`: a call through a local binding, or through an expression. `callee` is `null`;
- `argument`: a call through a parameter, the higher-order case. `callee` is `null`.

A `value` or `argument` call is **never guessed**: the skeleton says which local the
function came through and stops there.

**What is transparent.** Operators, literals, tuples, records, field reads, ascriptions and
the application of a **constructor** (a callee whose last segment starts with a capital,
`Some x`, `probe::Shape`) produce no node of their own; the nodes inside them are kept, in
order. A user operator is a `call` to the function it names. A macro is a `call` with
`callee` `"name!"`, `via` `direct` and `resolved` `false`, because nothing declares it.

**What is unknown.** A part the compiler cannot see through is an `unknown` node with a span,
never dropped: inline Rust (`rust …`), a macro body Voltaic does not parse, and a `do` block
no instance was resolved for.

**Versioning.** `"skeleton": 1` is the major version. A consumer refuses a value it does not
know. A field is only ever added, never renamed or retyped, within a version.

## 3. Callees outside the crate

Q2, as ruled: before #45 a callee outside the crate was written as spelled with
`"resolved": false`. With #45's imported signatures in `target/voltaic/sigs/`, a call into a
dependency the file imports is `"resolved": true` and carries `path`, the full path its
import names (`read` → `probe::parse`). No schema change was needed, which was the point of
the ruling. `std` is still unresolved until 45f.

## 4. After specialisation

The skeleton is built from the program **after** `analyse_with`: plain `do` blocks are
already resolved to an instance (#22), templates are replaced by their copies, and the
lowerings have run. So it describes the code that runs.

A copy is a function named `__vlt_<template>_<instance>`. It carries
`origin: {"template", "instance", "from"}`, where `from` is the path of the `import` that
brought the template in, or `"local"`. A call to a copy carries the same object as
`instance`. The template names are taken from the program **before** analysis, because
specialisation removes the templates. `voltaic explain both` therefore prints every copy of
`both` (`tests/skeleton/specialised.txt`).

## 5. Where it lives

`voltaic build <file>.vlt` writes `<output-stem>.skel.json` beside the `.vrs`, after the
analysis and before the emitter. It is derived, large (§7) and not reviewed, so it is not
committed: `.gitignore` has `*.skel.json`. The goldens under `tests/skeleton/` are therefore
named `.json`.

**`gen` writes it too (2026-12-20).** `gen` goes through the driver, which cannot render
JSON without giving `voltaic-seed` a `serde_json` dependency, and re-analysing in the CLI
would pay for every file twice. So the driver takes the JSON from its caller:
`voltaic_driver::Artifact` is a class with two members, `names` (called on the program as
parsed, which is where the template names live) and `artifact` (called after the analysis
and before the verifier lowering, the point `build` writes it at). `emit_file_beside` calls
them, and `emit_file_cached` stores the text with the cache entry as `<key>.artifact`, so a
hit writes the same skeleton a miss did (doc 109 §5.3). `voltaic-cli`'s `Skeletons` is the
one instance; it renders `skeleton_of` with `serde_json`, which the CLI already has.

`gen` writes `<rel>.skel.json` beside each `<rel>.rs`, unchanged bytes not rewritten, and
the sweep removes it with the `.rs` when the `.vlt` goes (`orphans`). It is not part of the
tally and `--check` neither writes nor asks for it: the skeleton is derived and uncommitted,
so a missing one is not drift. `crates/voltaic-cli/tests/gen.rs` lists it in
`GEN_MIRRORED` and asserts a cache hit writes it unchanged.

### 5.1 The MCP tool

`voltaic-mcp` serves the skeleton as `voltaic_skeleton {path, name?}`, returning
`{skeleton, functions}`, the document `explain --json` prints; no `name` is `--all`. The
tool **runs the `voltaic` binary** (`VOLTAIC`, then beside the server, then `PATH`) rather
than linking the extractor, because the extractor is `voltaic-cli`'s and `voltaic-cli` is a
binary. Moving it into `voltaic-mcp` would make `voltaic-cli` depend on a crate that is
`publish = false` (docs/RELEASING.md), and moving it into a published library would give the
seed `serde_json`. Both binaries are built and installed together (`flake.nix`), so the
sibling lookup is the normal case. `crates/voltaic-mcp/tests/tools.rs` and `session.rs`
cover it. The schema reference for users is the book's *The program skeleton* page
(`www/src/reference/skeleton.md`).

## 6. `voltaic explain`

```
voltaic explain <fn> [<path>…] [--json]
voltaic explain --all [<path>…] [--json]
```

Paths default to `.`; a directory is searched for `.vlt`, and a file under it that does not
parse is skipped (a file named on the command line that does not parse is an error).
`<fn>` matches a function's name, `Type::method`, or the template a copy was made from. The
outline prints one line per node with its `line:column`; `--json` prints
`{"skeleton": 1, "functions": [...]}`. `--all` selects every function, which is how §7 was
measured. `explain` reads the imported dependency signatures the same way `sig` does
(doc 112 §5).

## 6.1 `--json` on the judging commands (shared with #38)

`build`, `check`, `fmt`, `gen` and `cargo-check` accept `--json`. Stdout then holds exactly
one document and stderr nothing:

```
{"schema": 1, "diagnostics": [{code, severity, message, path, line, column,
                               end_line, end_column, notes, help?}]}
```

The fields are `voltaic-mcp`'s `Diagnostic` (code, severity, message, path, line, column,
help) plus the end of the span and the notes, so the two front ends agree and a consumer
refuses an unknown `schema`; new fields only add. Lines and columns are 1-based, columns
count characters. `crates/voltaic-cli/vlt/diagnostics_json.vlt.md` builds it from
`voltaic_diag::Diagnostic` in the CLI, because `serde_json` is the CLI's and the seed must
not take it. A command that fails still prints the document and exits non-zero; an I/O error
(an unreadable file) stays a text message on stderr.

Findings that are not source diagnostics get their own key: `fmt --check --json` adds
`unformatted` (paths), `gen --json` adds `out_of_date` (paths, non-empty only under
`--check`), `cargo-check --json` adds `other` (rustc messages with no span). Warnings are
in `diagnostics` with severity `warning`. `sig --json` is unchanged: it lists judgements,
not diagnostics. `watch` and `lean` stay out, as the #38 ruling says.
`crates/voltaic-cli/tests/diagnostics_json.rs` covers it.

**#38 finished this.** The shape moved into `voltaic-diag` as `Wire`, which the MCP server
now builds its diagnostics from too, and `eval`, `lean`, `ts`, `lift`, `migrate` and `new`
take `--json`. `docs/JSON_OUTPUT.md` is the schema's page and supersedes the list above;
`lean` is in after all, because with `--json` it reports what it could not model as data.

## 7. The measurement (Q7)

Run once on 2026-12-19, `voltaic explain --all --json`, debug build. *Fully static* means a
function with no `unknown` node and no call whose callee is `null`.

| corpus | files | functions | fully static | calls | direct calls resolved | unknown |
|---|---|---|---|---|---|---|
| `examples/` | 86 | 456 | 434 (95.2%) | 1,401 | 462 / 997 | 13 |
| `tests/`, `crates/voltaic-cli/tests/` | 415 | 1,156 | 1,085 (93.9%) | 1,949 | — | 28 |
| the compiler's `crates/*/vlt` | 201 | 3,288 | 3,182 (96.8%) | 30,496 | 5,059 / 11,429 | 2 |

- **What is opaque is small and named.** In `examples/`: 9 macro bodies, 4 inline Rust, 15
  calls through a value and 10 through an argument. In the tests, 21 macro bodies, 3 inline Rust and 4
  `do` blocks no instance was resolved for. In the compiler, 2 macro bodies and 200
  calls through a local.
- **Resolution is low for one reason.** Most unresolved calls are methods on `std` types and
  `std` functions (`len`, `iter`, `push`, `println!`); 62% of the compiler's calls are
  methods. That is 45f's job (`std` signatures), not the skeleton's.
- **Cost (RQ 5).** The compiler's skeleton is 25.4 MB of pretty-printed JSON over 201 files,
  and computing it took 16.3 s in a debug build, analysis included; `examples/` is 0.8 MB.
  That size is the reason for Q5's ruling.

## 8. Gates

`crates/voltaic-cli/tests/skeleton.rs`:

- `build` writes `shapes.skel.json`, identical across two builds, equal to `shapes.json`;
- `explain main` prints `shapes.txt`; `explain both examples/specialised.vlt.md` prints
  `specialised.txt`; an unknown name is refused;
- every function in `examples/` has a span and a body, every node is one of the six kinds
  with a span, and every call names `callee` and `via`.

## 9. What is left on #50

- ~~`gen` writing the skeleton (§5).~~ Done 2026-12-20.
- ~~The MCP tool and the book page with the schema reference (the ticket's wave 3).~~ Done
  2026-12-20, §5.1.
- ~~Sharing `--json` with #38.~~ Done 2026-12-20, §6.1. Nothing is left on #50.

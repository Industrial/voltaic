# 137 — Plan 139: Literate everything

Industrial/voltaic#488. Every Voltaic source file in the repository becomes a literate
`.vlt.md` file: the compiler's own crates, the examples and the test corpora. Doc 110 - 112
built the front end. This plan is what it takes for the repository to be written in it.

It lands in two phases. **Phase 1 is this document and the infrastructure**: a tree that
holds both `.vlt` and `.vlt.md` builds, bootstraps from the seed and passes every gate, and
one crate, one example and one fixture are converted to prove it. **Phase 2 is the
conversion itself**, which §8 orders and splits. Phase 1 stops short of it on purpose: other
branches were editing many `.vlt` files while it was written, and a rename of all of them
conflicts with every one.

## 1. Rulings this plan implements

The owner ruled on #488 on 2026-12-22.

| # | Ruling | Where it lands |
|---|---|---|
| 1 | Prose explains what the code in the file does and how its pieces fit | §4 |
| 2 | Design reasoning and history stay in `docs/`; prose links to the section instead of restating it | §4 |
| 3 | A gate checks that every link resolves | §4.2, `crates/voltaic-cli/tests/prose.rs` |
| 4 | `no_comments.rs` becomes: no `--` comment inside a code block | §4.3 |
| 5 | Everything converts: `crates/*/vlt/**`, `examples/`, the test corpora | §5, §8 |
| 6 | Except the fixtures that must stay `.vlt` to test plain `.vlt` itself | §5.3 |

The ticket's own criterion is kept as the test of a conversion: **the generated Rust of a
file is byte-identical before and after, apart from the added doc comments.**
`tools/literate/convert.sh --verify` checks exactly that, per file (§7).

## 2. What the mixed tree needed

Doc 110 - 112 made `build`, `check`, `watch`, `gen`, `fmt`, `sig` and the seed read a
`.vlt.md`. That was enough for one literate example. It was not enough for a crate, and
converting `voltaic-dap` found why.

### 2.1 A literate file's siblings could not see it

Cross-file resolution reads sidecars and sibling sources, and every lookup was spelled
`.vlt`:

| Where | What it missed | Change |
|---|---|---|
| `resolve::gather` | `foo.vlt.md.sig` was not a sidecar, so nothing a literate file published reached another file | `literate::is_sidecar` |
| `resolve::gather_sources`, `unpublished::gather` | a literate file with no sidecar was not read for its fallible functions | `literate::is_voltaic`, and the text goes through `voltaic_text` |
| `resolve::qualify`, `python.vlt` | the module name was the file name minus `.vlt.sig` | `literate::sidecar_stem` |
| `publish::upstream_home`, `publish::sibling` | an imported template's home was `<module>.vlt.sig` or `<module>.vlt` | the literate name is tried second |
| `names::crate_names`, `names::dependency_names` | a crate's names came from its `.vlt` files and from `lib.vlt` | both read either suffix |

`is_voltaic`, `is_sidecar` and `sidecar_stem` are three small functions in
`crates/voltaic-driver/vlt/literate.vlt.md`, exported from the crate, so there is one place
that knows the suffixes.

### 2.2 A bug in what had shipped

`names::resolve_names` read the file and lexed it as Voltaic. For a `.vlt.md` that is
Markdown, the lex failed, and the function returned nothing. So **a literate file resolved
no name it had not imported**, and the ambiguity diagnostic `VLT0501` could not fire in
one. `crates/voltaic-cli/tests/ui/ambiguous_name.vlt.md` is the fixture that showed it: it
built, where a UI case must be refused. The text now goes through `voltaic_text` first.

The same raw read was in five `voltaic sig` modes (`--require-signatures`, `--deny`,
`--why`, `--json`, `--verify`), in `voltaic ts`, and in the MCP server's `voltaic_build`,
`voltaic_check` and `voltaic_source_map` tools. `voltaic_build` also named its output
`tour.vlt.vrs`. All are fixed, and `sig` now gathers `.vlt.md` from a directory argument.

### 2.3 Sidecar naming

**A literate file's sidecar is `foo.vlt.md.sig`.** The rule is the one doc 98 gave and
doc 110 - 112 §5 kept: a sidecar is its source's path with `.sig` added. The alternative,
keeping `foo.vlt.sig` beside a `foo.vlt.md`, would have needed no resolver change, but it
makes the sidecar's name a function of the module rather than of the file, and three
readers (`sig_command::sidecar_path`, `resolve::own_sidecar`, the LSP's rename) build the
name by appending.

`prose.rs` refuses a `foo.vlt.sig` left beside a `foo.vlt.md`, and a `foo.vlt` left beside
it, so a half-finished conversion cannot be committed.

### 2.4 The seed

The blob read `.vlt.md` already; what it did not have is §2.1 and §2.2, and the seed is
what compiles a crate's siblings on a clean clone. **The refreshed blob lands in the commit
before the first crate converts**, which is AGENTS.md's rule for a surface the seed cannot
read, applied to a tree the seed cannot resolve.

The previous blob (sha256 `61b40ba7cd1a291eacf203781dac378c71e6c37c5c08ea125ff319493009b14a`)
bootstrapped the tree carrying §2.1, §2.2 and §2.5, which built the committed blob (sha256
`de0e528d0679628ede349c5dab0cf40e6dd9295805ab563c1dc57e2b34f3f16f`, 3,505,583 bytes). That
blob bootstrapped the tree with `voltaic-dap` converted, and the blob built from that is
byte-identical to it: the fixpoint, in one step.

The preparation of §8 (the translation moved into `voltaic-lexer`, nine files split) was
rebased onto the 3.1.0 bug batch and refreshed the blob once more: the batch's blob
(sha256 `529b37b3148494235a7ce083e271deb3a0e7ffe9630d24dd910616f6faf08d68`) bootstrapped
the prepared tree, which built the committed blob (sha256
`db0af658e4722a4c824cbaa688a767a89650838f399b7c61d7f6159656cfceab`, 3,506,556 bytes), and
the blob built from the tree that one bootstrapped is byte-identical to it.

The conversion itself needs **no further refresh**: a crate's `.vlt.md` uses no syntax and
no lookup the committed blob lacks, and prose is doc comments, which do not reach the
WebAssembly. The integrator runs `cargo test -p voltaic-seed` after the last crate, and
refreshes only if `blob` or `fixpoint` says the bytes moved.

### 2.5 A doc comment with an empty line under it

The translation kept every line where it was, so the fence that opens a block was an
empty line between the prose above it and the item below. In Rust that is a `///`, an
empty line, and an item: clippy's `empty_line_after_doc_comments`, which `-D warnings`
makes an error. One literate example never met it, because a golden is not linted. A crate
is.

`translate` now writes a `-- |` run flush against its item: the run's trailing blank
lines and the fence line go above the run. The line count is the same and every code line
keeps its line, which is the property diagnostics rest on (doc 110 - 112 §2); a prose line
may sit a line or two lower than in the Markdown, and nothing reports against a prose
line. This changes what an existing literate file builds to, by blank lines only:
`tests/golden/literate.vrs` lost three.

### 2.6 A page in a project that a build script compiles

`voltaic new`'s `main.rs` brings the generated Rust in with `include!` inside
`mod app { … }`, and rustc refuses an inner doc comment there (E0753). A page's
introduction is exactly that, so the first literate template did not build: the created
project failed at `cargo test`.

`voltaic_driver::compile_dir`, the entry a `build.rs` calls, now writes the leading
`-- !` run as plain comments. `compile_dir_with`, which the seed uses to
write real module files, keeps `//!`. A plain `.vlt` opening with `-- !` had the same
fate in a project, and is fixed with it.

## 3. Every gate and tool that names `.vlt`

*Done* is in this phase. *Phase 2* names the step of §8 that changes it. A gate marked
*unaffected* reads the generated `.rs`, which keeps its name: `maps.vlt.md` generates
`maps.rs`.

### 3.1 The bootstrap chain

| Gate or tool | Reads | State |
|---|---|---|
| `seed/GENERATION` | crate names, not files | unaffected; no column is added, since a crate may be mixed |
| `bootstrap.sh` | a crate's `vlt/` directory, through the blob | unaffected; the blob gathers both suffixes |
| `crates/voltaic-seed/tests/bootstrap.rs`, `fixpoint.rs`, `seed.rs` | directories, and `git ls-files` for the clean clone | unaffected |
| `crates/voltaic-seed/tests/across_the_turn.rs` | `examples/*.vlt` staged beside their goldens | done: a literate example is staged under its own name |
| `crates/voltaic-cli/tests/port.rs` | every source under `vlt/`, paired with its `.rs` | done: `collect`, `pairs_of`, `generate`, the mirror check and the hatch scan take both |
| `HATCH_ALLOWED` in `port.rs` | five `.vlt` paths | re-pointed by the tool when one of the five converts (§7) |
| `crates/voltaic-cli/tests/conformance.rs`, `generation_headers.rs` | generated `.rs` and prose | unaffected; the prose that says *"their `.vlt`"* is reworded at step 6 |
| `tools/port/port.sh` | `find … -name '*.vlt'` | retired at step 6; it ported crates from Rust and every crate is ported |

### 3.2 The gates over the compiler's own source

| Gate | State |
|---|---|
| `no_comments.rs` | done, §4.3 |
| `prose.rs` | new, §4.2 |
| `directory_structure.rs`, `line_cap.rs` | unaffected, but see §9.2 on the cap |
| `grammar_inventory.rs` | done: a citation may end `.vlt.md`. `docs/GRAMMAR.md`'s rows are re-pointed by the tool |
| `sidecars_current.rs` | done: sources and sidecars of both suffixes |
| `require_signatures.rs`, `signature_pass.rs`, `annotate_before_emit.rs`, `classify_corpus.rs`, `inferred.rs` (compiler half), `keyword_usage.rs` | done: both suffixes, and the text is translated before it is scanned |
| `crates/voltaic-driver/tests/std_receivers.rs` | done |
| `crates/voltaic-lattice/tests/instantiate.rs`, `kinds.rs` (corpus halves) | done: they read a page through `voltaic_lexer::voltaic_text` (§8, step 2) |
| `moon_project_graph.rs` and every crate's `dependency_sources` | done: the sidecar glob is `vlt/**/*.sig`, which matches both names |
| each `Cargo.toml`'s `include`, `scripts/validate-crate-packaging.sh` | done: `"vlt/**/*.vlt.md"` beside `"vlt/**/*.vlt"` |
| `vlt-fmt.sh`, and the `:vlt-format` inputs in `moon.yml` | done: every tracked `.vlt.md` is formatted, less the three literate fixture directories and the one `check` fixture the script names |
| Tests that name one compiler file (`keyword_usage.rs`, `status.rs`, `migrate.rs`, `migration_guide.rs`, `failing_command.rs`, `cursor_modes.rs`, `holes.rs`, `mcp/tests/reference.rs`, `EXEMPT` and `EXCLUDED` lists) | re-pointed by the tool, which rewrites the path wherever it is tracked (§7) |

### 3.3 The corpora

| Gate | Corpus | State |
|---|---|---|
| `examples.rs`, `run.rs`, `ui.rs` | `examples/`, `tests/run`, `tests/ui` | done since doc 110 - 112 (`is_source`, `beside`, `has_source`) |
| `generated_snapshot.rs` | every source outside `examples/` and `vlt/` | done; the snapshot gained the nine literate fixtures it had been skipping |
| `book.rs` | `www/src/language/*.md` | done, §5.2 |
| `fmt_roundtrip.rs`, `rustc_oracle.rs`, `tree_sitter.rs`, `editors.rs`, `construct_coverage/corpus.rs`, `copy_size.rs`, `inferred.rs` (examples half), `explain.rs`, `lint.rs`, `kani.rs`, `laws.rs`, `provide.rs`, `refine.rs`, `sig_json.rs` | their own directories | done. `support.rs` holds what they share: `is_source`, `sources_in`, `sources_under`, `source_text`, `stem`, `beside`, `has_source` and `plain` |
| `crates/voltaic-fmt/tests/*.rs`, `crates/voltaic-lexer/tests/indentation_round_trip.rs`, `crates/voltaic-fuzz/tests/sweep.rs`, `crates/voltaic-bench`, `crates/voltaic-driver/tests/{refine_cache,specialise}.rs`, `crates/voltaic-lsp/tests/holes.rs` | `examples/` and fixtures, below the driver | done, through `voltaic_lexer` |
| `scripts/probes.sh`, `scripts/kani-nightly.sh` | `tests/probes`, `tests/refine` | done |
| `status.rs`, `mcp/tests/reference.rs` | counts and citations of `examples/*.vlt` | `status.rs` counts both suffixes everywhere it counts; the MCP reference is regenerated by the integrator |
| A harness that names its fixtures one by one (`fixture("shape.vlt")`, the cross-file workspaces under `crates/voltaic-cli/tests/`, the LSP's position-pinned cases) | a handful of named files | edited by hand, by the agent that converts the directory (§8.3) |

A literate fixture that a tool can only read as Voltaic is handed over as its
translation: `support::plain` writes it to a scratch `.vlt` of the same stem.

`tree_sitter.rs` and `editors.rs` are the two that could not simply widen a filter:
`tree-sitter parse` and an editor read a file, and a `.vlt.md` is Markdown. Both are given
the translation.

### 3.4 Tools a user runs

| Tool | State |
|---|---|
| `voltaic build`, `check`, `watch`, `gen`, `fmt`, `hash`, `explain` | done since doc 110 - 112 |
| `voltaic sig`, `voltaic ts`, `voltaic check --watch` (sidecar events) | done, §2.2 |
| The LSP | document sync is #489, shipped. `rename` now reads literate siblings and their sidecars |
| The MCP server | done, §2.2. Its reference pages cite `examples/*.vlt` and are regenerated by the integrator after step 4 |
| `voltaic dap` | done: a breakpoint in a `.vlt.md` is a Voltaic breakpoint, and its map is found by the stem |
| `voltaic new` | done, by the owner's ruling (§9.5): a project starts as `src/app.vlt.md`, and `voltaic new --plain` writes `src/app.vlt`. `build.rs` does not change, since `compile_dir` reads both and the output is `app.rs` either way. `new_project.rs` holds the two programs of the template to building the same Rust |
| `voltaic lift` | writes `.vlt`, and keeps doing so. Phase 2, step 6 lets `-o page.vlt.md` wrap the result in a page; the default does not change in a minor release |
| `voltaic migrate` and its rewriters (`--headers`, `--it`, `--members`, `--receivers`, `--simplify`, `--imports`, `--propagate`) | not converted. They rewrite source of a retired spelling in place, and every such file in the tree is a `.vlt` that stays one (§5.3) |
| Editors | no grammar change (doc 110 - 112 ruling 8). The VS Code extension already activates on `**/*.vlt.md`; `editors/README.md` gains the note that the compiler's source is Markdown |

## 4. The prose standard

### 4.1 What a page says

A page **explains what the code in the file does and how its pieces fit**. A reader who
has the page open should not need the code to learn the file's job, its main types, and
which function calls which.

- **It opens with a `# ` heading and an introduction.** The heading names the concern, not
  the file: `# Framed messages`, not `# wire`. The introduction is the module's
  documentation in the generated Rust (`//!`).
- **Prose between two blocks documents the item that opens the next block** (doc
  110 - 112 §3), so a block starts at the item its prose is about. A block is a run of
  whole top-level items.
- **It states behaviour, in the present tense.** What a function returns, what a type
  holds, what order things happen in.
- **It does not argue.** Why a design was chosen, what was tried first, and which plan
  changed it are in `docs/`, and the page links to the section:
  `[doc 127 §4.3](<../../../docs/127 - 129 - Source Debugging.md#43-stepping>)`. The angle
  brackets are what let a Markdown link hold the spaces in a document's name.
- **It names no plan, date or issue in passing.** A link is the citation.

`crates/voltaic-dap/vlt/` is the worked example, five files. A fixture's page is shorter:
a heading and one paragraph saying what the fixture is for.

Prose is also where the claims in the old comments get checked, because converting means
reading them. `examples/coalesce.vlt` said its fallback *"lowers to a `match`"* and is
*"only evaluated when taken"*; the golden beside it shows `unwrap_or(expensive())`. The
page says what the program does (§9.3).

### 4.2 What is gated

`crates/voltaic-cli/tests/prose.rs`:

- **`every_link_in_the_prose_resolves`**, over every `.vlt.md` in the repository. A relative
  link names a file that exists. A `#fragment` on a Markdown target names a heading in it,
  by the anchor GitHub gives the heading. Links to `http(s)://` are not fetched.
- **`every_held_page_opens_with_a_heading_and_an_introduction`**, over the compiler's
  source and `examples/`. It also refuses the placeholder the tool leaves (§7), so a crate
  is committed with its prose written.
- **`no_literate_source_keeps_a_plain_sidecar_or_a_plain_twin`** (§2.3).

Nothing gates whether prose is *true*. A page can go stale as a comment could; what
changed is that the reasoning, the part that dates fastest, is no longer in it.

### 4.3 No comments in code

`no_comments.rs` keeps plan 91's rule and narrows where it looks: **no line inside a
`voltaic` block of the compiler's source starts with `--`**. In a `.vlt` the whole file is
the block, so an unconverted crate is held to exactly what it was. The rule is about the
compiler's source; an example or a fixture may keep a comment inside a body, where prose
cannot reach.

## 5. The corpora

### 5.1 Names

A source's expectations are named for its **stem**, and do not move:

| Source | Beside it |
|---|---|
| `examples/tour.vlt.md` | `examples/tour.stdout`, `tests/golden/tour.vrs` |
| `tests/ui/case.vlt.md` | `tests/ui/case.stderr` |
| `crates/x/vlt/maps.vlt.md` | `crates/x/vlt/maps.vlt.md.sig`, `crates/x/src/maps.rs` |

A golden changes by its doc comments. A `.stderr` changes twice over: the file is named
`case.vlt.md`, and every line number moves down by the page's heading and introduction.
`VOLTAIC_UPDATE=1` on `examples`, `ui` and `generated_snapshot` rewrites all three.

### 5.2 The book

A page under `www/src/language/` includes an example inside a `voltaic` fence. A literate
example is Markdown, so it is included **whole and outside any fence**:

```
{{#include ../../../examples/coalesce.vlt.md:2:}}
```

`:2:` is mdBook's line range and leaves the example's own heading behind, since the page
has one. `book.rs` holds such an include to what it holds a fenced one: the example
exists, has a golden, and builds. `www/src/language/errors.md` is the first.

### 5.3 What stays `.vlt`

333 of the 1,599 remaining files stay, each because the file's plainness is what the test
is about. `tools/literate/stay.txt` is the list as the tool reads it:

| Files | Why |
|---|---|
| `crates/voltaic-cli/tests/migrate/**` (143) | inputs and outputs of `voltaic migrate`, most in a retired spelling the current front end refuses |
| `crates/voltaic-fmt/tests/fmt/**` (126), `docs/canonical/*.vlt`, `tests/fmt_check/`, `tests/fmt_sidecar/` | the formatter's input and expected text, byte for byte; many are unformatted on purpose. `fmt_literate/` is the literate formatter's corpus |
| `crates/voltaic-cli/tests/hash/**` (31) | content hashes over the file's bytes, and the pairs that hash alike across the two suffixes |
| `crates/voltaic-cli/tests/sidecar/` | pins the `.vlt.sig` name and format |
| `crates/voltaic-lexer/tests/macro_body/`, `examples/lexical.vlt`, `tests/check/{syntax,column_in_line}.vlt` | read by the lexer alone, or pinned to a column of a file that does not parse |
| `crates/voltaic-lift/tests/`, `crates/voltaic-cli/tests/lift/` | what `voltaic lift` writes, which is `.vlt` |
| `crates/voltaic-seed/tests/fixtures/` | a crate the seed must reject |
| a `.vlt` whose `.vlt.md` twin is the test (`literate_twin`, `clash`) | the collision is the subject |
| `crates/voltaic-cli/template/src/app.vlt` | what `voltaic new --plain` writes |

Everything else converts: 264 files of compiler source, 97 examples and 905 fixtures.

## 6. Order within a conversion

For one crate, example directory or fixture directory:

1. `tools/literate/convert.sh --verify target/debug/voltaic <files>`.
2. Write the prose (§4.1).
3. `./vlt-fmt.sh`.
4. `VOLTAIC_UPDATE=1` on `port` for a crate; on `examples`, `ui`, `run` and
   `generated_snapshot` for a corpus.
5. The crate's own tests, `prose`, `no_comments`, `sidecars_current`, and
   `cargo test -p voltaic-seed` for a crate, which bootstraps a clean clone from the blob.

A crate converts whole, in one commit: `prose.rs` refuses a placeholder, and a crate with
some files converted is a state nobody needs to review.

## 7. The conversion tool

`tools/literate/convert.sh [--title T] [--verify BIN] [--ledger FILE] [--no-refs] [--dry-run] <file | dir>…`

`tools/literate/convert.sh --repoint <ledger>…`

It is a script and not a `voltaic` subcommand. A subcommand would be a line in the CLI's
surface, its help, the MCP reference and the book, for a job done once per file in one
repository.

For each `foo.vlt` it:

- writes the page: a heading, then the comment run that opens the file as the
  introduction, then the code in a `voltaic` fence. Each run of `-- |` doc comments at
  column 0 becomes prose above a new block, which is the same Rust (doc 110 - 112 §3). A
  file with no opening comment gets `_TODO(prose): …_`;
- picks a fence longer than any run of backticks that starts a line in the file, so a
  Markdown sample inside a string cannot close the block;
- with `--verify`, builds the old file and the new page and refuses to move anything if
  the Rust differs outside comment lines;
- `git mv`s the file and its `.vlt.sig`, so history follows;
- rewrites the old path wherever a tracked file names it, `CHANGELOG.md` aside. That is
  what keeps `HATCH_ALLOWED`, `docs/GRAMMAR.md`, the book's includes and the plan
  documents pointing at something. `--no-refs` skips it;
- with `--ledger`, appends the old path to a file, and `--repoint` replays such files
  over the whole tree. That is how three agents convert at once: each re-points in its
  own worktree to run its gates, commits only its own directories, and the integrator
  replays the three ledgers after the merge (§8.3).

Given a directory it walks the tracked `.vlt` under it, less the files
`tools/literate/stay.txt` names (§5.3).

It does not find a test that names a fixture by its file name alone
(`fixture("shape.vlt")`). Those are the path-pinned harnesses of step 5, and they are
edited by hand.

## 8. The ordered steps

| Step | What | State |
|---|---|---|
| 1 | **Rebase and freeze.** The branch sits on the 3.1.0 bug batch; every other branch that edits `.vlt` is merged before step 3 starts, since a rename and an edit of one file do not merge | rebased; the freeze is the coordinator's |
| 2 | **Move the translation down.** `translate`, `code_blocks` and the suffix helpers are in `crates/voltaic-lexer/vlt/literate.vlt.md`, which every crate's tests can reach. `voltaic-driver`'s `literate.vlt` is eleven one-line functions over it, so no call site and no signature moved. The seed is refreshed (§2.4) | done |
| 2a | **Every corpus gate reads both suffixes** (§3.3) | done |
| 2b | **Split the files near the line cap** (§9.2) | done |
| 2c | **`voltaic new` writes a page** (§3.4) | done |
| 3 | **The compiler**, one commit per crate | §8.3, three agents |
| 4 | **`examples/`**, with the book's includes and `README.md`'s samples | §8.3, agent A |
| 5 | **The fixture corpora**, one directory per commit; a harness that names its fixtures is edited beside them | §8.3, three agents |
| 6 | **The tail**, by the integrator: replay the ledgers, regenerate the shared files, `lift -o page.vlt.md`, `tools/port/` retired, AGENTS.md and doc 06 reworded (*"the `.vlt` is the source"* becomes *"the `.vlt.md`"*), and a gate that the only `.vlt` left are the ones `tools/literate/stay.txt` names | the gate is `no_plain_source_outside_the_list`, in `crates/voltaic-cli/tests/no_plain_source.rs` |

Step 6's gate is the *Done when* of #488, and it is written last because it is red until
then.

### 8.1 Size

1,266 files convert and 333 stay.

| | Files | Lines of Voltaic | Prose to write |
|---|---|---|---|
| Compiler source | 264 | about 68,600 | all of it: no file has a comment. `voltaic-dap` took 137 lines of prose for 727 of code, so about 13,000 lines |
| Examples | 97 | 5,600 | 90 open with a comment the tool turns into the introduction; each is reread against its golden (§4.1), and 7 are written fresh |
| Fixtures | 905 | 16,200 | about 580 open with a comment; about 320 need a paragraph each, 107 of them in `voltaic-lattice`'s tests |

The driver (75 files, 22,600 lines) and Lattice (49 files, 12,200 lines) are half the
compiler by lines.

### 8.2 Three agents

The split is by directory, and **no file is in two lists**.

| Agent | Compiler crates (`crates/<name>/vlt/`) | Corpora |
|---|---|---|
| **A** | `voltaic-diag`, `voltaic-lexer`, `voltaic-ast`, `voltaic-parser`, `voltaic-fmt`, `voltaic-ts`, `voltaic-emit`, `voltaic-lift` (85 files, 22,500 lines) | `examples/`, `tests/`, `benchmarks/`, `crates/voltaic-cli/tests/ui/` (443 files); and the files that include or quote them: `www/`, `README.md` |
| **B** | `voltaic-driver` (75 files, 22,600 lines) | `crates/<name>/tests/` of every crate but `voltaic-cli`: `voltaic-driver`, `voltaic-lattice`, `voltaic-parser`, `voltaic-emit`, `voltaic-ts`, `voltaic-mcp`, `voltaic-lsp`, `voltaic-dap` (259 files), with the `*.rs` harnesses in those directories |
| **C** | `voltaic-lattice`, `voltaic-fuzz`, `voltaic-bench`, `voltaic-mcp`, `voltaic-lsp`, `voltaic-cli`, `voltaic-seed` (104 files, 23,500 lines) | `crates/voltaic-cli/tests/` less `ui/` (300 files), with `crates/voltaic-cli/tests/*.rs` |

`voltaic-emit` is last in A's list: #670 is being fixed in it, and it converts once that
has merged.

Four kinds of file are **nobody's**, and no agent commits them:

- `tests/snapshots/generated_rust.txt`, `docs/STATUS.md`, `docs/CONFORMANCE.md`,
  `docs/COPY_SIZE.md`, `benchmarks/REPORT.md` and `crates/voltaic-mcp/reference/`, which
  are generated from the whole tree;
- `docs/` and `AGENTS.md`, which cite paths in every agent's directories;
- `seed/`;
- a file in another agent's list, whatever the tool did to it.

### 8.3 The procedure, per agent

Each agent has its own worktree, cut from the tip of this branch, and its own ledger,
`tools/literate/ledger/<A|B|C>.txt`.

**Once, before anything else:** `./bootstrap.sh`, then `cargo build -p voltaic-cli`. The
formatter and the tool run the compiler in `target/debug/`, and one built from a stale
`src/` rewrites sidecars to what the stale compiler infers. This cost a run during the
preparation.

**For one unit**, which is a crate's `vlt/` or one fixture directory:

1. Convert.

   ```
   tools/literate/convert.sh --verify target/debug/voltaic \
       --ledger tools/literate/ledger/A.txt crates/voltaic-diag/vlt
   ```

   `--verify` is dropped for a directory of programs that must not build
   (`tests/ui/`, `tests/unreachable/`, `tests/probes/`). A directory is walked less the
   files `tools/literate/stay.txt` names. The tool re-points the old paths wherever they
   are tracked, including in files that are not the agent's; that is wanted for step 3
   below and undone at step 5.

2. Write the prose (§4.1), replacing every `_TODO(prose): …_`. For a crate, split a
   block where the prose changes subject. For a fixture, one paragraph: what the
   fixture is for.

3. Regenerate, in this order:

   ```
   ./vlt-fmt.sh
   VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test port                # a crate
   VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test examples            # examples/
   VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test ui                  # tests/ui/
   VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test generated_snapshot  # any fixture
   ```

   and the directory's own update where its harness has one (`lint`, `explain`,
   `sig_json`, `refine`, `kani`, `provide`, `check`). A `.stdout` does not change. Run
   `port` twice after a crate the compiler itself is built from, since the first pass
   regenerates with the compiler built before it.

4. Run the gates:

   | For | Gates |
   |---|---|
   | every unit | `cargo test -p voltaic-cli --test prose --test no_comments --test generated_snapshot --test fmt_roundtrip --test rustc_oracle`, `./vlt-fmt.sh --check`, `cargo fmt --check` |
   | a crate | `--test port --test sidecars_current --test line_cap --test require_signatures --test grammar_inventory`, `cargo test -p <crate>`, `cargo clippy -p <crate> --all-targets -- -D warnings`, and `cargo test -p voltaic-seed`, which bootstraps a clean clone from the blob |
   | `examples/` | `--test examples --test run --test book --test site --test readme_samples --test status --test tree_sitter --test editors --test construct_coverage --test inferred`, `cargo test -p voltaic-seed --test across_the_turn`, `cargo test -p voltaic-fmt -p voltaic-lexer -p voltaic-fuzz -p voltaic-bench` |
   | a fixture directory | the test named for it, and `cargo test -p <crate>` for a directory under another crate |

   The exit code is the verdict, not the output: `cargo clippy` colours its lines, and a
   search for `^error` reads green when it is not.

5. Commit the unit's own files and the ledger, and nothing else:

   ```
   git add crates/voltaic-diag tools/literate/ledger/A.txt
   git commit -s -m "docs(diag): the crate as literate Voltaic (#488)"
   git checkout HEAD -- .
   ```

   The last line drops the re-pointing in files that are not the agent's and the
   regenerated shared files. The integrator replays both.

**The integrator, after the three branches merge:**

```
tools/literate/convert.sh --repoint tools/literate/ledger/A.txt \
    tools/literate/ledger/B.txt tools/literate/ledger/C.txt
./bootstrap.sh && cargo build -p voltaic-cli
VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test generated_snapshot --test status \
    --test conformance --test copy_size   # each as its own run
cargo test --workspace --no-fail-fast
cargo test -p voltaic-seed
```

and a seed refresh only if `blob` or `fixpoint` fails.

### 8.4 What an agent will meet

- **A harness that names fixtures by file name.** The tool cannot see
  `fixture("shape.vlt")`. `git grep -n '\.vlt"' -- '<directory>.rs'` lists them; each is
  edited to the new name. The cross-file workspaces under `crates/voltaic-cli/tests/`
  copy named fixtures to `crates/<x>/vlt/<name>.vlt` in a scratch tree, and the copy's
  name changes with the fixture's.
- **A position-pinned test.** `voltaic-lsp`'s tests and `check.rs` assert a line and a
  column. A page moves every line down by its heading and introduction; the column does
  not move. Count the lines added above the first block and add them.
- **A file near the cap.** `line_cap` fails at 1,500 generated lines. Split it along
  the prose's sections (§9.2 has the method), in a commit before the conversion.
- **A comment that is wrong.** Converting is reading. Where a comment and the golden
  disagree, the page says what the golden shows and the disagreement is reported
  (§9.3 was one).

## 9. Found on the way

### 9.1 What `--verify` cannot see

It compares the Rust outside comment lines. It does not compare the sidecar, which is
right: a sidecar carries no prose. It does not run the program either; `run.rs` does.

### 9.2 The line cap

The 1,500-line cap is on the generated `.rs`, and prose becomes doc comments in it.
`voltaic-dap`'s largest file, `proxy.rs`, went from 636 lines to 684: 48 doc lines, 7% more.

Nine generated files were within 150 lines of the cap. Each is split, and the largest
file in the tree is now `voltaic-parser/src/parser.rs` at 1,403:

| File | Was | Is | Moved to |
|---|---|---|---|
| `voltaic-parser/vlt/parser.vlt` | 1,488 | 1,403 | `match_rows.vlt` |
| `voltaic-driver/vlt/specialise.vlt` | 1,485 | 886 | `specialise_sites.vlt` |
| `voltaic-lattice/vlt/generate.vlt` | 1,483 | 847 | `generate_nested.vlt` |
| `voltaic-fmt/vlt/item_text.vlt` | 1,468 | 864 | `instance_text.vlt` |
| `voltaic-parser/vlt/datatype.vlt` | 1,457 | 764 | `class_block.vlt` |
| `voltaic-lexer/vlt/scan.vlt` | 1,454 | 844 | `scan_rust.vlt` |
| `voltaic-cli/vlt/sig_import.vlt` | 1,400 | 803 | `sig_bounds.vlt` |
| `voltaic-driver/vlt/resumable.vlt` | 1,374 | 747 | `resumable_machine.vlt` |
| `voltaic-driver/vlt/respell.vlt` | 1,356 | 718 | `respell_loop.vlt` |

`parser.vlt` moved least because it is one `data Parser` of a thousand lines, and a
block holds whole top-level items: its page can carry an introduction and little else,
which is also why 97 lines of room are enough for it. Turning `Parser`'s members into
functions over `&mut Parser`, as its sibling files already are, is the split that would
let prose in, and it is a refactor of the parser, not a preparation for this plan.

**No file of `voltaic-emit` needed a split.** Its largest are `expr.rs` at 1,201 lines and
`control.rs` at 1,110, both with a fifth of the cap to spare.

The method, for a file that crosses the cap during step 3: move a run of top-level
functions from the end of the file into a sibling, make the names used across the cut
`pub(crate)` and `import` them both ways, and let rustc name the fields and members that
have to follow. Two things the compiler does not make easy:

- **A function with no written signature cannot be called across the cut.** Its arity
  and modes are inferred in its own file. Three in `generate.vlt` are signed now.
- **`f a $ b` is folded into one call by the callee's arity, looked up by name across
  the crate's sidecars.** `copied` is declared in two files of `voltaic-driver` with
  two arities, so a call across the cut was left as `copied(template)(…)`, which rustc
  refused. It was written with parentheses until Industrial/voltaic#671 made the
  lookup go by the imported path; the `$` form is back.

### 9.3 `else` evaluates its fallback eagerly

`examples/coalesce.vlt.md` builds `none_str () else expensive ()` to
`none_str().unwrap_or(expensive())`, which calls `expensive` whether or not it is needed.
`www/src/language/errors.md` says *"the fallback is evaluated only when taken"*. It is
Industrial/voltaic#670, being fixed in `voltaic-emit`.

### 9.4 `voltaic-lattice`'s tests and the literate fixtures

A test below the driver could not translate a page, so `instantiate.rs` and `kinds.rs`
skipped the five files of `voltaic-dap` in their sweep of the compiler's source. Step 2
closed it.

### 9.5 Two questions, answered

**What `voltaic new` scaffolds.** The owner ruled that *"everything"*
covers the template: a new project is literate, with `--plain` for a `.vlt`.

**Fixture prose.** §4.2 holds the compiler and the examples to a heading and an
introduction, and asks only resolving links of a fixture. A stricter gate waits until
the fixtures have converted.

## 10. Gates

- `cargo test -p voltaic-cli --test prose --test no_comments --test port --test book`
- `cargo test -p voltaic-cli`, the full suite, on the mixed tree
- `cargo test -p voltaic-seed`: the clean-clone bootstrap, the fixpoint and the blob's
  recorded hash
- `cargo test -p voltaic-driver -p voltaic-dap -p voltaic-lsp -p voltaic-mcp`
- `./vlt-fmt.sh --check`
- `tools/literate/convert.sh --verify`, per converted file

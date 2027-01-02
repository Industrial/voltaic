# Plan 142 — The Turn to Voltaic 4

Status: `design`, wave 1 of #504 and #505, for the owner at gate G0 (doc 138 §3.2)
Programme: Industrial/voltaic#503, batch 1 agent A of `docs/138 - Voltaic 4 Plan of Plans.md`
Tickets: #504 (the generation-4 seed), #505 (the 4.0 migrator)
Written 2026-12-23 against `v4/phase0` at `9bfb6bce` (3.1.0 plus docs 138–141).

This plan says how the compiler's own source, and then every corpus in the repository,
crosses from the 3.x surface to the 4.0 surface: how `voltaic migrate` learns to rewrite a
literate page, the one ordered list of 4.0 rewrites the three batch-0 designs contributed
to, the gate every rewritten file passes, how the g4 seed is cut, the order the crates
cross in, and when the g2 blob is retired.

It builds on rulings and does not reopen them. The owner accepted every recommendation of
doc 138 §6 and of the open-question sections of docs 139–141 on 2026-12-23 (#503, two
comments). The ones this plan stands on: **Q1** the new generation is `g4`; **Q2** a
generation is cut rather than more g2 chain refreshes; **Q3** `seed/GENERATION`'s column
scopes the formatter gate; **Q4** no release from the window; **Q5** the 4.0 migrator
reads 3.x only; **Q28** one `migrate` run applies every registered rewrite in order; doc
140 **Q-C** (#511's meaning flips in the window, in its own PR, after the shadow rename);
doc 139 §2.3 (the `!` split of doc 138 §4.4 is not needed). Questions none of those
answered are in §9, each with a recommendation.

---

## 0. Summary

| Question | Answer | Where |
|---|---|---|
| How does `migrate` rewrite a `.vlt.md`? | rewrites run on `translate`'s Voltaic text; a line diff maps each change back to the page; any change outside a code block refuses the file; the page's prose is compared byte for byte before the write | §2 |
| What runs, in what order? | 21 rewrites in one default pass, in four phases: bindings, tokens, names and declarations, inference deletions; `continue` separately, tests-gated | §3 |
| What is the gate? | per file: prose unchanged, the rewrite's own gate shape (strict identity unless declared), sidecar unchanged, formatter fixpoint; per crate: `port` shows no diff, test counts equal | §4 |
| When and how is g4 cut? | T1, after G1, from the all-g2 tree: `compiles: g4`, `built by: g2`, the strict form of doc 100 §1.2 with no `previous blob` | §5 |
| Crate order? | `voltaic-diag` alone as a pilot, then `seed/GENERATION` order across batches 7–8, one commit per crate, merged in that order | §6 |
| When does g2 retire? | after the refusal batch's g4 chain refresh, with no `g2` line and `fixpoint` green from two independent clean clones | §7 |

---

## 1. What was read, and five facts the tickets do not state

Read: doc 138 whole; docs 139, 140 and 141 (summaries, orders, diagnostics, open
questions, and the sections each cites for its rewrite); doc 101 §1 and §10.7, §10.15;
`seed/SEED.md`; `seed/GENERATION`; doc 137 §3.4, §5.3 and §8; and in the tree
`crates/voltaic-driver/vlt/migrate.vlt.md`, `crates/voltaic-cli/vlt/migrate_command.vlt.md`,
`crates/voltaic-lexer/vlt/{literate,generation}.vlt.md`, `bootstrap.sh`,
`crates/voltaic-seed/tests/{blob,fixpoint,across_the_turn}.rs` and
`crates/voltaic-cli/tests/support.rs`.

1. **`voltaic migrate` does not even find a page.** `is_source` in
   `migrate_command.vlt.md` accepts the extensions `vlt` and `sdx`, so `walk_into` skips
   every `.vlt.md`; and `transpile` in `migrate.vlt.md` hands the text it is given straight
   to `voltaic_parser::parse_source_accepting_self`, so a page given to it by name would be
   parsed as Markdown. Doc 137 §3.4's *"not converted"* is literally true at both ends.
2. **`translate` keeps every code line at its line index.** It copies a code line verbatim,
   turns a fence line into an empty line, and turns a prose run into the same number of
   comment lines (a `-- |` run is moved down to its item together with the blank lines it
   displaced). `code_blocks` returns ranges that are therefore valid in both the page and
   its translation. §2 rests on this, so leaf 1 makes it a test over every page in the
   tree rather than a reading of the function.
3. **`VOLTAIC_MIGRATE_CRATE` is gone.** Doc 138 §3.5 names it, after doc 101 §10.15; no
   file under `crates/`, `scripts/` or `tools/` mentions it today. The 4.0 apply is scoped
   by its path arguments instead (§2.4), and the whole-corpus gate lives in a test (§4.3).
4. **Byte-identical Rust is necessary and not sufficient**, by doc 101 §10.15's five
   defects: effect rows, modes and the formatter's output each changed while the Rust did
   not. `migrate_command.vlt.md` already carries `sidecar_change` and
   `sidecar_difference`; the 4.0 gate keeps the sidecar comparison and adds the formatter
   fixpoint (§4.1).
5. **Four files assume there is one generation, and each turns red at the first `g4`
   line.** `support.rs`'s `the_accepted_surface_matches_the_trees_source` asserts every
   `seed/GENERATION` line equals `ACCEPTS`, which is `"g2"`; `generation.vlt.md`'s
   `GENERATIONS` is still `["g1", "g2"]` although g1's blob is gone; `fixpoint.rs` reads
   `seed/voltaic-g2.wasm` by name; and `bootstrap.sh` dispatches on the column with a
   `g2)` arm only. These four, with the refresh task and `SEED.md`, are T1's edit list
   (§5.2). Also: the g2 blob is **3,514,014 bytes**, so doc 138 §4.3's *"one extra
   megabyte"* for the duration of the turn is about 3.5 MB per blob (§9 OQ4).

---

## 2. The literate migrator (#505's framework, batch 2 A)

### 2.1 One interface, on plain Voltaic text

A 4.0 rewrite never sees Markdown. Each is a page under
`crates/voltaic-driver/vlt/migrate4/`, written by its ticket's agent, exposing one value
the registry lists:

```
Rewrite = name, ticket, reads (Syntax | Resolver | Lattice | Row), gate (GateShape),
          run : &Path -> &str -> Result String Refusal
```

`run` takes the Voltaic text of a file and returns the rewritten text, or a `Refusal`
naming a line and a reason (*manual: a same-depth `:=`*). The registry is the module head
`crates/voltaic-driver/vlt/migrate4.vlt.md`, which `directory_structure.rs` requires beside
a `migrate4/` directory anyway: it holds the ordered list (§3) and nothing else. The page
layer below is `migrate4/page.vlt.md`, and the gate shapes extend `migrate.vlt.md`.

### 2.2 The page layer

For a file `f` with text `t`:

1. `v = voltaic_text f t`: the translation for a page, `t` itself for a plain `.vlt`.
2. `w = rewrite.run f v`.
3. A line diff of `v` against `w` gives hunks, each a range of `v`'s lines and the lines
   that replace it.
4. **Every hunk must lie inside one code block**, by `code_blocks t` (fact 2: the ranges
   hold in `v`). A hunk that touches a prose line, a fence line, or two blocks at once is a
   refusal, `ProseTouched { line }`, and the file is left as it was. An insertion at a
   block's edge belongs to the block whose line it follows; an insertion directly after a
   fence's opening line belongs to that block.
5. The hunks are spliced into `t`, each shifting the ranges after it by its change in
   length. A rewrite that adds or removes lines (#508's deleted `()` line, #526's
   restructured `continue`) is handled by the same arithmetic.
6. **The prose gate**: the page's non-code lines before and after, as sequences, are
   byte-identical. It is checked before the write, and the write-after-gate order is
   falsified in both directions as doc 101 §10.7 did for the identity gate.

Three consequences are intended:

- **A rewrite cannot edit a doc comment.** Prose becomes `-- |` lines in `v`, so an edit to
  one is a hunk on a prose line and is refused. A rewrite whose words appear in prose (the
  `and`, `return` or `::` a page talks about) leaves them, which is right: prose is the
  author's, and `prose.rs`'s links are untouched.
- **A non-Voltaic fence is prose.** `roles_of` counts only `voltaic`/`vlt` fences without
  `ignore`, so a Rust sample or a `voltaic ignore` block on a page is never rewritten. The
  `rust` block *inside* Voltaic code is code; each rewrite leaves it by its own rule
  (doc 141 §5.5's `hatch` is the one that writes into one).
- **A plain `.vlt` takes the same path** with `voltaic_text` the identity and every line in
  one block, so the user's 3.x `.vlt` files and this repository's pages share one
  implementation and one set of gates.

### 2.3 Gate shapes

`GateShape` is how a rewrite proves it changed nothing. Each rewrite declares one; the
default is the first.

| Shape | Accepts | Rewrites using it |
|---|---|---|
| `Identical` | generated Rust byte-identical, **strict** (`gate_with true`, which `gate` already defaults to; no parenthesis or `use`-order allowance, doc 139 §10 R5) | every rewrite not listed below |
| `AlphaIdentical` | Rust identical after applying the rewrite's own rename map to locals (doc 140 §11.2) | `shadow_rename`; the binder rename inside `words` (doc 139 §3.4 step 1) |
| `NamedDifference` | identical except one declared line shape (doc 140 §11.2), as `x += v` was accepted in 3.0 | `reassign` (`_ := e`), `propagate` (a typed binding for `arrow?`, doc 140 Q-D) |
| `ItemSet` | generated Rust byte-identical, as `Identical`; when the only difference is the items' order, the file is refused as manual, `keeps the impl order` (#698: the set comparison of doc 141 §10 let a reorder through that §4.2 does not) | `headers` |
| `BoundsHoisted` | identical after inline bounds are hoisted into the `where` clause (doc 141 Q7) | `given` |
| `Tests` | no per-file gate; the crate's tests unchanged in count and result (doc 138 §3.5) | `continue`, and `return` if it is culled |

Every shape but `Tests` also requires the **sidecar unchanged** (`sidecar_change` returning
nothing) unless the rewrite declares which sidecar field moves and why; none of the 21 in
§3 needs to.

### 2.4 One run

`voltaic migrate <paths>` with no pass flag, on a 3.x file, is the 4.0 default pass:

- Per file, the registered rewrites run **in order and in memory**, each gated against the
  text before it. At the first refusal the file is written with the **prefix that passed**,
  since every prefix is itself a gated program, and the report names the rewrite, the line
  and the reason (§9 OQ3).
- **The apply is scoped by its paths.** The crossing passes `crates/<crate>/vlt`; batch 9
  passes a corpus directory less the files `tools/literate/stay.txt` names (doc 137 §5.3:
  `tests/migrate/**` and `tests/fmt/**` keep old spellings on purpose). `examples/lexical.vlt`
  is one of them: a lexer fixture that deliberately does not parse, which a run handed
  `examples/` whole refuses by name, as it refuses any file it cannot read (#505).
- **An already-migrated file gates against itself** and is a no-op, the test doc 101 §10.7
  added for row 103, carried over, so a crate can be migrated twice.
- `--only <rewrite>` and `--until <rewrite>` run a slice of the list, for review and for
  batch 6 C's commutation tests; `--dry-run` and `--json` report without writing. The
  3.x pass flags (`--propagate`, `--imports`, …) keep working on 0.x/2.0-era `.vlt` as today.
- **Which compiler computes the gate.** During the turn, the in-tree compiler: it reads both
  spellings (doc 101 §10.7: the gate needs no wasm). After batch 10 the tree refuses 3.x,
  yet Q5 rules that the installed 4.0 migrator reads 3.x. So the original side must stay
  readable inside the 4.x binary for `migrate` alone, as `transpile` already does for
  `self` through `parse_source_accepting_self` and by dropping the `RETIRED_HEADER`
  refusal. Batch 10 A must therefore refuse retired spellings in a way the migrate entry
  point can switch off (a check after parsing, or an accepting parse entry point), not by
  deleting the parser's support (§9 OQ5).

### 2.5 What batch 2 A owns, corrected

Doc 138 §3.3 lists `migration.vlt.md`; that page is **SQL migrations** (`# SQL migrations
after the first`), not the migrator, and is struck. The list is:
`crates/voltaic-driver/vlt/{migrate,migrate4,respell,respell_loop,legacy}.vlt.md`, the new
`crates/voltaic-driver/vlt/migrate4/page.vlt.md`, `crates/voltaic-cli/vlt/migrate_command.vlt.md`
(`is_source` takes `.vlt.md`; the default pass; the flags), and
`crates/voltaic-cli/tests/migrate4/` with its harness `crates/voltaic-cli/tests/migrate4.rs`.
`crates/voltaic-lexer/vlt/literate.vlt.md` is read, not edited.

### 2.6 Tests batch 2 A adds

- `translate_keeps_every_code_line_at_its_index`, over every `.vlt.md` in the tree (fact 2).
- A page fixture with every Markdown shape a page holds: an angle-bracket link to a doc
  section, a `rust` fence, a `voltaic ignore` fence, a four-backtick fence around a string
  containing three backticks, prose that documents the next item, and prose with no item.
  A trivial registered test rewrite renames one local; the page's prose is byte-identical
  afterwards.
- `a_rewrite_that_edits_a_doc_comment_is_refused_and_the_page_untouched`.
- `a_rewrite_that_removes_a_line_splices_at_the_right_place`, and one that adds lines.
- `a_refusal_writes_the_prefix_that_passed_and_names_the_rewrite`.
- `an_already_migrated_page_gates_against_itself`.
- One test per gate shape, each falsified: a change the shape must refuse is refused.

---

## 3. The registry and its order

### 3.1 The default pass

Merged from doc 139 §8, doc 140 §11.1 and doc 141 §10. *Batch* is where the rewrite page is
written (doc 138 §3); the integrator registers it in this order. *Follows* lists the
non-commuting predecessors (§3.3); everything else commutes.

| # | Rewrite (`migrate4/<name>`) | Ticket | Batch | Reads | Gate | Follows |
|---|---|---|---|---|---|---|
| | **A. Bindings** | | | | | |
| 1 | `shadow_rename` (field shadows, then inner-scope shadows) | #516, #511 | 2 C (fields), 5 A (inner) | resolver | `AlphaIdentical` | — |
| 2 | `reassign` (`:=` → `=`) | #511 | 5 A | resolver | `NamedDifference` | 1 |
| | **B. Tokens** | | | | | |
| 3 | `macro_call` (`name! \-> a` → `name a`) | #510 | 3 A | AST, macro table | `Identical` | — |
| 4 | `words` (`&&` `\|\|` `!` → `and` `or` `not`; `or`-after-`is` bracketed first) | #506 | 3 B | AST | `Identical`, `AlphaIdentical` for binder renames | — |
| 5 | `lambda` (`\x ->` → `x ->`) | #507 | 3 B | AST | `Identical` | 3 |
| 6 | `bang_call` (`f ()` → `f!` on `Call` nodes) | #509 | 3 A | AST | `Identical` | 3, 4 |
| 7 | `unit_tail` (closing `()` line, `: ()` signature) | #508 | 3 C | AST | `Identical` | — |
| | **C. Names and declarations** | | | | | |
| 8 | `dotted` (`::` → `.`) | #512 | 4 A | scope, imports, manifest | `Identical` | 6 |
| 9 | `record` (`P { x = 1 }` → `P x: 1`) | #515 | 3 C | AST | `Identical` | — |
| 10 | `newtype` (`newtype`/`errors` → `data`) | #522 | 5 B | AST | `Identical` | — |
| 11 | `arrow_type` (`fn(…) ->`, `impl Fn` → arrows) | #525 | 5 B | AST | `Identical` | — |
| 12 | `headers` (same-file `instance` → a block under the type) | #523 | 5 B | AST | `ItemSet` | 10 |
| 13 | `given` (`given <T: …>` → constraints) | #523 | 5 B | AST | `BoundsHoisted` | 11 |
| 14 | `hatch` (`union`/`extern`/`static`/`unsafe` → `rust` blocks) | #524 | 5 C | emitted Rust | `Identical` by construction | — |
| 15 | `with` (`with v = o.map` → a lambda; `with h` → `do h`) | #526 | 5 C | AST | `Identical` | 5 |
| | **D. Inference deletions** | | | | | |
| 16 | `propagate` (the attribute on every file, `?` off, `~` on) | #513 | 4 C | Lattice | `NamedDifference` (Q-D) | — |
| 17 | `borrow` (delete an inferred `&`) | #514 | 4 B | Lattice, #623 | `Identical` | — |
| 18 | `mut` (delete an inferred `mut`) | #518 | 4 B | Lattice, #623 | `Identical` | 2, 17 |
| 19 | `move` | #519 | 4 B | Lattice | `Identical` | — |
| 20 | `async` | #520 | 4 C | row | `Identical` | — |
| 21 | `const` | #521 | 4 C | row | `Identical` | — |

Outside the default pass:

| Rewrite | Ticket | When | Gate | Follows |
|---|---|---|---|---|
| `continue` (shapes A, B, B′ of doc 141 §7.1) | #526 | a second commit per crate, after its identity commit | `Tests` | 1, 4 |
| `return` | #526 | only if Q19's re-census after #513 culls it | `Tests` | 1, 4, 16 |
| `propagate_default` (the attribute removed) | #513 | batch 10, with the default flip | `Identical` | 16 |

### 3.2 Why phases in this order

- **Bindings first.** Doc 138 asked for *the #511 shadow-rename before anything that reads
  bindings*: `macro_call` reads scopes (doc 139 §7.1 rule 1), and every Lattice rewrite
  reads binders. Renaming first means no later rewrite sees a binder whose 4.0 meaning
  differs from its 3.x one.
- **Syntax before inference.** Each deletion in phase D is gated on the spelling that will
  stay. Doc 101 §10.15 found `infer_row` and `infer_mode` with no `Dot` arm: inference
  depended on spelling. A `mut` deletion gated on 3.x spelling and followed by a respelling
  would be proven against text that no longer exists. In this order the deletion is proven
  on the final text, and a spelling-dependent inference gap shows up as a refusal in the
  dry run (batch 6 C), before G1, not as a silent difference.
- **Within phase B, doc 139's order**, with `unit_tail` free to sit anywhere; within C and
  D, doc 141's and doc 140's constraints, otherwise ticket order.

### 3.3 Commutation table

The pairs that do not commute. Batch 6 C writes one test per row: both orders over the
pair's fixtures, asserting the stated order passes its gates and the reverse is refused or
differs.

| First | Then | Why | Source |
|---|---|---|---|
| `shadow_rename` | `reassign` | an unrenamed inner shadow would become an assignment | doc 140 §11.1 |
| `shadow_rename` | `continue` (and `return`) | moving a body one scope deeper turns an inner `x = v` over an outer `x` into a mutation under Q11 | doc 141 §7.1, §10 |
| `reassign` | `mut` | an inner `=` is the use that keeps `mut` | doc 140 §11.1 |
| `borrow` | `mut` | an inferred `&mut` is a mutating use; deleting the written one must not lose the `mut` | doc 140 §11.1; since the ruling of 2027-01-01 the two commute, as `mut` reads the binders #514 records as lent `&mut` (doc 141 §4.2) |
| `macro_call` | `bang_call` | `name! \->` is a macro call until rewritten; only then does a glued `name!` mean one thing | doc 139 §2.2 |
| `macro_call` | `lambda` | macro arguments are spelled `\->`; dropping backslashes first leaves `name! -> a` | doc 139 §2.2 |
| `words` | `bang_call` | one meaning of `!` per diff (review, not parse) | doc 139 §2.2 |
| `words` (`or` bracketing) | `words` (`\|\|` → `or`) | inside one page: `x is A \|\| y` must become `(x is A) or y` | doc 139 §2.2 |
| `words` | `continue` | the restructured guards are written with `not` | doc 141 §10 |
| `bang_call` | `dotted` | a path's extent is read off `!` on nullary calls | doc 141 §10 |
| `newtype` | `headers` | an instance block needs the `data` to sit under | doc 141 §10 |
| `arrow_type` | `given` | bounds containing `Fn(…)` are respelled once | doc 141 §10 |
| `lambda` | `with` | `with`'s rewrite writes the 4.0 lambda | doc 141 §10 |
| `propagate` | `propagate_default` | the attribute is on every file before the default replaces it | doc 140 §11.1 |
| `propagate` | `return` | the census that decides `return` is taken after #513's switch | doc 141 §7.2 |

`hatch` commutes with everything by construction: the block holds emitted Rust, so no
later rewrite reaches into it and no earlier one changes what it holds.

### 3.4 Which rewrites need Lattice

Doc 138 batch 1 A asked. **Syntactic** (AST, scopes, imports, or a table): 1–15, including
`bang_call` (`x.f ()` → `x.f!` is a `Call` node with no arguments, never the text ` ()`,
doc 139 §1.2 finding 3) and `hatch` (it reads emitted Rust). **Lattice or the effect row**:
16–21. The resolver-backed pair, `shadow_rename` and `reassign`, needs scopes and not
types. Doc 138 R4 named #514, #518 and #511 as the likeliest refusals; #511's are now
resolver refusals, which are cheaper to diagnose, and #513 joins the list (doc 140 §1
fact 1: 327 hand-written `?` that only #623's signatures let inference supply).

---

## 4. The gate for the turn

### 4.1 Per file, in this order

1. **Prose** (§2.2 step 6): a page's non-code lines byte-identical.
2. **The rewrite's gate shape** (§2.3), strict.
3. **Sidecar** unchanged.
4. **Formatter fixpoint**: `format (format x) == format x` on the result. Doc 101 §10.15
   defect 4 shipped a migration with identity green and the formatter growing a parenthesis
   per pass; `formatting_is_a_fixpoint_over_the_whole_corpus` is its gate and stays armed.

### 4.2 Per crate, at its crossing commit

- `VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test port` regenerates the crate's `src/`
  with **no diff**. That is the turn's proof: the crate's generated Rust is the Rust it had,
  so no sidecar or Rust changes under its dependants, which is what makes parallel crossing
  safe (doc 138 §3.5).
- `cargo nextest run -p <crate>` gives the same count and results as before (`AGENTS.md`:
  a port counts the crate's tests).
- `sidecars_current`, `line_cap`, `no_comments`, `prose`, `require_signatures`,
  `./vlt-fmt.sh --check` (which now includes the crate, §5.3), clippy `-D warnings`, and
  `cargo test -p voltaic-seed` (bootstrap dispatches the crate to the g4 blob now).
- For the `continue` commit: the generated Rust changes by construction, so `port` shows a
  diff that is reviewed, and the test count and results are the gate.

### 4.3 Over the whole corpus, always

The apply is scoped; the gate is not, doc 101 §10.15's rule. Batch 6 C's
`crates/voltaic-cli/tests/migrate4_dry_run.rs` runs the default pass with `--dry-run` over
every crate, `examples/`, `tests/golden/` and every fixture directory not on
`tools/literate/stay.txt`, and compares the report with a recorded list of refusals (each
one named as manual in its design). It is the G1 evidence, and from T1 it shrinks as crates
cross: a crossed crate dry-runs to nothing.

---

## 5. Cutting the g4 seed (T1)

### 5.1 Preconditions

- **G1** approved: every 4.0 spelling parses beside its 3.x spelling; the dry run is clean
  or every refusal is on the recorded manual list; the list of design deviations is written.
- The last g2 chain refresh of batch 6 is in, and `across_the_turn` is green with no skips:
  the g2 blob is the tree on every crate and every example, so the g4 blob cut from the tree
  starts from a known agreement.
- Every crate is `g2`. This is what makes `built by: g2` true (§5.2 step 5).

### 5.2 The steps, one integrator commit

1. `crates/voltaic-lexer/vlt/generation.vlt.md`: `GENERATIONS` becomes `["g2", "g4"]`
   (dropping the stale `g1`, §9 OQ2); `ACCEPTS` stays `"g2"` until batch 10.
2. `bootstrap.sh`: a `g4)` arm beside `g2)`, each naming `seed/voltaic-<generation>.wasm`.
   The column is now **dispatched on**, which `seed/GENERATION`'s header says it is not;
   the header is corrected in the same commit.
3. `moon.yml`: `seed-refresh-g4`, the same recipe writing `seed/voltaic-g4.wasm`, named per
   `SEED.md`'s *"a third generation adds its own task"* (it said `g3`; Q1 named it `g4`).
4. Build the blob, twice, and compare the sha256 (determinism); `stat` it and read
   `git status seed/`, never the task's cached stdout (`AGENTS.md`).
5. `SEED.md`: a `## Identity — g4` table with `compiles: g4` and **`built by: g2`**, *"the
   g2-written tree at the commit that carries this blob"*. Because every crate's source is
   g2 at T1, this is doc 100 §1.2's invariant in its strict form, as g2's own first table
   was: `blob.rs` accepts it without the `previous blob` refresh exception. A sentence
   records that no `g3` blob ever existed (Q1). `VOLTAIC_UPDATE=1 cargo test -p
   voltaic-seed --test blob` writes the hash and size.
6. `crates/voltaic-cli/tests/support.rs`: `the_accepted_surface_matches_the_trees_source`
   accepts a line reading either `ACCEPTS` or the newest generation while both blobs exist,
   and requires every line to read `ACCEPTS` once only one does; `generations()` accepts
   `g4`.
7. `crates/voltaic-seed/tests/fixpoint.rs`: the three-way check runs once per blob over the
   crates its column names (with every crate `g2` at T1, the g4 run is over none, so a
   second assertion runs the g4 blob over every crate, which it reads).
8. `crates/voltaic-seed/tests/across_the_turn.rs`:
   `the_g4_blob_and_the_tree_agree_on_every_ported_crate`, and
   `the_g4_blob_and_the_tree_agree_on_the_4_0_examples`, over the examples as the dry run
   rewrites them, staged in a scratch directory outside the repository (`AGENTS.md`'s
   `TMPDIR` trap).

Then `fixpoint` from a clean clone, and `./bootstrap.sh` from a clean clone with both blobs.

### 5.3 From T1 until g2 retires

- **The formatter gate follows the column** (Q3): `vlt-fmt.sh --check` and
  `voltaic fmt --check` hold a crate to the 4.0 canonical form only once its line reads
  `g4` (batch 6 A builds it; T1 is when it first has something to do).
- **The g2 blob is frozen.** Nothing that would refresh it may land: a g2 blob rebuilt from
  a tree with g4 crates in it could not bootstrap that tree by itself.
- **No change to the compiler's behaviour lands during batches 7–8.** Doc 138 §2.2 already
  holds restructurings back; this widens it to every emitter, Lattice and sidecar change,
  because each would put the g2 blob out of agreement with the tree on the crates still
  `g2`. A defect found during the crossing that needs one is recorded, the remaining crates
  cross, and the fix lands after batch 8 as a g4 chain refresh (§9 OQ1).
- Crossing commits change no generated Rust (§4.2), so they need no refresh. The `continue`
  commits change the compiler's generated Rust but not its behaviour; `fixpoint` compares
  what the blob emits with what the tree emits, not blob bytes, so they need none either.

---

## 6. The crossing order

### 6.1 The pilot

`voltaic-diag` crosses first and alone, by the integrator, as T1's second commit. It is
first in dependency order and among the smallest, and the framework will meet its first
real crate there. Row 103 found its defects at crates 1, 5 and 8 (doc 101 §10.15); a pilot
catches the crate-1 kind before three agents are running against the same defect.

### 6.2 Batches 7 and 8

Doc 138's split stands, and the integrator merges in `seed/GENERATION` order regardless of
which agent finished first:

| Batch | Agent A | Agent B | Agent C |
|---|---|---|---|
| 7 | `voltaic-lexer`, `-ast`, `-parser` | `-lattice`, `-fmt`, `-ts`, `-emit` | `-driver` |
| 8 | `-lift`, `-fuzz`, `-bench`, `-mcp` | `-lsp`, `-dap` | `-cli`, `-seed` |

`voltaic-seed` merges last: it is the crate the blob is compiled from, and every other
crate's crossing is then already proven against it.

### 6.3 One crate, two commits

**Commit 1, identity.** `voltaic migrate crates/<crate>/vlt`; the hand edits the report
names as manual; `voltaic fmt` over the crate; the integrator flips its `seed/GENERATION`
line to `g4` in the same commit; §4.2's gates.

**Commit 2, `continue`.** `voltaic migrate --only continue crates/<crate>/vlt`, the 24
shape-C sites by hand (doc 141 §7.1), `voltaic fmt`, and the `Tests` gate with the `port`
diff reviewed. If Q19's re-census culls `return`, it is a third commit of the same shape.

### 6.4 Manual work the designs already know about

| What | Where | Count | Source |
|---|---|---|---|
| same-depth `:=`, whose 4.0 reading is a new binding | `voltaic-driver` (`hash`, `ladder`, `legacy`, `respell`), `voltaic-parser` (`parser`) | 5 | doc 140 §5.4 |
| a mixed pattern assignment `(a, b) := pair` | the compiler | 1 | doc 140 §5.4 |
| a `?` inference still cannot supply after #623 | under `@!voltaic::propagate`, the compiler | ≤ 327, measured by the dry run | doc 140 §1, §7.4 |
| `continue` shape C (nested) | the compiler (of 731 `continue` in 143 files) | 24 | doc 141 §7.1 |
| an inherent impl carrying an attribute (`@cfg test`, `@tool_router`) | the compiler | 2 | doc 141 Q14 |

Batch 6 C's recorded refusal list is the authoritative version of this table; this one
sizes it.

---

## 7. When g2 retires

After batch 10, under row 102 §3.1's two conditions, which `SEED.md` keeps:

1. **No `g2` line in `seed/GENERATION`** (true from the end of batch 8).
2. **`fixpoint` green on g4 from two independent clean clones**, run on the blob the
   refusal produced: batch 10 changes the compiler, so the integrator does a **g4 chain
   refresh** (the T1 blob bootstraps the all-g4 tree, which builds the new blob; `built
   by: g4`, `previous blob` the T1 hash, legal under #32 Q1). That blob is the one the
   release ships (doc 138 §8 step 1), so it is the one the two clones verify.

Then one commit: delete `seed/voltaic-g2.wasm`; `GENERATIONS` becomes `["g4"]`; the `g2)`
arm leaves `bootstrap.sh`; `seed-refresh-g2` leaves `moon.yml`; the g2 tests leave
`across_the_turn.rs` and `fixpoint.rs`; `support.rs` returns to *every line equals
`ACCEPTS`*, now `"g4"`; `SEED.md` gains *"`voltaic-g2.wasm` was here"* in the shape of
g1's section, and the g4 table keeps its first `built by: g2` row in its history as g2's
keeps `g1`.

Why not retire at the end of batch 8, when condition 1 first holds: the next blob change is
the refusal's, and verifying a blob about to be replaced would spend the two-clone check on
the wrong artifact. Nothing is lost by waiting; nothing in the tree is generated by g2 after
batch 8.

### 7.1 Done, 2026-12-31 (#504)

Both conditions held on the blob #821 refreshed after batch 10 (sha256
`a1e77df9…`), which refuses the retired spellings with `VLT0118` where the blob before it
did not: no `g2` line in `seed/GENERATION`, and `fixpoint`, `blob` and `bootstrap` green from
two independent `git clone`s of that commit, each bootstrapped by `./bootstrap.sh` from no
generated Rust at all. The retirement commit then did what this section lists, with two
additions. `fixpoint.rs`'s `the_g4_blob_reproduces_every_crate` went too: it existed because
no crate was `g4` at T1, and with every crate `g4` it repeated `stage1_equals_stage2`. And the
g4 table no longer reads `built by: g2`. Every g4 blob after T1 was a refresh built from the
tree its predecessor bootstrapped, so the table now records `built by: g4` with the `previous
blob`, legal under #32 Q1, and keeps the T1 cut in its history. `blob.rs` gained a test that
feeds its invariant check a self-built table with no `previous blob` and requires the
refusal. The two clones were repeated after the deletion; the PR records both pairs.

---

## 8. Risks

- **R1, a spelling-dependent inference gap** (§3.2) refuses phase D on many files at once.
  The dry run finds it before G1; the fix is a Lattice change in the window with a g2 chain
  refresh, the doc 101 §10.15 pattern.
- **R2, the page layer's diff mis-assigns a hunk** at a block edge. The edge rules in §2.2
  step 4 are tested, and the prose gate is a second, independent check on the same property.
- **R3, a compiler defect mid-crossing** (§5.3). The policy is to finish crossing first; if a
  defect blocks a crate's identity gate itself, that crate waits and the rest proceed in
  order, which `seed/GENERATION`'s per-crate column allows.
- **R4, the turn's history cost**: two 3.5 MB blobs (T1 and the refusal refresh) plus the g2
  deletion. Recorded, not mitigated (§9 OQ4).
- **R5, migrate after refusal** (§2.4): if batch 10 deletes 3.x parsing instead of gating it,
  the shipped migrator cannot read its own input. Batch 10 A's gate includes
  `migrate --original`-free migration of a 3.1.0 example by the in-tree binary.
- **R6, concurrency on this machine** (doc 138 R5): three crossing agents each run `port` and
  `voltaic-seed`; integrators run gates through moon, check `free -h` and
  `df -h /run/user/1000` before reading a failure.

---

## 9. Open questions, each with a recommendation

None was asked in doc 138 §6 or docs 139–141.

- **OQ1. A compiler fix needed during batches 7–8.** *Recommend:* finish crossing, then land
  the fix as a g4 chain refresh. If the defect blocks a crate's own crossing, that crate
  waits and the others proceed. The alternative, a g2 chain refresh from a mixed tree, has
  no predecessor blob able to bootstrap that whole tree.
- **OQ2. The stale `g1` in `GENERATIONS`.** *Recommend:* drop it at T1, in the commit that
  adds `g4`. No blob answers to it, `bootstrap.sh` already rejects it, and a list of
  generations that includes a retired one is the drift `seed/GENERATION`'s header warns of.
- **OQ3. A refused file: prefix or nothing.** *Recommend:* write the prefix of rewrites that
  passed. Every prefix is a gated program, a late refusal (phase D) then does not hold back
  phases A–C, and the report is the same either way. The alternative, all or nothing per
  file, keeps a file's diff to one review but blocks a crate's crossing on its slowest
  rewrite.
- **OQ4. The blob is 3.5 MB, not 1 MB.** Doc 138 §4.3 priced the generation at one extra
  megabyte; g2 is 3,514,014 bytes, and the turn adds two such blobs to history.
  *Recommend:* accept it, since Q2 is already ruled and the chain fallback would add more
  blobs than two, and correct §4.3's figure.
- **OQ5. How batch 10 refuses.** *Recommend:* each retired spelling is still parsed and is
  refused by a check after parsing that the migrate entry point skips, the shape
  `parse_source_accepting_self` and the `RETIRED_HEADER` filter already have. Deleting the
  3.x parse would contradict Q5.

---

## 10. Leaves

| Leaf | Ticket wave | Batch | Done when |
|---|---|---|---|
| 1 | #505 wave 2 | 2 A | §2's page layer, gate shapes and one-run driver, with §2.6's tests green |
| 2 | #505 waves 2–3 | 3–5 | each ticket's rewrite page and fixtures written by its agent and registered in §3.1's order by the integrator |
| 3 | #505 wave 3 | 6 C | the commutation tests of §3.3 and `migrate4_dry_run.rs` with its recorded refusals |
| 4 | #504 wave 2 | T1 | §5.2's commit, `fixpoint` from a clean clone, then the `voltaic-diag` pilot |
| 5 | #504 wave 3, #505 wave 3 | 7–8 | every `seed/GENERATION` line reads `g4`; the dry run reports nothing for `crates/` |
| 6 | #505 | 9 | the user-facing corpora migrated; the dry run reports nothing anywhere |
| 7 | #504 wave 4 | 10 | refusal, the g4 chain refresh, two-clone `fixpoint`, then §7's retirement commit |

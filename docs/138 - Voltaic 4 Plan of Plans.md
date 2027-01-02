# Voltaic 4 — Plan of Plans

Status: `planned`. The owner accepted every §6 recommendation, and every open-question
recommendation of docs 139–141, as rulings on 2026-12-23 (#503, two comments); batch 1 is
in progress. Reconciled with the three batch-0 designs and the turn plan (doc 142) on
2026-12-23: §3.8 allocates the diagnostic codes, and each correction is dated in place.
Programme: Industrial/voltaic#503, *Voltaic 4, smaller, more English, workspace-wide*
(owner rulings 2026-12-15), and the 42 open tickets labelled `v4.0.0`.
Written 2026-12-23 against `main` at `99182e44` (3.1.0).

This is a register and a schedule, in the same spirit as `docs/89 - Voltaic 2 Plan of
Plans.md`: **index only**, stale labels corrected in place with a date and the evidence,
superseded rows marked and never deleted. Each ticket's design and result belong in that
ticket's own plan document, `docs/<doc> - <plan> - <Name>.md`, numbered when it is
written (the next free numbers today are doc 138+ and plan 140+). This file does not
reserve plan numbers: a number given before the plan exists is the conclusion put in the
premise, which is why doc 100 §1.4 waited to name `g2`.

What this file adds to the tickets is what no single ticket can say: **the order**, the
**batches** that respect file ownership, **how the compiler's own source crosses to the
4.0 surface**, and the **owner questions** that block implementation.

---

## 1. What was read, and five facts the tickets do not state

Read in full: #503 (no comments) and every `v4.0.0` ticket with its comments (only #623
and #624 carry any). Read in part: `AGENTS.md`, doc 89, `docs/MIGRATION.md` (§3.11),
doc 100 §1–3, doc 101 §1 and §10.15, doc 137 §2.4, §3.4 and §5.3, `seed/SEED.md`,
`seed/GENERATION`, and the 3.x acceptance scripts under `.tmp/accept/`.

1. **There is no generation-3 seed.** `seed/GENERATION` marks all seventeen crates `g2`,
   and `seed/voltaic-g2.wasm` is the only blob. All of 3.0's retirements (`if`, `case`,
   `for`, `|>`, `export`, `catch`/`??`, `self`, implicit propagation) were done as **g2
   refresh chains** (`seed/SEED.md`, *Corrected 2026-12-07*, owner ruling on #32 Q1 and
   #36 Q1), and `SEED.md` records the consequence: *"an addition the seed cannot parse no
   longer needs a generation 3"*. #504's title, *the generation-4 seed*, therefore names a
   generation the tree does not yet have a predecessor number for (Q1, Q2).
2. **`voltaic migrate` does not rewrite literate pages.** Doc 137 §3.4: *"`voltaic migrate`
   and its rewriters … not converted"*. As of 3.1.0, all 269 source files of the compiler,
   97 examples and 905 fixtures are `.vlt.md`. Every 4.0 rewrite therefore depends on the
   migrator first learning to rewrite the code blocks of a page and leave its prose alone.
   This is the first leaf of the release (§3, batch 2).
3. **The compiler's own source is the largest corpus by far, and the scale is not small.**
   Raw token counts over the code blocks of `crates/*/vlt/**/*.vlt.md` (68,202 lines; string
   literals and doc comments included, so these are upper bounds that each ticket's RESEARCH
   replaces with lexer counts):

   | Spelling retired by | Count | | Spelling retired by | Count |
   |---|---|---|---|---|
   | ` ()` no-argument call, #509 | ~22,600 | | `return`, #526 | 3,069 in 217 files |
   | `::`, #512 | ~19,800 | | `continue`, #526 | 731 in 143 files |
   | `&x` at a call, #514 | ~10,200 | | `:=`, #511 | 969 |
   | `mut`, #518 | ~6,200 | | `?`, #513 | ~860 |
   | `name! \->` macro call, #510 | 4,362 | | a closing `()` line, #508 | 632 |
   | `\x ->` lambda, #507 | ~4,000 | | `const` / `static` | 339 / 6 |
   | `&&` / `\|\|`, #506 | ~3,900 | | `given` / `instance` | 61 / 45 |
   | prefix `!`, #506 | ~1,850 | | `move` / `async` | 37 / 49 |

   *Corrected 2026-12-23 (doc 141 §0):* `static` read 109 because the count took `'static`
   lifetimes; the item keyword has **6** uses (five `NEXT` counters and `STD_SIDECAR`).
   `return` is **3,069** outside strings and doc comments, not ~2,400, and `continue` is
   731; doc 141 §7.2 gives `return`'s shapes.

   The macro calls are `format!` 1,961, `assert_eq!` 1,058, `assert!` 565, `vec!` 520,
   `println!` 82, `write!` 55 and a tail of ten others. 113 files opt into
   `@!voltaic::propagate`.

   A hand migration of this is out of the question; the only feasible route is the one row
   103 took, `voltaic migrate` gated on byte-identical generated Rust.
4. **Most of 4.0 is additive, but not all of it.** Doc 101 §10.15 found that 2 → 3 could
   run with the full gate armed because *"the generation-2 spelling is additive"*. Most 4.0
   rulings can be read beside the 3.x spelling. Five cannot, because they change what an
   existing spelling **means** or reserve a word that is an identifier today:

   | Ticket | Why it is not additive | How the plan makes it additive anyway |
   |---|---|---|
   | #506 | `and` and `not` become reserved | rename user bindings called `and`/`not` first (the compiler has none outside doc comments); `and`/`not` are infix/prefix-contextual during the window and reserved only at refusal |
   | #509 + #510 | `name!` means a macro call today and a no-argument call tomorrow | during the window, `name! \->` and `name! ()` keep the 3.x reading and a bare glued `name!` takes the 4.0 reading. *Settled 2026-12-23 (doc 139 §2.3, ruled):* for a recognised macro both readings emit the same `name!()`, and for a known non-macro the 3.x reading never compiled, so the 4.0 reading is additive and §4.4's split is not needed |
   | #511 | an inner-scope `x = v` shadows today and mutates the outer `x` in 4.0 | a rewrite renames every inner-scope shadow first, so the program means the same under both rules. *Corrected 2026-12-23 (doc 140 §5.3, Q-C, ruled):* the meaning flips **in the window, in #511's own PR** (batch 5 A), right after the rename, with every corpus byte-identical and a g2 chain refresh, not at refusal. The crossing rewrites `:=` to `=`, which would change what a program does while an inner `=` still shadowed. `:=` stays accepted until batch 10 |
   | #513 | in a file without `@!voltaic::propagate`, a fallible call is not propagated today | `voltaic migrate --propagate` (3.0) puts every file under the attribute with `~` where the value is kept; the default flips at refusal and the attribute is then retired |
   | #521 (and #519) | the generated Rust changes (`const`; `move`; `#[must_use]` is not in 4.0, Q15) | not a respelling at all: a reviewed golden diff, landed alone, with its own seed refresh |

5. **Two of the dependencies are outside this repository or this release.** #624's union
   of `R` waits on Industrial/id_effect#216, which is open (milestone id_effect 0.19.0).
   #623's std import changes committed sidecars according to whether the machine ran the
   import (doc 112 §11.5), which touches the reproducibility of the bootstrap (§6, R6).

---

## 2. Dependency order

### 2.1 The graph

`A → B` means A lands before B. Edges marked *(ticket)* are stated in the tickets; the
others are this plan's, with the reason beside them.

```
G0 owner rulings (every wave-1 design doc)
 │
 ├─ #505 framework: migrate rewrites .vlt.md pages; 4.0 rewrite registry   (fact 2)
 ├─ #623 std import default, Vec.iter, provided methods as schemes
 ├─ #516 field-shadow rule
 │
 ├─ ADDITIVE WINDOW (compiler reads 3.x and 4.0; compiler source unchanged)
 │    #510 macros as calls ─┬─→ #509 `!` calls            (ticket)
 │    #506 and/or/not ──────┘                              (ticket)
 │    #510 ─→ #507 bare lambdas                            (ticket: `\->` is a macro argument)
 │    #515 records, #508 tail rule, #512 dotted paths
 │    #623 ─→ #514 call-site borrows                       (#514 needs callee signatures; #45 is done)
 │    #623 ─→ #512                                         (resolution needs std's modules)
 │    #623 ─→ #513, #623 ─→ #518                           (2026-12-23, doc 140 §1, §4.4: 327 hand-written `?`
 │                                                          and `std`'s `&mut self` receivers need std's signatures)
 │    #518 mut ─→ #511 `=` reassigns                       (ticket)
 │    #516 ─→ #511                                         (#511 RESEARCH 5: `value = 1` in a member)
 │    #519 move, #520 async, #521 const, #513 propagation switch
 │    #522 newtype/errors, #523 instance/given (same-file case), #525 impl/dyn/fn,
 │    #524 union/extern/static (+ unsafe ruling), #526 return/continue/with/deriving
 │    #528 par hint (independent; scheduled here for lane balance)
 │    each surface ticket ─→ its rewrite in #505's registry ─→ formatter, tree-sitter, editors
 │    (the rewrites' run order is not this landing order: doc 142 §3 is the registry, with its
 │     commutation table, e.g. #511's shadow rename before #526's `continue` rewrite)
 │
 ├─ G1 ─→ cut g4 blob (#504 wave 2) ─→ crates cross (#504 wave 3, #505 wave 3)
 │        ─→ user corpora migrate ─→ refuse every retired spelling ─→ retire g2 (#504 wave 4)
 │
 ├─ G2 ─→ #529 interface file ─┬─→ #530 cross-file features ─→ #523 foreign-type instances
 │                             │                              ─→ #527 (`instance` leaves last)
 │                             ├─→ #531 semver
 │                             ├─→ #538 rustc skip           (hashes move into the interface file)
 │                             └─→ #624 remainder            (Lattice reads sibling signatures)
 │        #535 core IR (if go) ─→ #530                       (features become desugarings once, not twice)
 │        #534 refactor (needs #55 only; scheduled here for lane balance)
 │        #533 dependency certificates (needs #57, #45; after #529 for where rows are cached)
 │        #540 self-certification ratchet                    (after the turn, or crates are rewritten twice)
 │
 ├─ #536 census removals ─→ #527 close the cull ─→ #532 freeze + edition marker
 │        #541 measurement on the 4.0 tree                   (after the turn and the removals)
 │
 └─ #517 (any time after G0) ; #542 docs last ─→ RELEASE GATE (§8)
```

### 2.2 The answers to the specific questions

- **#504 and #505 against the surface tickets.** Neither blocks a surface ticket's parser
  support; both block every surface ticket's *retirement*. The order is: #505's framework
  (batch 2) → every surface ticket lands its acceptance **and its rewrite** into #505's
  registry (batches 3–6) → #504 cuts the g4 blob (G1) → the compiler crosses (batches
  7–9) → refusal (batch 10) → the g2 blob is retired. Doc 142 is that plan in full: the
  literate page layer (§2), the registry of 21 rewrites in one default pass plus `continue`
  (§3), the gate (§4), the cut (§5), the crossing (§6) and the retirement (§7).
  #504's own ticket says the same:
  *"the surface tickets land their parser support first, accepted beside the old
  spelling; crates cross once every ruling parses."*
- **The keyword culls (#518–#527).** The inference half of each (#518–#521) is additive
  and lands in the window; the *refusal* half (a written `mut` is an error) lands at batch
  10 with every other refusal. The pure un-reservations (#524, #525, #526) free words, which
  is additive in itself, but each first needs its replacement spelling to exist, so they
  are window tickets too. **#527 is last of all the keyword work** and waits for #530,
  because foreign-type and constructor-class instances need cross-file facts (#523 RESEARCH
  4) and `instance` cannot leave the keyword list before they have a home (Q20).
- **#535 and #529 against #530, #531, #533 and #537–#539.** #529 is a hard prerequisite of
  #530, #531 (ticket) and #538 (the hashes it keys on move into the interface file). #535,
  if the owner says go after its survey, lands before #530, so that each cross-file feature
  is published once from core rather than once from a driver pass and again after it moves.
  Both start **after the turn** (G2): the turn's gate is byte-identical Rust across every
  crate, and a restructuring of the compiler's middle or of its sidecars during the turn
  would make every identity failure ambiguous between the migration and the restructuring.
  #535's survey (leaf 1) is read-only and runs in batch 1, so the go/no-go is known before
  G0 is closed. #537 and #539 are research (§5).
- **#532 and #536 last.** #536's census gate is built early (batch 1) so that its counts
  can inform the rulings, but its *removals* run after the turn, on the migrated tree, and
  before #527 and #532. A removal after the freeze would need an edition, which is what the
  freeze exists to avoid. #532's policy is drafted at G0 (it decides what the turn must
  preserve, Q22) and its mechanism lands last, because the edition it marks is the frozen
  surface.
- **Docs.** #517 is three rows and can land the day G0 closes. #542 assembles one migration
  entry per ticket, written by that ticket's agent (Q27), and runs last.
- **#623 and #624, moved from 3.1.** #623 goes **first**, in the foundation batch: #514
  cannot infer `head (&ys)` for `xs.iter!.map …` chains until provided methods are typed,
  and #512 resolves `std.fs.read_to_string` more reliably when std's modules are imported
  by default. Its comment says why it is not a minor-release change (it changes generated
  output), so it also needs its own reviewed golden diff and seed refresh. #624's remainder
  is cross-file work and goes with #530 after #529; its union-of-`R` item waits on
  id_effect#216 and should not block 4.0.0 (Q30).

---

## 3. Batches

### 3.1 Rules for every batch

- **At most three agents**, by `MEMORY.md`'s limit (nine at once burned the five-hour
  limit). Each agent owns the files listed; nothing outside its list is edited. An agent's
  first act is to list the exact files it will touch from the ticket's design doc and post
  them to the integrator; an overlap is resolved by the integrator before anyone edits.
- **Two files are shared by nearly every surface ticket and are owned by the integrator
  alone:** `crates/voltaic-lexer/vlt/keyword.vlt.md` (the keyword table) and the 4.0
  rewrite registry that batch 2 creates. A ticket's agent writes its rewrite as its **own
  page** (proposed: `crates/voltaic-driver/vlt/migrate4/<topic>.vlt.md`, with fixtures under
  `crates/voltaic-cli/tests/migrate4/<topic>/`), and the integrator registers it in the
  approved order. Likewise the keyword table: an agent writes the change it needs into its
  hand-off, and the integrator applies it.
- **The formatter, tree-sitter and the highlighters are owned by one agent per batch at
  most**, and in the window they are batched together (batch 6), because `voltaic-fmt`'s
  `expr_text.vlt.md` and `tree-sitter-voltaic/grammar.js` are each one file every surface
  ticket would otherwise touch.
- **Gates for every batch, inside `devenv shell`:** `moon run :check :lint :test`;
  `cargo nextest run -p voltaic-seed` (blob, bootstrap, fixpoint, across_the_turn);
  `VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test port` after any `.vlt.md` change, diff
  reviewed; the corpora a change touches (`--test examples`, `--test ui`, `--test run`) each
  updated with `VOLTAIC_UPDATE=1` and reviewed; `./vlt-fmt.sh --check`. A port counts the
  crate's tests before and after.
- **The integrator, after every batch:** merges in the order the batch names; registers
  rewrites; applies keyword-table changes; regenerates `.vlt.md.sig` sidecars and reviews
  them; runs the corpora; **refreshes the seed** whenever `blob` or `fixpoint` says the bytes
  moved (a g2 chain refresh during batches 2–6, recorded in `SEED.md` with its `previous
  blob`; a g4 chain refresh from batch 10 on); checks `git status seed/` and `stat`s the
  blob rather than reading `:seed-refresh-*`'s cached output (`AGENTS.md`); runs `fixpoint`
  from a clean clone; and adds a `CHANGELOG.md` entry under *Unreleased — 4.0.0*.
- **The additive invariant (batches 3–6):** every golden, `ui/`, `run/` and generated
  crate is byte-identical before and after, except the two changes that are not respellings
  (#521's `const`/`#[must_use]`, #519's `move` if its rule changes any closure), each landed
  alone with a reviewed diff. A surface ticket in the window **refuses nothing** and
  **migrates nothing in `crates/*/vlt/`**.

  *Corrected 2026-12-23 (docs 140 §3.4, §5.3; doc 142 §2.3):* two renames are exceptions,
  each gated by **alpha-identity** (Rust equal after the rename map) rather than byte
  identity: #516's field-shadow renames in the compiler (batch 2 C) and #511's
  inner-shadow rename across every tracked corpus (batch 5 A), which must precede #511's
  meaning flip. Each lands in its own PR. #511's flip itself is byte-identical on every
  corpus, because after the rename none has the shape whose meaning changes.

### 3.2 Phase 0 — rulings (no compiler code)

Every ticket's wave 1 is a design doc behind an owner gate. Twenty-odd separate gates
would serialise the release on the owner's calendar, so the designs are written in two
batches and ruled on in **one session, G0**, as #503's own rulings were.

**Batch 0 — surface designs (3 agents, documents only)**

| Agent | Tickets | Owns |
|---|---|---|
| A — tokens | #506, #507, #508, #509, #510 | one plan doc. Must settle: the `or` reading after `is`; `not` against `is`; bitwise not; the lambda admission rule and ambiguity table (run every case through `tree-sitter parse` as `AGENTS.md` requires); the `!=` / string-hole / constructor rules for `!`; macro recognition; the tail rule. Q3–Q10 |
| B — what is implicit | #511, #513, #514, #516, #518, #519, #520, #521 | one plan doc: the scope rule with corpus counts; the propagation opt-out and value-position rule; the borrow fallback and the `docs/DECLINED.md` lift text; the field-shadow binders; `mut` in signatures; the `move` rule with the cases always-`move` breaks; async blocks as values; `const` for published items. Q11–Q17 |
| C — names, records, declarations | #512, #515, #522, #523, #524, #525, #526, #528, and a proposed final list for #527 | one plan doc: dot resolution order and its diagnostic; record construction, patterns, update and shorthand; `errors`' `Display`/`From`; instance homes; `unsafe`; arrow-type lowering; the `return`/`continue`/`with`/`deriving` census with a before/after per shape; `par` eligibility. Q18–Q21 |

**Batch 1 — the turn, workspace designs and measurements (3 agents, documents and one test)**

| Agent | Tickets | Owns |
|---|---|---|
| A — the turn | #504 wave 1, #505 wave 1 | one plan doc: the rewrite list in order, with a commutation table (which pairs do not commute: `#510` before `#509`, `#506` before `#509`, `#510` before `#507`, the `#511` shadow-rename before anything that reads bindings, `#513`'s `--propagate` normalisation before `?` removal); which rewrites need Lattice (`#514`, `#518`, `#511`) and which are syntactic (`#509`'s `x.f ()` → `x.f!` is); the crate order; the g4 cut and g2 retirement conditions (§4). Reads batch 0's drafts |
| B — workspace | #529, #531, #532, #534, #538 wave 1s | one plan doc each or one combined: the interface file's contents, format, version and what is tracked; the semver rule table; the stability policy (what is frozen, Q22–Q24); the refactorings list; the rustc-skip invalidation list |
| C — measurements | #535 leaf 1, #536 leaf 1, #541 (3.1 baseline), #517 | `crates/voltaic-cli/tests/construct_census.rs` (new) and its doc; the driver-pass survey with the go/no-go recommendation; the terseness script and the 3.1 row of its table; `docs/DECLINED.md`'s three rows |

**G0 — owner ruling session.** Inputs: the three surface designs, the turn plan, the
workspace designs, the census counts and the #535 survey. Outputs: every question in §6
answered or deferred with a name against it. No EXECUTE starts before G0.

### 3.3 Phase 1 — foundation (no surface change)

**Batch 2**

| Agent | Tickets | Owns | Gate beyond §3.1 |
|---|---|---|---|
| A | #505 framework | `crates/voltaic-driver/vlt/{migrate,migrate4,respell,respell_loop,legacy}.vlt.md`, the new `crates/voltaic-driver/vlt/migrate4/page.vlt.md`, `crates/voltaic-cli/vlt/migrate_command.vlt.md`, `crates/voltaic-cli/tests/migrate4/` and `migrate4.rs` (doc 142 §2.5; *corrected 2026-12-23:* `migration.vlt.md` is SQL migrations, not the migrator, and `literate.vlt.md` is read, not edited) | `migrate` rewrites a `.vlt.md` page's code blocks and leaves its prose byte-identical (doc 142 §2.2); the gate shapes `Identical` (strict), `AlphaIdentical`, `NamedDifference`, `ItemSet`, `BoundsHoisted`, `Tests`, each with the sidecar unchanged (§2.3); the identity gate computed by the in-tree compiler alone (it reads both spellings in the window, as doc 101 §10.7 needed no wasm); one run applies every registered rewrite in order, writing the prefix that passed and naming the first rewrite that refused (§2.4) |
| B | #623 remainder | `crates/voltaic-lattice/vlt/{std_receiver,scheme,prelude}.vlt.md` and the import path in `crates/voltaic-cli/vlt/sig_import.vlt.md` | `.map`/`.filter`/`.collect` typed; `Vec.iter` through `Deref`; the std import on by default with the toolchain's std JSON pinned (R6); reviewed golden and sidecar diff |
| C | #516 | `crates/voltaic-driver/vlt/{scope,names}.vlt.md`, `crates/voltaic-diag/`, `crates/voltaic-lsp/` (semantic token), the field-shadow half of `crates/voltaic-driver/vlt/migrate4/shadow_rename.vlt.md` | each binder in the ruled scope refused with `VLT0302` and a `ui/` case; #497's reproduction a fixture; any shadow in the compiler's own source renamed in the same PR, alpha-identity gated (RESEARCH 1 counts them) |

Integrator: merge B, then A, then C (*corrected 2026-12-23:* C's rename needs A's
alpha-identity gate); regenerate sidecars; g2 chain refresh (B changes the compiler's
generated output); `fixpoint` on a clean clone.

### 3.4 Phase 2 — the additive window

Each ticket in this phase ships: parser/Lattice/emitter acceptance, `ui/` and `run/`
fixtures **in the 4.0 spelling**, its rewrite page and fixtures for #505, and its migration
entry for `docs/MIGRATION.md` (as a fragment file the integrator appends to, to avoid a
shared-file conflict).

**Batch 3 — tokens**

| Agent | Tickets | Owns |
|---|---|---|
| A | #510 then #509 | `crates/voltaic-lexer/vlt/{scan,lex,token}.vlt.md` (verbatim-body rule, glued `!=`), `crates/voltaic-parser/vlt/juxtapose.vlt.md`, `macro_call` and the postfix/application functions of `crates/voltaic-parser/vlt/{operand,expr}.vlt.md`, `crates/voltaic-emit/vlt/{method,expr}.vlt.md` (`is_print_call` arity), the new `crates/voltaic-driver/vlt/macro_names.vlt.md` and the four lists it replaces (doc 139 §9); rewrite pages `migrate4/{macro_call,bang_call}` |
| B | #506, #507 | `crates/voltaic-parser/vlt/{pattern,match_rows}.vlt.md`, the operator and boolean functions of `expr.vlt.md`, `lambda` and its slot scan in `operand.vlt.md`, the operator precedence table; keyword changes handed to the integrator; rewrite pages `migrate4/{words,lambda}` |
| C | #515, #508 | `crates/voltaic-parser/vlt/{label,datatype,signature}.vlt.md`, the unit-tail check in `operand.vlt.md` (deleted, `VLT0113` retired), `crates/voltaic-emit/vlt/{datatype,binding,control,item}.vlt.md`, and **Lattice's block typing**: a block whose last line is a statement has type `()`, which is what lets `main =` drop its signature (doc 139 §1.2 finding 2: at 3.1.0 that is `VLT0128`); rewrite pages `migrate4/{record,unit_tail}` |

*Corrected 2026-12-23 (doc 139 §9, §10 R1):* `operand.vlt.md` is edited by all three
agents (#510's `macro_call`, #509's postfix, #507's `lambda`, #508's unit tail) and
`parser/vlt/expr.vlt.md` by A and B. Ownership of those two files is **by function**, as
listed, and the integrator merges **A, then B, then C**, each rebased on the one before. If
A's or B's design needs a function the other owns, it goes in the hand-off, not the edit.
The alternative, splitting `operand.vlt.md` into pages before the batch, is the
integrator's call if the rebases conflict.

**Batch 4 — names and inference**

| Agent | Tickets | Owns |
|---|---|---|
| A | #512 | `crates/voltaic-driver/vlt/{resolve,names,dependency}.vlt.md` and the new `dotted.vlt.md` (doc 141 §1.4), the path variant in `crates/voltaic-ast/vlt/expr.vlt.md`, path printing in `crates/voltaic-emit/vlt/expr.vlt.md`, go-to-definition and hover in `crates/voltaic-lsp/`; rewrite page `migrate4/dotted` |
| B | #514, #518, #519 | `crates/voltaic-lattice/vlt/{infer_mode,mode}.vlt.md`, `crates/voltaic-driver/vlt/{borrow,capture}.vlt.md`, `mut`/`move` emission in `crates/voltaic-emit/vlt/binding.vlt.md`, inlay hints in `crates/voltaic-lsp/` (a different module from A's); rewrite pages `migrate4/{borrow,mut,move}` |
| C | #513, #520, #521 | `crates/voltaic-lattice/vlt/{infer_row,effect,termination}.vlt.md`, `crates/voltaic-driver/vlt/{effect,colourless,const_eval,awaited}.vlt.md`, `async fn`/`const` emission in `crates/voltaic-emit/vlt/item.vlt.md`; rewrite pages `migrate4/{propagate,async,const}` |

#513 in the window is the **switch**, not the flip: propagation stays behind
`@!voltaic::propagate`, and the ticket's rewrite is `--propagate` extended to every file.
#521 lands last in the batch, alone, with its reviewed golden diff and its own seed refresh.

*Corrected 2026-12-23 (docs 140 and 141):*

- **#513 and #518 depend on #623** (batch 2 B), as #514 does; batch 4 cannot start before
  batch 2 B has merged. Inferred error unions under propagation (doc 105 §6) are a leaf of
  #513, not a follow-up (doc 140 §7.2).
- **#514's and #511's rustc-reported cases go in `tests/check/`**, not `tests/ui/`: the
  error is rustc's, mapped back (doc 140 §6.6, §5.6).
- **#518 treats a local named in a `rust` block's body as possibly mutated** (doc 141
  §5.7), or rustc's `E0596`/`E0384` maps back with a help.
- **#521 never infers `const` for an interior-mutable value** (`Cell`, `RefCell`, atomics,
  `Mutex`, anything holding `UnsafeCell`): a fresh value per use would be a silent change
  (doc 141 §5.7). It is a type-shape check Lattice can make, with a `ui/` or `run/` case;
  and per doc 140 Q-F (ruled), a published module-scope value stays `pub const` and a
  published function gets no `const fn`.

**Batch 5 — declarations and the rest**

| Agent | Tickets | Owns |
|---|---|---|
| A | #511 | `crates/voltaic-driver/vlt/scope.vlt.md` (after #516), Lattice binding, the typo lint `VLT1008` in `crates/voltaic-diag/` and `tests/lint/`, `tests/check/` for the rustc-reported cases; rewrite pages `migrate4/reassign` and the inner-shadow half of `migrate4/shadow_rename`. **In this order, in one PR** (doc 140 §5.3, Q-C ruled): the rename over every tracked corpus (compiler included, alpha-identity gated); then the 4.0 meaning of an inner-scope `=`, every corpus byte-identical; then a g2 chain refresh |
| B | #522, #523 (same-file case), #525 | `crates/voltaic-parser/vlt/{datatype,type_class,class_block,signature}.vlt.md`, `crates/voltaic-lattice/vlt/kind.vlt.md`, `crates/voltaic-emit/vlt/{datatype,item}.vlt.md`; rewrite pages `migrate4/{newtype,arrow_type,headers,given}` |
| C | #524, #526 (`continue`, `with`, `deriving`; `return` census only), #528 | `crates/voltaic-parser/vlt/item.vlt.md`, `examples/{extern_export,unsafe_class,raw_borrow,function_pointer}.vlt.md`, `docs/GRAMMAR.md`, `crates/voltaic-driver/vlt/parallel.vlt.md`, the `par` code action in `crates/voltaic-lsp/`; rewrite pages `migrate4/{hatch,with,continue}` |

B and C both name `item.vlt.md` in different crates (emit and parser); batch 3 C also
touched `emit/item.vlt.md`, which is why it is a different batch. Batch 5 B's
`signature.vlt.md` was batch 3 C's too (#508's `: ()`), likewise a different batch.

*Corrected 2026-12-23 (doc 141 §7.1, Q19 ruled):* `continue` is culled, so its rewrite is
written here and runs at the crossing as each crate's second commit (§3.5); it is gated on
tests, not identity, and must run **after #511's shadow rename**. `return` is decided after
#513's switch, on a re-census with doc 141 §7.2's shape columns. *Ruled 2026-12-28:* the re-census
was taken (batch 5) and the owner culled `return` from 4.0; doc 141 §7.2 records the ruling
and measures the rewrite.

**Batch 6 — tools that print or colour the surface, and the whole-corpus dry run**

| Agent | Tickets | Owns |
|---|---|---|
| A | formatter waves of #506–#526 | `crates/voltaic-fmt/` whole. It prints the 4.0 canonical form, and `./vlt-fmt.sh --check` checks **only crates marked `g4` in `seed/GENERATION`** until the turn ends (the column's first real dispatch, Q2) |
| B | tree-sitter and highlighter waves | `tree-sitter-voltaic/` (grammar and `test/corpus/`), `editors/`, `crates/voltaic-cli/tests/editors.rs`. The grammar reads both spellings in the window. **First leaf, before any respelled corpus reaches `editors.rs`:** fix the call-statement merge, where a call line (`assert_eq a b`, `print "x"`) followed by a binding parses as one binding with no `ERROR` node (doc 139 §1.2 finding 5, §10 R4); #510 turns ~6,000 macro calls into exactly that shape. A `test/corpus/` case pins it |
| C | #505 waves 2–3 | the registry in doc 142 §3.1's order, one test per row of doc 142 §3.3's commutation table, and `crates/voltaic-cli/tests/migrate4_dry_run.rs`: `voltaic migrate --dry-run` over every crate, `examples/`, `tests/golden/` and the fixture directories not on `tools/literate/stay.txt`, compared with a recorded list of refusals, each named as manual in its design (doc 142 §4.3) |

**G1 — owner approves the cut.** Evidence: every 4.0 spelling parses; the dry run migrates
every crate and example with byte-identical Rust, or names each refusal; the list of design
deviations found during implementation.

### 3.5 Phase 3 — the turn (§4 has the reasoning)

**T1 — integrator only.** Build `seed/voltaic-g4.wasm` from the tree as it stands: a
compiler that **reads** 4.0 and is **written in** 3.x, which is doc 100 §1.3's base case
exactly. Add `g4` to `GENERATIONS`, `moon run :seed-refresh-g4`, `SEED.md`'s identity table
(`compiles: g4`, `built by: the g2-written tree`), `blob.rs`'s hash, and an
`across_the_turn` run over the examples in the 4.0 spelling. `ACCEPTS` stays `g2`.
*Refined 2026-12-23 (doc 142 §5.2):* the commit also edits the four places that assume one
generation (`support.rs`'s `the_accepted_surface_matches_the_trees_source`,
`GENERATIONS` with its stale `g1`, `fixpoint.rs`, and `bootstrap.sh`'s `g2)` arm), and
`built by: g2` holds in its strict form because every crate is still `g2`. Then
`voltaic-diag` crosses alone as a pilot (doc 142 §6.1).

**Batch 7 and batch 8 — the crates cross.** One commit per crate, in `seed/GENERATION`'s
order: `voltaic migrate crates/<crate>/vlt`, then any hand edits the migrator reported as
manual, then `voltaic fmt` (*corrected 2026-12-23:* `VOLTAIC_MIGRATE_CRATE` no longer
exists in the tree; the 4.0 apply is scoped by its path, doc 142 §2.4). The integrator flips the crate's `GENERATION` line
to `g4` in the same commit (a shared file, so agents do not). Parallel is safe because the
gate is byte-identical generated Rust per crate, so no crate's sidecar or Rust changes
under its dependants.

| Batch | Agent A | Agent B | Agent C |
|---|---|---|---|
| 7 | `-lexer`, `-ast`, `-parser` (`voltaic-diag` is T1's pilot) | `-lattice`, `-fmt`, `-ts`, `-emit` | `-driver` (the largest) |
| 8 | `-lift`, `-fuzz`, `-bench`, `-mcp` | `-lsp`, `-dap` | `-cli`, `-seed` |

Each crate gets a **second** commit for #526's `continue` rewrite (Q19 culled it), gated
on tests unchanged in count and result rather than on identity, since a guard in place of
`continue` is different Rust; a third of the same shape for `return`, which the owner culled on 2026-12-28 (doc 141 §7.2;
the rewrite is `migrate4/return_tail.vlt.md`, `--only return`, run after `continue`'s).
No change to the compiler's behaviour lands during batches 7–8 and the g2 blob is frozen
(doc 142 §5.3); the integrator merges in `seed/GENERATION` order whichever agent finishes
first, `voltaic-seed` last.

**Batch 9 — the user-facing corpora**

| Agent | Owns |
|---|---|
| A | `examples/` and `tests/golden/` |
| B | the fixture corpora under `crates/*/tests/` that are not plain by design (`tools/literate/stay.txt` keeps `tests/migrate/**` and `tests/fmt/**` in their old spellings, on purpose) |
| C | `www/` (the book), `docs/canonical/`, the `editors/` samples, the MCP reference pages |

**Batch 10 — refusal**

| Agent | Owns |
|---|---|
| A | lexer and parser refuse every retired spelling with `VLT0118` and the replacement in the help, **by a check after parsing that `migrate`'s entry point skips**, so the installed 4.0 migrator still reads 3.x (Q5; doc 142 §2.4, OQ5); the keyword table cut to the approved set (bar `instance`, Q20) by the integrator |
| B | the semantic flips: propagation by default (the attribute retired and refused), `=` mutating an outer binding from an inner scope, a written `mut`/`move`/`async`/`const` refused |
| C | one `ui/` case and one `retired_*` migrate fixture per refusal; `across_the_turn` updated; `ACCEPTS` to `g4` |

Integrator: g4 chain refresh (the blob now refuses 3.x); `fixpoint` green on **two
independent clean clones**; only then delete `seed/voltaic-g2.wasm`, drop `g2` from
`GENERATIONS`, and record the retirement in `SEED.md` as row 102 §3.1 did for g1.

**G2 — the turn is complete.** No crate is `g2`; the g2 blob is gone; the dry run reports
nothing left; every 4.0 example runs.

### 3.6 Phase 4 — workspace and certification

| Batch | Agent A | Agent B | Agent C |
|---|---|---|---|
| 11 | #529 interface file: `crates/voltaic-lattice/vlt/sidecar.vlt.md`, `crates/voltaic-driver/vlt/{compile_dir,compile_tree,publish}.vlt.md`, packaging (`scripts/validate-crate-packaging.sh`, manifests) | #535 core IR if go: the core definition, then one feature at a time into a desugaring (`crates/voltaic-driver/` pass pages other than A's, `crates/voltaic-emit/`), byte-identical goldens after each | #534 `voltaic refactor` and `voltaic diff --semantic`: new `crates/voltaic-cli/vlt/refactor_command.vlt.md`, rename in `crates/voltaic-lsp/` |
| 12 | #530 cross-file units, `deriving via`, open records, typestate, instances (and #523's foreign-type and constructor-class instances, which lift `AGENTS.md`'s *instance in the same file as its class*): `crates/voltaic-driver/vlt/{via,open_record,typestate,unit_row,specialise}.vlt.md`, emit counterparts, `examples/cargo-project` | #531 semver: a diff over interface files in Lattice, `crates/voltaic-cli/vlt/semver_command.vlt.md` (new), `.github/workflows/` | #624 remainder bar union-of-`R`: `crates/voltaic-lattice/vlt/{conflict,declarations,capability}.vlt.md` |
| 13 | #533: leaf 1 measurement on five dependencies, owner decision, then the cache and `--deny` over the closure (`crates/voltaic-lift/`, a new cache page in the driver, `sig_command.vlt.md`) | #538: `crates/voltaic-driver/vlt/cache.vlt.md`, test reuse in `crates/voltaic-cli/`, `benchmarks/REPORT.md` | #540, reduced (§5): baseline per crate, the CI ratchet in `.moon/`, the exception list in `docs/STATUS.md` |

If #535 is no-go at G0, batch 11's B slot takes #538 and batch 13's B slot is free.

### 3.7 Phase 5 — smaller, freeze, documents

| Batch | Agent A | Agent B | Agent C |
|---|---|---|---|
| 14 | #536 removals, one per owner ruling, each with its crate edits, a `docs/DECLINED.md` row and a migration rewrite or the stated reason for none | #541 on the 4.0 tree: the script's output and the three-row table (generation 1, 3.1, 4.0) | #542 migration guide, assembled from the per-ticket fragments, held to its fixtures by `migration_guide.rs` |
| 15 | #527 close the cull: `crates/voltaic-cli/tests/keyword_usage.rs`, `editors.rs`, the keyword table (`instance` leaves now), `docs/GRAMMAR.md`'s keyword paragraph | #532 edition marker and dispatch in parser and driver, with a test-only second edition for the fixture (Q23), `docs/RELEASING.md`, the policy page | the book (`www/`): every page in the 4.0 surface, compiled by `site.rs` |
| 16 | reference documents regraded: `docs/GRAMMAR.md`, `docs/DECLINED.md`, `docs/CONFORMANCE.md`, `docs/STATUS.md` | `CHANGELOG.md` and the release notes; version to 4.0.0 | the 4.0 acceptance scripts (§8), adapted from `.tmp/accept/` |

Then the release gate (§8). `#517` lands any time after G0, by whichever batch has a free
docs slot; batch 1 C is the default.

### 3.8 Diagnostic codes, allocated

Added 2026-12-23. Docs 139–141 each proposed numbers and left the catalogue
(`crates/voltaic-diag/vlt/code.vlt.md`) to the integrator. Checked against the catalogue on
`9bfb6bce` and against every number any plan document has named (`git log -S` over
`crates/` and `docs/`), two proposals collided, and are moved:

- **`VLT0146`** was proposed by both doc 140 (#521, module value not const) and doc 141
  (#515). #515 keeps it, with its neighbours `0147`–`0149`; #521 takes **`VLT0150`**, still
  beside `VLT0145` *ConstIneligible*.
- **`VLT0712`** (doc 140, #513) is reserved: doc 112 §8 records *"VLT0712 is assigned to
  this plan and unused"*. #513 takes **`VLT0717`**, the next free effect-row number.
- Doc 140's lint `VLT1010` collides with nothing, and is moved to **`VLT1008`** so the lint
  band stays contiguous after `VLT1007`.

Also avoided: `VLT0107` and `VLT0122`, which the catalogue no longer lists but which plans
used and retired (`code.vlt.md`: *a number is never reused*).

| Code | Name | Ticket | Batch | Design |
|---|---|---|---|---|
| `VLT0146` | `ConstructionShape` | #515 | 3 C | doc 141 §2.6 (its RESEARCH may fold this into `VLT0143` *RecordShape*; the number then stays unassigned) |
| `VLT0147` | `FromShape` | #522 | 5 B | doc 141 §3.6 |
| `VLT0148` | `OwnTypeClassBlock` | #523 | 5 B | doc 141 §4.6 (narrowed by the owner's ruling of 2027-01-01 to an attributed block of this file's class under its type) |
| `VLT0149` | `ImplPosition`, **reserved** | #525 | 5 B | doc 141 Q11 (ruled): added only if rustc's mapped `E0562` reads badly; otherwise never assigned |
| `VLT0150` | `ModuleValueNotConst` | #521 | 4 C | doc 140 §10.5 (proposed as `0146`) |
| `VLT0152` | `UnknownEdition` | #532 | 15 | doc 143 (proposed as `0150`, which #521 holds; `0151` skipped because it already appears in `tests/snapshots/generated_rust.txt`) |
| `VLT0170` | `OrAfterIs` | #506 | 3 B | doc 139 §3.5 |
| `VLT0171` | `LambdaShape` | #507 | 3 B | doc 139 §4.5 |
| `VLT0172` | `ApplyAfterCall` | #509 | 3 A | doc 139 §6.5 |
| `VLT0173` | `GluedNotEqual` | #509 | 3 A | doc 139 §6.5 |
| `VLT0174` | `MacroAmbiguous` | #510 | 3 A | doc 139 §7.5 |
| `VLT0302` | `FieldShadow` | #516 | 2 C | doc 140 §3.5 |
| `VLT0303` | `MixedPatternAssignment` | #511 | 5 A | doc 140 §5.5 |
| `VLT0502` | `DottedHeadAmbiguous` | #512 | 4 A | doc 141 §1.6 |
| `VLT0503` | `UnknownDottedHead` | #512 | 4 A | doc 141 §1.6 |
| `VLT0717` | `PropagationAmbiguous` | #513 | 4 C | doc 140 §7.5 (proposed as `0712`) |
| `VLT0908` | `InterfaceNewerMajor` | #529 | 11 | doc 143 |
| `VLT0909` | `InterfaceNewerMinor` (warning) | #529 | 11 | doc 143 |
| `VLT1007` | `ParallelEligible` (lint, `allow`) | #528 | 5 C | doc 141 §8.2 |
| `VLT1008` | `TypoBinding` (lint) | #511 | 5 A | doc 140 §5.5 (proposed as `1010`) |

Retired, never reused: **`VLT0113`** *UnitTail* (#508, batch 3 C), at refusal
**`VLT1003`** *ShadowedBinding* (#511, batch 10), and **`VLT0145`** *ConstIneligible*
(#521, the owner's ruling of 2027-01-02: `VLT0150` replaces it at module scope, doc 140
§10.9). Every retired spelling is **`VLT0118`**
*RetiredSpelling* with the replacement in its help. Messages changed, codes kept:
`VLT0120` (#523), `VLT0128`'s help (#508), `VLT0136` (#525), `VLT0140`'s help (#506),
`VLT0705` extended to the kind mismatch (#513). The names are proposals for the
implementing agent; the numbers are allocated, and docs 139–141 cite them.

---

## 4. The self-hosting constraint

### 4.1 The constraint

The compiler's `.vlt.md` can only use syntax the seed reads (`AGENTS.md`: *a surface row
the seed cannot parse must refresh the seed in the same commit*), and a ruling that
**refuses** a 3.x spelling forces the compiler's own source off that spelling before the
refusal lands, or the tree stops bootstrapping, on a clean clone, where it is not seen
locally.

### 4.2 The route

The plan uses both mechanisms the repository has proven, each where it fits:

1. **During the window (batches 2–6), g2 chain refreshes.** Each batch only *adds* what the
   compiler reads; the compiler's source does not change; so the previous blob bootstraps
   the tree directly and one or two builds is the whole chain, as for `|>` and `catch`.
   This is `SEED.md`'s ordinary case and needs no new generation.
2. **At the cut (T1), a new generation.** Once every 4.0 spelling parses, the tree is a
   compiler that reads 4.0 and is written in 3.x. It builds `voltaic-g4.wasm`, `compiles:
   g4`, `built by: the g2-written tree`. That is doc 100 §1.3's ordering, and it satisfies
   §1.2's invariant in its original, strict form, with no appeal to the refresh chain.
3. **The crossing (batches 7–8), one crate per commit**, as row 103 leaf 6 did: the
   `GENERATION` column flips `g2` → `g4` per crate, with a reviewable state after each.
   `voltaic migrate` with `VOLTAIC_MIGRATE_CRATE` writes the crate; its gate is
   byte-identical generated Rust, computed by the in-tree compiler, which reads both
   spellings (doc 101 §10.7: the gate needs no wasm). The gate path still covers the whole
   corpus, as doc 101 §10.15 insists.
4. **Refusal (batch 10), then a g4 chain refresh**, then **g2 retirement** under row 102
   §3.1's two conditions: no `g2` line left, and `fixpoint` green from two independent
   clean clones.

### 4.3 Why cut a generation at all, when 3.0 did not

`SEED.md` says an addition no longer needs a generation, and 3.0 did its retirements by
chain. 4.0 is different in three ways, which is the case for #504 as filed:

- **4.0 changes meaning, not only spelling** (fact 4). A labelled boundary gives the
  semantic flips one place to happen, after which every crate is known to be on the new
  rules.
- **The column becomes useful.** `seed/GENERATION` says the column *"is validated, not
  dispatched on"*. During this turn it can carry real work: the formatter and `vlt-fmt.sh`
  check the 4.0 canonical form only on `g4` crates (batch 6 A), which is what makes a
  one-crate-at-a-time crossing possible with the formatter gate armed.
- **4.0 is the freeze** (#532). The g4 blob is the seed of the frozen surface, and editions
  after it are a user-code mechanism, not a seed one (Q24).

The cost is one extra megabyte for the duration of the turn. *Corrected 2026-12-23 (doc
142 §1 fact 5):* the g2 blob is 3,514,014 bytes, so it is about 3.5 MB, twice (T1 and the
refusal's g4 chain refresh). The alternative, a long run of
g2 chain refreshes with the source migrated ruling by ruling, is possible and is recorded
as the fallback if the owner prefers it (Q2): it would interleave the crossing with each
ruling and lose the single reviewable boundary.

### 4.4 The one ordering that the window cannot hide

*Closed 2026-12-23:* doc 139 §2.3 shows a bare glued `name!` can be read both ways under
its §7.1 recognition rule, which the owner accepted, so batch 3 A stays one PR and R3 is
closed. The paragraph below is kept as the fallback it was.

If the #509 design finds that a bare glued `name!` cannot be read both ways (fact 4), the
window splits in two: #510's acceptance → migrate the corpus and the compiler off
`name! \->` (a g2 chain, as `export` → `pub` was) → refuse the 3.x macro spelling → only
then accept `f!`. The plan's batch structure survives this; batch 3 A becomes two PRs with a
crossing of the macro rewrite between them.

---

## 5. The research tickets

| Ticket | Verdict | Reason |
|---|---|---|
| **#537** one package as several Rust crates | **Move to a later 4.x.** | It changes nothing the freeze covers (the split is hidden in `target/`), so it does not have to land before 4.0.0. Its known limits (orphan rules, privacy, cycles, generic code compiled in the user anyway) make a decline a likely outcome, and its leaf-1 experiment is a cold-and-incremental timing study that would compete for the machine with the turn's gates; `AGENTS.md` records what happens when builds run concurrently on this box. It also touches packaging (`include`) and the seed, both of which are moving during 4.0. Run the experiment after 4.0.0 ships. |
| **#539** output shaped by proofs, no `unsafe` | **Move the emitter rule to a later 4.x; the leaf-1 IR experiment may run in 4.0 if a slot is free.** | It changes generated Rust, and every gate of the turn is byte-identical generated Rust: an emitter change during batches 2–10 makes each identity failure ambiguous. After the freeze it is legal only if #532 does not freeze generated bytes (Q22 recommends it does not), so the policy must be ruled first. |
| **#540** the compiler certifies itself | **In scope, reduced:** baseline per crate, a CI ratchet that fails on any increase, and the exception list in `docs/STATUS.md`. Driving each crate to zero moves to 4.x. | #503's acceptance criterion already allows *"or the exceptions are listed with reasons"*, and the ticket's own honest limit says `diverge` freedom may be unreachable for a parser. Per-crate rewrites to remove panics must come after the turn, or every crate is rewritten twice, and they cut across every batch's file ownership. #500 is closed; RESEARCH should confirm the solver stayed (the ticket assumes it). |

Two more tickets are research in all but label and get the same treatment: **#533**
(owner decides after leaf 1 whether lift coverage is high enough; a decline is recorded),
and **#535** (go/no-go after the survey in batch 1).

---

## 6. Risks and owner questions

Each question is one the tickets leave open or that two tickets answer differently. The
recommendation is this plan's; none is a ruling.

### 6.1 The turn

- **Q1. What is the new generation called?** The tree has `g2` only; 3.x was g2 refreshed;
  and #136 already used *"Generation 3"* for kinds beyond `* -> *`. *Recommend `g4`*,
  matching the release and avoiding #136's name, with `SEED.md` noting that no `g3` blob
  existed.
- **Q2. Cut a generation, or continue g2 chain refreshes?** *Recommend cutting g4* (§4.3),
  with the chain as the documented fallback.
- **Q3. Does the turn use `seed/GENERATION`'s column to scope the formatter gate?**
  *Recommend yes* (batch 6 A); otherwise the formatter cannot print 4.0 until every crate
  has crossed.
- **Q4. What happens to 3.x users between G1 and 4.0.0?** The window's spellings are not
  frozen, and #623 changes generated output. *Recommend no 3.2.0 from the window*; main's
  version becomes `4.0.0-dev` and `CHANGELOG.md` collects under *Unreleased — 4.0.0*.
- **Q5. Which old generations does the 4.0 migrator read?** 3.x reads 0.x and 2.0
  directly (`MIGRATION.md`). *Recommend 3.x only*, with 2.0 and 0.x users told to pass
  through 3.1.0 first; the release gate (§8) tests that route.

### 6.2 Surface (batch 0 A)

- **Q6. The sketch in #503 writes `text.trim!.parse`.** Under ruling 5 `parse` is a
  no-argument call and should be `.parse!`. *Recommend: a typo; `.parse!`.*
- **Q7. Does ruling 5 cover `.must`, a refinement's implied `len`, and method sections?**
  3.0 made `.must` a call spelled without `()`, and #321 11c writes `where len > 0`.
  *Recommend:* `!` on every call, `.must!` and `len! > 0` included, because the ruling
  says *every*; a section `(.is_ascii_digit)` stays bare because it is a function value,
  not a call (#509 RESEARCH 5).
- **Q8. `or` after `is`.** `x is A or y > 0`: *Recommend* `or` continues the pattern while
  what follows parses as a pattern, so a disjunction with a test is written `(x is A) or
  y > 0`, with a `ui/` case and a help that says so.
- **Q9. Bitwise not.** *Recommend* `not x` emits `!x` for every type, which is Rust's own
  overloading through `Not`; `&`, `|` and `^` stay symbols; `and`/`or` are the
  short-circuit pair only.
- **Q10. Ruling 4 against inferred return types.** *"No result type written means none"*
  contradicts the same sketch's `load path = … Ok (number * 2)`, which has no signature and
  returns a value. *Recommend:* a body ending in a statement returns `()`; a body ending in
  an expression returns it, inferred as today.

### 6.3 What is implicit (batch 0 B)

- **Q11. The `=` scope rule (#511).** *Recommend* the ticket's proposal: same depth is a
  new binding (a Rust shadow, so its type may change); an inner scope, including a closure
  body, mutates the outer binding; a rewrite renames existing inner shadows before the flip;
  a binding written and never read is a lint. Risk: 969 `:=` in the compiler, and every
  inner-scope shadow changes meaning silently if the rewrite misses one; the identity gate
  catches it only if the shadow changes the Rust, which it always does (`let` against
  assignment).
- **Q12. The propagation opt-out (#513).** *Recommend `~`*, which 3.0 already ships. The
  value-position rule: a fallible call whose result goes where Lattice knows a `Result` or
  `Option` is expected is not propagated; where the expected type is unknown, a diagnostic
  asks for `~` or a type rather than guessing.
- **Q13. The borrow fallback (#514).** *Recommend:* where the callee's signature is
  unknown, the argument is passed as written and rustc's error maps back with a help
  suggesting `&x`; an explicit `&x` stays legal; no visible mark for `&mut`, an inlay hint
  instead (the callee's signature decides, so it is not the caller's choice). Needs the
  `docs/DECLINED.md` lift (*Deleting the expression-level `&x`*) ruled with its limits.
- **Q14. `mut` in signatures (#518).** `&mut Self` survives. *Recommend* `mut` contextual
  in type position, listed beside the keywords in #527.
- **Q15. `const fn` and `#[must_use]` (#521).** *Recommend* `const` inferred only for
  private items (a published `const fn` is an API promise), and `#[must_use]` **not** in
  4.0: it adds warnings to every program that ignores a pure result, and the compiler's own
  `moon run :lint` is `-D warnings`.
- **Q16. `move` (#519).** *Recommend* the minimal rule (escaping closures and consumed
  captures) rather than always-`move`, since always-`move` changes which captures the caller
  may still use.
- **Q17. An `async` block as a value (#520).** Needs a spelling; *recommend* the design
  propose one and the owner choose; no recommendation without the design's census.

### 6.4 Names and declarations (batch 0 C)

- **Q18. `unsafe` (#524, epic open question 10).** *Recommend: not a keyword; written in a
  `rust` block*, matching the target keyword list, with `examples/unsafe_class.vlt.md`
  rewritten to build that way.
- **Q19. `return` and `continue` (#526).** The compiler has about 2,400 `return` and 725
  `continue` outside strings, many as `… else return None`. That is the largest hand
  rewrite in the release, and its gate is weaker (tests, not identity). *Recommend:* cull
  `continue`, `with` and `deriving` in 4.0; decide `return` after #513 lands and the census
  shows how many remain, with keeping it as a recorded exception an acceptable outcome (the
  ticket allows it). *Ruled 2026-12-28: `return` is culled* (doc 141 §7.2), after
  the re-census showed propagation removes under 8% of the sites.
- **Q20. `instance` and #530.** Foreign-type and constructor-class instances need
  cross-file facts. *Recommend:* #523 retires `instance` for the same-file case in the
  window and the rest with #530; `instance` is the last word to leave the keyword list, in
  #527. Note the conflict: `AGENTS.md` records that *an instance sits in its class's file*
  is **kept by the owner's decision on #79 Q4**, *"because nothing here needs it lifted"*,
  while #530 asks for class instances across files. #530's survey needs that decision
  revisited explicitly, not lifted by implication.
  **Ruled 2026-12-28 (owner, relayed to #530's agent):** the rule is **lifted for 4.0**.
  An instance may live in any file; its header and members travel through the sidecar
  (the interface file once #529 lands). A type of another file or crate, a foreign type
  and a type constructor take doc 141 §4.1's top-level class block; an instance of a
  class over a type constructor away from its class is published in its own file's
  sidecar and reached by importing the class's name from that file. `AGENTS.md`'s two
  bullets record it; `crates/voltaic-cli/tests/cross_file_features.rs` pins it.

  **#530's survey, as far as the first pass went (2026-12-28).** What crosses a file and a
  crate boundary now, each with a case in `cross_file_features.rs`, and the fact it travels
  by:

  | feature | the fact | where it is read |
  |---|---|---|
  | a class's requirements | `Class.member requires …` (#33) | `settle_members_at`; a block under a type for a class of another file is lowered like a same-file class's when it writes no signature |
  | an instance for a type declared elsewhere | none: the top-level block is `instance` with the word deleted | the parser (`class_block_line`) |
  | a constructor-class instance away from its class | its source, as `| ` lines | `import_templates`, reached by importing the class's name from that file |
  | a template | its source (#79, #262) | `import_templates` |
  | a state-indexed literal | `|: markers Door __vlt_s` | `crate.typestate.mark_markers`, then the emitter's `PhantomTable`; the marker is as visible as the fields |
  | `@derive … via` a wrapper | none: an imported wrapper is accepted and rustc checks `W(&self.0)` | `crate.via.check` |
  | a unit of measure | `|: unit m 0:m:1` per public unit and `|: dimension 0:m:1 1:s:-1` per dimension the file declares a type for | `crate.units`: the parser is seeded with the imported units (`parse_seeded`), keeping their file's base order so `MPerS2` is named alike everywhere |
  | a function over an open record | `|: opens greet 0 __vlt_record_name name: String` | `crate.open_record.close_imported` |

  **Units and open records, the second pass (2026-12-29).** The two the first pass left
  are done, each with a two-file and a two-crate case in `cross_file_features.rs`, and
  both travel as lines of the interface file #529 made of the sidecar. *Units:* the
  dimension's wrapper and its operators are declared **once, by the file whose units it is
  made of**, for every dimension that file uses or derives; an importer imports the types
  it names and writes no operator. That is what keeps two importers from writing
  `impl Div<S<T>> for M<T>` twice and a downstream crate from writing an orphan impl
  between two upstream types, and its one cost is stated: a dimension the unit's file
  never wrote, or one combining units of two files, has no type, and an importer that
  measures one is refused (`VLT0141`) with the help to derive it there. *Open records:*
  the trait is published, and the file that **declares a record** implements it when it
  calls the function with that record, which is a foreign trait for a local type across
  crates and one writer per record within one. A record declared in a third file, called
  through the function by a file that does not declare it, is implemented by nobody and
  rustc reports the missing bound; the copied form (a body that moves a field out) is
  already refused when public.

  **What stays per file, and why.** `@linear` (#144) tracks a value from where its type
  is written in the file, and a linear type is checked in the file that declares it: a
  use in another file is not tracked. That is a property of the check, not of the
  interface file — the check would have to follow values through other files' bodies —
  and it is recorded here rather than lifted. `voltaic build` of a single file reads no
  imported units (it parses as before); `voltaic gen`, `check` and the crate paths do.
- **Q21. Function types (#525).** *Recommend* the design propose `u8 -> u8` as `impl Fn` in
  argument position and `fn` pointer elsewhere, with `Box (dyn …)` reachable through
  contextual `dyn`; no recommendation on return-position `impl Trait` without the design.

### 6.5 Workspace, freeze and docs

- **Q22. What does #532 freeze?** *Recommend:* the syntax, what a program means, the
  diagnostic codes, and the interface format's version policy; **not** the bytes of the
  generated Rust. Freezing the bytes would make #538, #539 and #537 major or edition
  changes.
- **Q23. #532's acceptance needs a file in an older edition building after a newer one
  exists, but 4.0.0 ships only one edition.** *Recommend* a test-only second edition that
  exercises the dispatch, so the mechanism is proven before a real second edition is needed.
- **Q24. Editions and seed generations.** *Recommend:* editions are for user code; seed
  generations stay for the compiler's own source; the compiler's source may be written in
  the newest edition only.
- **Q25. Is the interface file tracked in git (#529)?** *Recommend yes*, like `.vlt.sig`
  today, with a drift gate; merge the signature, hash and skeleton sidecars; keep the source
  map separate (its reader is diagnostics, not dependants).
- **Q26. The census's third corpus (#536).** *Recommend* the nixos-dotfiles Voltaic corpus
  that doc 101 §10.16 already measured the migrator on.
- **Q27. Who writes the migration entries (#542)?** *Recommend* each ticket writes its own
  entry as a fragment; #542 assembles.

### 6.6 Risks without a question

- **R1. #505's literate support is on the critical path** (fact 2): nothing retires until
  it ships. It is batch 2 A, alone on those files.
- **R2. #507 may end in a decline** (the ticket allows it). The batch structure does not
  depend on it; if declined, `\` stays and #527's list is unchanged by it.
- **R3. The `!` collision** (§4.4) may split batch 3 A in two. *Closed 2026-12-23* by doc
  139 §2.3.
- **R4. The rewrites that need Lattice** (#514, #518, #511) are the ones most likely to be
  refused by the identity gate on the compiler's own source. *Corrected 2026-12-23 (doc
  142 §3.4):* #511's two rewrites need the resolver, not Lattice; #513's `propagate`
  joins the list (327 hand-written `?` only #623's signatures let inference supply). Batch 6 C's dry run exists to
  find them before G1, not during the crossing.
- **R5. Concurrency on this machine.** `AGENTS.md` records blaze OOMs, tmpfs exhaustion and
  the `watch` flake. Three agents is the ceiling; integrators run gates through moon (cargo),
  not blaze, and check `free -h` and `df -h /run/user/1000` before reading a failure.
- **R6. #623 and reproducibility.** A default std import makes committed sidecars depend on
  the toolchain's std JSON. The bootstrap from the blob must not depend on it; the pinned
  toolchain is an input recorded in `SEED.md`.
- **R7. id_effect#216** is open. #624's union of `R` should move to the release after it
  lands (Q30 below).
- **R8. #521's and #519's golden diffs** change the compiler's own generated Rust, so each
  needs a seed refresh of its own and must not share a PR with a respelling.
- **Q28. #505 wants one command run once.** 3.x's guide says *one pass per run*.
  *Recommend:* the default 4.0 pass runs every registered rewrite in order in one
  invocation, each gated, with the per-rewrite flags kept for review.
- **Q29. #531's CI job.** *Recommend* it runs on this repository from the first 4.x minor
  release, since 4.0.0 is itself a major bump and the job has nothing to compare against.
- **Q30. #624's union of `R`.** *Recommend:* split it to a ticket against the release after
  id_effect#216; the rest of #624 stays in 4.0 (batch 12 C).

---

## 7. Register

Status column as doc 89's legend. All rows `not-started` on 2026-12-23. The same day, the
wave-1 designs were written and ruled on: #506–#510 in doc 139, #511, #513, #514, #516,
#518–#521 in doc 140, #512, #515, #522–#526, #528 and #527's proposed list in doc 141, and
#504 and #505 in doc 142. Those rows stay `not-started` because no implementation has.

| Ticket | Batch(es) | Gate before EXECUTE | Status |
|---|---|---|---|
| #504 generation-4 seed | 1 (plan: doc 142), T1, 7–8, 10 | G0, G1 | `not-started` |
| #505 4.0 migrator | 1 (plan: doc 142), 2, 3–5 (rewrites), 6, 7–9 | G0 | `in-progress` 2026-12-24 (batch 2: framework, gate shapes, `shadow_rename` registered) |
| #506 `and` `or` `not` | 0, 3, 6, 10 | G0 | `not-started` |
| #507 bare lambdas | 0, 3, 6, 10 | G0 (may decline) | `not-started` |
| #508 no trailing `()` | 0, 3, 6 | G0 | `not-started` |
| #509 `!` calls | 0, 3, 6, 10 | G0 | `done` 2026-12-31 (the fallback flipped after batch 10; doc 139 §2.3) |
| #510 macros as calls | 0, 3, 6, 10 | G0 | `not-started` |
| #511 `=` reassigns | 0, 5, 6, 10 | G0 | `not-started` |
| #512 dotted paths | 0, 4, 6, 10 | G0 | `not-started` |
| #513 propagation by default | 0, 4, 10 | G0 | `not-started` |
| #514 call-site borrows | 0, 4, 10 | G0 + `DECLINED.md` lift | `done` 2026-12-31 (batch 4; no retired spelling at 10, doc 140 §6.5) |
| #515 labelled records | 0, 3, 6, 10 | G0 | `not-started` |
| #516 field-shadow rule | 0, 2 | G0 | `done` 2026-12-24 (batch 2) |
| #517 `DECLINED.md` rows | 1 | none | `not-started` |
| #518 `mut` inferred | 0, 4, 10 | G0 | `not-started` |
| #519 `move` inferred | 0, 4, 10 | G0 | `not-started` |
| #520 `async` inferred | 0, 4, 10 | G0 | `not-started` |
| #521 `const` inferred | 0, 4, 10 | G0 | `not-started` |
| #522 `newtype`/`errors` into `data` | 0, 5, 10 | G0 | `not-started` |
| #523 `instance`/`given` retired | 0, 5, 12 | G0 | `not-started` |
| #524 `union`/`extern`/`static`, `unsafe` | 0, 5, 10 | G0 | `not-started` |
| #525 `impl`/`dyn`/`fn` | 0, 5, 10 | G0 | `not-started` |
| #526 `continue`/`return`/`with`/`deriving` | 0, 5, 7–8, 10 | G0 | `not-started` |
| #527 close the cull | 15 | owner confirms list | `not-started` |
| #528 `par` hint | 0, 5 | G0 | `not-started` |
| #529 interface file | 1, 11 | G0 | `not-started` |
| #530 cross-file features | 12 | survey approved | `not-started` |
| #531 semver | 1, 12 | G0 | `not-started` |
| #532 freeze and editions | 1 (policy), 15 | G0 | `not-started` |
| #533 dependency certificates | 13 | owner after leaf 1: continue (2026-12-31) | `done` 2026-12-31 (leaves 1–3) |
| #534 `voltaic refactor` | 1, 11 | G0 | `not-started` |
| #535 core IR | 1 (survey), 11 | go/no-go at G0 | `not-started` |
| #536 census | 1 (gate), 14 | owner rules each removal | `not-started` |
| #537 several crates (research) | moved to 4.x (§5) | — | `not-started` |
| #538 rustc skip | 1, 13 | G0 | `not-started` |
| #539 proof-shaped output (research) | moved to 4.x (§5) | — | `not-started` |
| #540 self-certification | 13 (reduced) | owner approves targets | `not-started` |
| #541 terseness | 1 (3.1), 14 (4.0) | none | `not-started` |
| #542 docs | fragments throughout, 14–16 | owner reads guide | `not-started` |
| #623 imported signatures, remainder | 2 | none beyond #45's rulings | `not-started` |
| #624 effect holes, remainder | 12 (bar union of `R`, split to #756; dependency types to #757) | Q30 | `done` |

---

## 8. The release gate for 4.0.0

4.0.0 is published only after a **user-level** check, as 3.0.0 and 3.1.0 were
(`.tmp/accept/brief-common.md`: *"A green test suite is not evidence here; only running
the installed tool is"*). The check is run by agents against an install built exactly as
crates.io will serve it, and its findings are classified **blocker / major / minor** as
the 3.x brief defines them. **The gate passes with zero blockers**, and with every major
either fixed or accepted by the owner in writing.

The scripts are adapted from `.tmp/accept/` into an `accept/v4` set by batch 16 C; the
paths below name the 3.x originals.

1. **Install from packaged crates** (`install-v3.sh`, `VER=4.0.0`). A clean `git clone` at
   the release commit; `./bootstrap.sh` from `seed/voltaic-g4.wasm` **alone** (g2 is
   retired, so this proves the clean-clone path); `cargo package` every published crate in
   `validate-crate-packaging.sh --print-order` order with `--allow-dirty` after asserting
   `git status --porcelain` is empty; `cargo install` `voltaic-cli`, `voltaic-lsp` and
   `voltaic-mcp` from the extracted packages, each sibling patched to its extracted package,
   into a clean `CARGO_HOME`. `voltaic --version` prints 4.0.0.
2. **The examples, installed** (`smoke.sh <bin> v4.0.0`). Every `examples/*.vlt.md` with a
   `.stdout` builds, its `.vrs` compiles with plain `rustc`, and it prints its `.stdout`;
   `voltaic new demo && cargo run`, and `voltaic new --plain`; `check`; `fmt --check`.
3. **Programs written from the book** (`programs/`: `mk_tasks.sh`, `run1.sh`). An agent
   that has read only the 4.0 book in `www/` writes the task programs, builds and runs them;
   `mistakes.sh` checks that the common first-week mistakes, including **every retired 3.x
   spelling**, get a diagnostic that names the 4.0 replacement; `fmt_roundtrip.sh` checks
   the formatter is idempotent on what the agent wrote.
4. **Migrating the previous generation's corpus** (`migrate-v2.sh`, as `migrate-v3.sh`).
   Every `examples/*.vlt.md` of `v3.1.0` with a `.stdout`, migrated by the installed 4.0
   `voltaic migrate --original <published 3.1.0>` exactly as `docs/MIGRATION.md` says, must
   build under 4.0, compile with `rustc`, and print what it printed under 3.1.0. Counts of
   passed, refused, build, rustc and run failures are recorded; any refusal must be a
   construct the guide lists as manual. Then the same over the nixos-dotfiles Voltaic
   corpus, a real downstream program. Then the route of Q5: a 2.0 example migrated through
   3.1.0 and then 4.0.
5. **Docs exercised** (`docs/t*.sh`). Every command in `README.md`'s quick start and in
   `docs/MIGRATION.md`'s 3 → 4 section is run verbatim from the installed binary; every code
   block of the book compiles (`site.rs` green on the release commit is necessary, and the
   agent re-runs a sample from the installed binary); `docs/DECLINED.md`, `GRAMMAR.md` and
   `CONFORMANCE.md` cite no removed construct (`grammar_inventory.rs`, `status.rs`).
6. **Editor tooling exercised** (`docs/lsp.py`, `lsp2.py`, `lspws`, `mcp.py`). Over stdio
   against the installed `voltaic-lsp`: initialize, diagnostics, hover, go-to-definition
   through a dotted path (#512), rename, the inlay hints 4.0 adds (inferred borrows, `mut`,
   propagating calls), the field semantic token (#516), and the `par` code action (#528)
   producing a program that builds. Against `voltaic-mcp`: the grammar tool returns the 4.0
   grammar and its examples build. `voltaic dap` stops at a breakpoint in a `.vlt.md`. The
   tree-sitter grammar highlights a 4.0 sample with no `ERROR` node, and the VS Code
   extension packages.
7. **The 4.0 promises, checked from the install.** The keyword set equals the list the
   owner confirmed (#527); a crate builds against another's interface files with the
   other's sources absent (#529); a two-crate fixture per cross-file feature runs (#530);
   `voltaic semver` names the right bump on a fixture pair (#531); a file in the test-only
   older edition builds (#532); `voltaic refactor` refuses a change that alters the Rust
   (#534); `sig --deny panic` and `--deny diverge` over the compiler's crates match the
   exception list in `docs/STATUS.md` (#540).
8. **Reproducibility.** `fixpoint` green from two independent clean clones of the release
   commit, and the blob's hash equals `SEED.md`'s.

The report is a table of everything tried with pass/fail, then the findings ranked, each
with its command, input, output and expected result, and whether 3.1.0 behaved the same.

---

## 9. What this register does not claim

- It does not claim any design. Each wave-1 design doc decides its ticket; where a
  recommendation here and a design disagree, the design and the owner's ruling win, and
  this file is corrected in place with the date.
- The counts in §1 are raw token counts over code blocks, including string literals. They
  size the work; they are not the numbers any ticket's acceptance criteria should cite.
- The file lists in §3 are drawn from the page names in each crate's `vlt/` and the
  tickets' own leaf tables, not from reading every page. Each agent confirms its list before
  editing (§3.1); a batch whose lists turn out to overlap is re-cut by the integrator, not
  run with two agents on one file.

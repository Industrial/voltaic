# Plan 99 — The Surface Contraction

Plan ID: `contraction`
Depends on: 95, 96, 98
Milestone: 16 — *the surface*
Status: `done` 2026-12-22 for 3.0.0 — §4 is nine waves; §10 records what landed
Note (2026-12-08): `done` for 2.0.0, which ships waves 1–2, wave 3's `>>>`/`<<<`, part of wave 4 and wave 5 (41 keywords). Waves 3 (`|>`), 4's cull to 11, 6, 7, 8 and 9 moved to Voltaic 3 as #289.
Note (2026-12-09): #289 is finished. Wave 3 `|>` deleted; wave 4 ends at 39 keywords, not 11; wave 6 `pub` and the import-free resolver (deleting `import` and `module` declined); wave 7 `else`/`.must`/`~` (`?` and `<-` kept); wave 8 inferred borrows (`&` kept); wave 9 `as`, raw borrows, `ref` and or-patterns.
Note (2026-12-22): Voltaic 3.0 closes plan 99. All nine waves are shipped or declined for 3.0 with the deciding ruling in `docs/DECLINED.md`. The keyword count the lexer asserts is **38** (`crates/voltaic-cli/tests/keyword_usage.rs`, read from `Keyword::from_text`), not §1.4's eleven: 39 after wave 4, and #320 deleted `self`. The eleven (ten after #320) is not reached and is recorded as declined keyword by keyword, not as met. Milestone 16 is met against its amended gate (`docs/89`).

---

## 1. What this plan is

The largest row in either register. Generation 1's surface becomes generation 2's: 74
keywords become 11, signature lines are deleted, four operators go, the application
order is fixed, fields are juxtaposed, derives are computed, imports are deleted, and
three of the eight unreachable Rust constructs become reachable.

Rows 94–98 built a solver that nothing consumes. This row is where the emitter starts
consuming it and the language the author types changes.

### 1.1 Why one row and not nine

A surface is not a feature. Splitting this into nine rows means shipping, nine times,
a language that is part of each generation — and `docs/04 - Voltaic Plan of Plans.md`
records what that costs: plan 13 was one plan that crossed nineteen register rows,
moving eight to `done`, three to `superseded` and eight to `partial`, and the
`partial` status exists in the legend *because of it*.

So it is one row, decomposed into nine **waves** in §4. A wave is a working tree that
builds and whose gate is green; the register row stays `in-progress` across all nine.

### 1.2 The measured target

The five-program port set, hand-ported and measured 2026-11-13, comments stripped:

| | Rust | Voltaic 1 | Voltaic 2 | V2 vs V1 |
|---|---:|---:|---:|---:|
| guards | 231 t | 195 t | 99 t | 1.97× |
| class | 295 t | 247 t | 137 t | 1.80× |
| fallible | 764 t | 670 t | 235 t | 2.85× |
| errors | 416 t | 217 t | 109 t | 1.99× |
| comprehension | 324 t | 219 t | 110 t | 1.99× |
| **total** | **2,030 t** | **1,548 t** | **690 t** | **2.24×** |

Against Rust: generation 1 is **1.31×**, generation 2 is **2.94×**.

One caveat, measured rather than assumed: generation 2 writes `say x` where generation
1 writes `println! \-> "#{x}"`, and that is a *library* difference. Crediting
generation 1 with `say` and recounting gives **1.76× in tokens and 1.75× in
characters** — the grammar-and-solver figure. The character column is the one that
matters, because doc 86 §1.1's finding is that generation 1's character ratio against
its own output is 1.002×.

**Acceptance is measured against the 1.75× figure, not the 2.24× one** (§5.2). A row
that claimed the library's share of the win would be rounding up, which doc `STATUS.md`
forbids in exactly those words: *none of this is rounded up*.

### 1.3 The nine deletions

| | Deleted | Replaced by | Owner wave |
|---|---|---|---|
| 1 | standalone signature lines | inference (row 94) | 1 |
| 2 | 63 keywords | the guard ladder, comprehensions, the row, the manifest | 2, 4, 6 |
| 3 | `\|>`, `>>>`, `<<<`, `$` | `.` chains — one line, see below | 3 |
| 4 | receiver-last `.f x` | receiver-first `x.f` (UFCS) | 3 |
| 5 | `name : Type` in declarations | `name Type` juxtaposition | 5 |
| 6 | `deriving (…)`, `newtype`, `errors` | computed derives, `data` | 5 |
| 7 | `import`, `export`, `module`, `mod`, `use`, `island` | manifest resolution and `pub` | 6 |
| 8 | `try`, `catch`, `?`, `??`, `async`, `await`, `do` | the effect row (row 95) | 7 |
| 9 | `&`, `&mut`, `'a`, `.clone()` | mode inference (row 96) | 8 |

Wave 9 is the three gaps that close.

#### Deletion 3 works, bar the words "across lines"

Row 103's migrator built the transform, gated it to byte-identical Rust across 73
of the 74 files that hold a `|>`, and applied it. **The result reads better than
what it replaced** — `self.cur |> .peek |> .expect "…"` becomes
`self.cur.peek ().expect "…"` — so the deletion is executable. One clause of its
replacement is not.

**A chain cannot break across lines.** This is `VLT0103`:

```
two h = (h.s.to_string ())
  .len ()
```

A `|>` leads its continuation line with an explicit operator, so the lexer knows
the line continues — `lex.vlt`'s `next_line_continues` holds the list, and it is
`>>>`, `<<<`, `|>`. A bare `.` has no marker, the off-side rule ends the
expression at the newline, and the continuation parses as a receiver-last
application of its own. So the phrase *"across lines"* in the table above
describes nothing the surface admits, and the table now says *"one line"*.

**Adding `.` to that list is not a one-liner**, which is why this stays wave 3's
work rather than being done here. A continuation line beginning with `.` is
ambiguous with a receiver-last statement, and `lex.vlt` itself writes those at
block level (`.push TokenKind::Dedent (start, start) false self`). Indentation
can separate them — a continuation is deeper than the statement's block — but the
rule then has to handle a `.`-leading statement that is the *first* line of a
deeper block, where the old block's indent is the one on the stack. A one-line
chain is longer, not wrong, so this is an improvement to want rather than a
blocker.

**The zero-argument parenthesis problem is fixed, in the parser.** An earlier
version of this subsection said every zero-argument link needs a parenthesis
permanently, because juxtaposition application cannot tell a zero-argument call's
`()` from a unit first argument. The diagnosis was right; *permanently* was not.
`postfix` now declines every postfix on a **unit literal** — `().name`, `()?`,
`()[i]` and `(){…}` are nonsense in every program — and `application` continues
its own postfix chain, without which the first rule breaks `x.ok ()?`. Both are
type-free facts, so neither crosses §10.36's restriction, and the change is
**byte-neutral over the whole corpus**.

What remains is one parenthesis per link that *carries* arguments:
`(xs.iter ()).map (\a -> …)` must be bracketed before `.collect`, because the
`.collect` would otherwise attach to the lambda's closing paren and `(g x).y` is
a legitimate expression. **That** is what **deletion 4's** classification would
remove — `a.f` meaning a call when `f` is a method lets a chain compose with
nothing between the links. It works today for declared methods and not for `std`
(`h.twice.to_string` emits `h.twice().to_string`), and doc 86 §4.3 clause 2 keeps
`std` outside Lattice's environment deliberately. So deletions 3 and 4 are
**related but separable**: 3 lands without 4, and 4 is what makes the last
parentheses go.

Four gates in `crates/voltaic-cli/tests/pipeline_pass.rs` hold these
measurements: `a_zero_argument_chain_composes_without_parentheses`,
`a_dot_with_arguments_still_needs_its_parenthesis`,
`a_dot_chain_cannot_break_across_lines` and
`a_declared_method_classifies_and_a_std_method_does_not`. The last two are
written so that **failing is the good outcome**. Doc 101 §10.14 is the full
account, including the two opposite misreadings it took to get here.

### 1.4 Eleven keywords, and the count is a correction

```
data  class  where  pub  mut  self  test  loop  break  rust  else
```

The design dossier that argued for this generation said **ten**, and listed ten,
omitting `break`. `break` is not optional: `loop` without it is a non-terminating
construct, and `cursor.vlt`'s `eat_while` needs both.

The count is eleven. Doc 86 §9.1 records the correction in place, per doc 04 rule 2,
and it is repeated here because a keyword count is the kind of number that gets quoted
from the wrong document.

**`instance` stays, for `* -> *` classes only** (owner decision 2026-12-07, #31 Q2).
Row 98 deletes the header for every class whose members take a receiver, but a
higher-kinded class's members take none, so no receiver pattern can attach them, and
row 105 reads `#[voltaic::lowering(..)]` from the header's trivia (doc 103 §2.5,
doc 96 §6). The list above therefore undercounts the end state by one word, and the
exception is recorded here because this is where the count is quoted from.

### 1.5 What does not change

Doc 87 §20 is the list, and it is long: the off-side rule, pattern rows, guard
ladders, `where` groups, sections, holes, pattern synonyms, optics, `:=`, operator
declaration, attributes, tests, comments-as-trivia, and the output being ordinary
reviewable Rust.

This matters for the waves: a wave that touches something on that list has gone
outside its scope.

---

## 2. Preconditions, measured

### 2.1 The corpus this row rewrites

| Corpus | Files | Rewritten by |
|---|---:|---|
| `examples/*.vlt` | 44 | this row, wave by wave |
| `tests/golden/*.vrs` | 43 | re-blessed, every wave |
| `crates/voltaic-cli/tests/ui/*.vlt` | 55 | this row; many diagnostics stop existing |
| `tests/unreachable/*.vlt` | 7 | **three are deleted** (wave 9) |
| `benchmarks/pairs/*.vlt` | 10 | this row; the zero-cost gate must stay green |
| `crates/*/vlt/**` | 122 files, 11,668 code lines | **row 103**, not this one |

The last line is the important one. **This row does not migrate the compiler's own
source.** It changes what the compiler accepts; row 103 changes what the compiler is
written in. Doing both at once would mean editing a compiler in a language that
compiler does not yet accept.

### 2.2 The bootstrap exposure

Every crate is written in Voltaic, so the moment this row changes the accepted surface
the seed can no longer compile the tree — except that the tree is still Voltaic 1, and
the seed still compiles Voltaic 1. The surface the *compiler is written in* and the
surface the *compiler accepts* diverge for the duration of this row and row 102, and
that divergence is deliberate: it is the only ordering in which the invariant holds
that at no point is the only compiler for a language written in that language.

Doc 88 §7 is the paragraph; row 102 is the plan; plan 68 is the precedent — it broke
the bootstrap within the hour by violating exactly this.

### 2.3 Which UI fixtures stop existing

55 fixtures assert the diagnostic a bad program gets. A diagnostic for a construct
this row deletes has nothing to assert. Counted by inspection before wave 1 starts,
and each one is resolved in one of three ways:

- **ported** — the construct survives with a new spelling;
- **deleted** — the construct is gone, and so is its error;
- **re-pointed** — the program is now wrong for a *different* reason, usually a row
  diagnostic (`VLT07xx`) or a mode diagnostic (`VLT06xx`).

The third class is the one to be careful with: a fixture that still fails, for a new
reason, with an unexamined `.stderr`, is a fixture that has stopped testing what it
was written to test.

---

## 3. Concrete proof this row targets

All 44 examples compiling and running with **byte-identical `.stdout`** to generation
1, plus the five-program port set hitting §1.2's measured figures within tolerance,
plus `benchmarks/pairs/` green on the zero-cost gate.

Byte-identical stdout across a total surface change is the strongest available
statement that the contraction preserved meaning, and it is available only because
generation 1 built run expectations as files beside their programs rather than as
string literals in tests.

---

## 4. Leaves — nine waves in dependency order

Each wave ends with a green gate and re-blessed goldens.

### Wave 1 — signature deletion

Signature lines become optional, then rejected. The emitter writes the inferred
signature. This wave alone should move the corpus by about 8.7% of its lines.

**Ordered first** because it is the only deletion whose correctness the tree can check
against an answer key: generation 1's hand-written signatures are still in the files,
so wave 1 can assert inferred-equals-written before deleting them. Row 94 §5.2 set
this up; this is where it is spent.

### Wave 2 — control flow

`if`/`else if`/`match`/`case`/`cond`/`switch`/`when`/`iff`/`unless`/`guard`/`then`
collapse into the guard ladder and pattern rows. `otherwise` becomes `_`.
`for`/`while`/`until` become comprehensions, iterator methods, and `loop`/`break`.

### Wave 3 — application order

Receiver-first dots; `|>`, `>>>`, `<<<`, `$` deleted; chains continue across lines on a
leading `.`. The largest reader-facing change in the generation and the one most
likely to surface parser ambiguities, which is why it is early.

### Wave 4 — the keyword cull

Everything in §1.3 row 2 not already removed by waves 2 and 3. Ends with an assertion
that `voltaic-lexer`'s keyword set has exactly eleven members.

### Wave 5 — declarations

Juxtaposed fields; `newtype` and `errors` fold into `data`; derives computed;
`data !Copy` opt-out; error display strings.

### Wave 6 — modules

`import`/`export`/`module`/`mod`/`use`/`island` deleted; manifest resolution; `pub`;
`VLT0501` on ambiguity. Expected to delete about 18% of the compiler's eventual source
— plan 91 measured 2,358 lines of `import` and `module` ceremony — though that saving
lands in row 103, not here.

### Wave 7 — effects on the surface

`try`/`catch`/`?`/`??`/`async`/`await`/`do` deleted; `else`, `.must`, `~` wired to row
95's engine. `examples/fallible.vlt.md` and `examples/bind.vlt.md` are this wave's targets,
and `bind.vlt` is the one that cannot fully port — doc 86 §5.6.

> **Wave 7 is done, 2026-12-09 (Industrial/voltaic#332).** `catch`, `??`, `.must` and `else` landed earlier; this closes it with `try` retired (VLT0118, #332 PR 3): a block in which `?` returns from the block is a function that returns the `Option` or `Result`. `voltaic migrate` drops the keyword from a function-tail `try`; a `try` bound to a name becomes a helper function. `?` stays legal: it is the spelling for a call whose fallibility the finder cannot see (foreign-type chains, `?` before `is`/`else`), and deleting it is declined for 3.0. Propagation stays opt-in per file (`#![voltaic::propagate]`), because defaulting it on would change the meaning of unmigrated files. `<-` stays as `do`'s bind. The `try_block` benchmark pair measured only the keyword's closure lowering and is dropped with it.

### Wave 8 — modes on the surface

`&`, `&mut`, lifetimes and `.clone()` deleted; `@` ascription wired to row 96.
`benchmarks/pairs/` and the zero-cost gate are this wave's gate, not just its test.

> **Wave 8 is done, 2026-12-09, with the `&` operator kept (Industrial/voltaic#289).**
> Shipped: inferred non-receiver borrows and comparison read-through (#342). Measured: no
> pair writes a mode on a parameter or receiver (all 13 are signed); no corpus call site
> carries a `&` that inference now supplies. Expression `&x` / `&mut x` is still required at
> every call to a signed function or method taking `&T`, which nothing infers, so by the
> orchestrator decision the operator stays and so do `&` in types and `cursor.vlt`'s `&self`
> (`require_signatures`, #170). Recorded in `docs/DECLINED.md` and doc 94 §10.11.

### Wave 9 — the three gaps

Or-patterns, `as` casts, and `ref`/`ref mut` patterns become reachable. Their three
fixtures leave `tests/unreachable/`, which **breaks the test that asserts they still
fail** — deliberately, and that is how a closed gap is recorded. `docs/GRAMMAR.md` is
regraded by row 104, not here.

> **Wave 9 is now blocked by row 103 having run first, and this is the ordering
> §4 meant by "nine waves in dependency order".** Recorded 2026-11-14, after
> attempting the `as` cast out of order and reverting it.
>
> Wave 9 is the only **additive** wave — three constructs *become reachable*. An
> addition the seed cannot parse triggers `AGENTS.md`'s version-skew rule, *"a
> surface row that the seed cannot parse must refresh the seed in the same
> commit"*. After row 103's migration there is no legal refresh: the tree is
> written in generation 2, so rebuilding `voltaic-g2.wasm` from it is
> `built by: g2`, which `blob.rs` refuses and doc 100 §1.2 forbids. The only
> conforming route is a **generation 3** — a `voltaic-g3.wasm` built by the
> generation-2 tree, with crates migrating again.
>
> So the two rules conflict for an addition, and the conflict is created by the
> ordering rather than by either rule. Row 103 *depends on* row 99 in the
> register, and this is what that dependency was protecting.
>
> **Waves 4, 6, 7 and 8 are unaffected**, because they are *deletions*. A frozen
> blob that accepts a superset still parses a `.vlt` using less of it, so the
> compiler's source can shed constructs without the seed knowing.
>
> Measured rather than reasoned: the `as` cast was implemented end to end — a
> contextual postfix costing no keyword, `n as u8` and `(n as u8) as u64`
> emitting correctly, `examples/cast.stdout` showing 44 against 300 — and the
> only thing that broke was `the_g2_blob_and_the_tree_agree_on_the_examples`.
> The bootstrap itself stayed sound: `every_ported_crate`, `stage1_equals_stage2`
> and `a_clone_without_the_generated_rust_bootstraps_from_the_seed` all passed,
> because the seed only has to read `crates/*/vlt/`. It was reverted anyway,
> because shipping it meant either weakening that gate or violating §1.2 — and
> the gate is right.
>
> **Corrected 2026-12-07: wave 9 is no longer blocked.** The owner answered
> Industrial/voltaic#32 Q1: refreshing `voltaic-g2.wasm` from the generation-2
> tree is **legal**, provided the previous blob builds the tree that builds the
> new blob and `fixpoint` is green on a clean clone. Main had already done this
> five times (bcd931c, 70f0764, 5626044, fbb2a50, eeebc77). An addition the seed
> cannot parse therefore takes the same route as any other surface row: change the
> tree, refresh the seed in the same commit. Wave 9 and the other additive leaves
> (multi-line `.` chains, the statement-position ladder, the folds of §10.51) are
> in Voltaic 2, not a generation 3.
>
> **Landed 2026-12-08 as a 2.x minor (#133), additive.** `as` is a contextual postfix in the expression loop, at a power between multiplication and prefix operators, with the type read as one atom; no existing program changes its generated Rust. The witness is `tests/run/cast.vlt`, not `examples/`, so no seed refresh was needed: the compiler's own `.vlt` does not use `as`, and the g2 blob is only asked to compile `examples/`.

---

## 5. Acceptance criteria

1. All 44 examples compile, run, and produce byte-identical `.stdout` to generation 1.
2. The five-program port set reaches **at least 1.70× in characters and 1.70× in
   tokens** against generation 1 with the print library equalised (§1.2). The measured
   design figure is 1.75×/1.76×; the criterion is set just below it so that a small
   loss is a pass and a large one is a failure to explain in §10.
3. `voltaic-lexer`'s keyword set has exactly **eleven** members, asserted.
4. `benchmarks/pairs/` green on the zero-cost gate, all ten.
5. Every one of the 55 UI fixtures is explicitly ported, deleted, or re-pointed, with
   the re-pointed ones' `.stderr` **read** rather than blessed (§2.3).
6. Three fixtures leave `tests/unreachable/` and the assertion that they fail is
   updated in the same wave.
7. `construct_coverage` green with an **empty** `ALLOW` list — generation 1's standing
   proof that no construct reads as one thing and emits another.
8. The compiler's own source is untouched. `crates/*/vlt/**` has no diff from this row.

---

## 6. Out of scope, and what that discloses

- **The compiler's own source.** Row 103. §2.1.
- **The seed.** Row 102.
- **`GRAMMAR.md`, `DECLINED.md`, `CONFORMANCE.md`, `STATUS.md`.** Row 104, because a
  gated reference document cannot be written ahead of the code it grades.
- **`examples/bind.vlt.md` cannot fully port.** Its `Tally` case is a user monad and doc
  86 §5.6 records the loss. The example is ported to the explicit `.and_then` chain
  and its three `do`-only functions are deleted, with a note in §10 naming them. This
  row will therefore reduce the example corpus's demonstrated expressiveness in one
  place, and that is disclosed here rather than noticed later.
- **`examples/template.vlt`** may not port at all — row 98 §6.

---

## 7. Gate

The standing gate at every wave boundary, plus: the eleven-keyword assertion, the
zero-cost gate, `construct_coverage` with an empty `ALLOW`, the terseness measurement
in §5.2, and `tests/solve/` — which by wave 8 is the corpus doing the most work,
because by then nothing in the source states a type or a borrow.

---

## 8. Emerald reuse

One lesson, already paid for and collected here: **every fixture is a file.** Emerald's
one syntax cutover missed 113 fixtures that lived as string literals inside test
modules. This row is a far larger cutover than Emerald's and it reaches every fixture,
because `no_literal_expectations.rs` has been enforcing the rule since plan 08.

---

## 9. Decision log

| Decision | Why |
|---|---|
| One row, nine waves | a surface is not a feature; plan 13 is the precedent and `partial` exists because of it |
| Wave 1 is signature deletion | the only deletion with an answer key in the tree |
| Wave 3 early | receiver-first is the change most likely to surface parser ambiguity |
| Wave 8 gated by zero-cost | the only automatic check that mode inference is *good* and not merely correct |
| Compiler source untouched | editing a compiler in a language it does not yet accept |
| Accept the 1.70× criterion, not 2.24× | the library's share of the win is not this row's to claim |
| Re-pointed UI fixtures must be read | a fixture that fails for a new reason has stopped testing what it was written for |
| Disclose the `bind.vlt` regression here | the corpus loses demonstrated expressiveness in one place and that should be in the plan, not the postmortem |

---

## 10. Result

In progress. **Wave 1 is complete**: the signature is optional, the emitter writes
the inferred one, and the answer key that licensed the deletion is gated at
1,165/1,165. Waves 2–9 are open.

### 10.1 Inferred equals written, 809 out of 809

| Corpus | Written signatures | Inferred equals written |
|---|---:|---:|
| `examples/` (44 programs) | 231 | **231** |
| `crates/*/vlt/` (123 files) | 934 | **934** |
| | **1,165** | **1,165** |

**These were 215 and 594 when this section was first written**, and the
difference is not growth — it is 330 definitions the gate had been skipping.
`signature_type` returned `None` for every method with a `self` receiver, because
it required a written type on each parameter and `self` has none. So a fully
annotated `skip_layout : &mut self -> ()` read as unannotated and was never
compared. 809/809 was a true statement about a set a third smaller than it
appeared to describe. Found by row 100 leaf 5, whose account is doc 98 §10.4.2;
`the_compared_set_has_not_shrunk` now puts a floor under both counts.

`voltaic sig --verify` is the comparison and
`crates/voltaic-cli/tests/inferred.rs` is the gate that keeps it true. The gate
matters more than the number: once wave 1 deletes the written signatures there is
nothing left to compare against, so the comparison has to be *gated* before the
deletion rather than run once beside it.

`examples/lexical.vlt` is excluded because it is a lexical catalogue rather than a
program and does not parse by design. A test asserts that it still does not parse,
so the exclusion cannot quietly widen to cover a file that stopped parsing for a
real reason.

### 10.5 Wave 1 is complete: the signature is optional and the emitter writes it

`examples/inferred.vlt.md` is the proof, and it is in the CI-checked corpus:

```
scaled : u64 -> u64
scaled n = n * 2

doubled n = scaled n

quadrupled n = doubled (doubled n)
```

emits

```rust
fn doubled(n: u64) -> u64 { scaled(n) }
fn quadrupled(n: u64) -> u64 { doubled(doubled(n)) }
```

The pipeline is now **PARSE → SOLVE → ANNOTATE → EMIT**. ANNOTATE
(`voltaic-driver/vlt/annotate.vlt`) writes the inferred judgement back into the
AST, so `voltaic-emit` stays a pure AST-to-Rust function and the source map,
the goldens and everything downstream are untouched. The alternative — teaching
the emitter to call the solver — would have made emission depend on inference
and given two crates a reason to disagree about one answer.

### 10.6 `ty = None` on a parameter already meant something, and it is a trap

`voltaic-emit` reads an untyped parameter as **the receiver**: it moves it to
position 0 and emits it without a type. That is how `self` works and it predates
this row. So an unsigned definition that reaches the emitter unannotated **does
not fail** — it silently emits `fn across(p) -> f64`, with `p` in the receiver
slot.

`ret = None` is therefore the discriminator for "unsigned", because a signed
declaration always has a return type. And the rule *"annotate before you emit"*
needed a gate rather than a convention, which the evidence settled twice over:

- `crates/voltaic-fuzz/vlt/target.vlt.md` emitted without annotating, and
  `the_generated_rust_always_parses` went red the moment `examples/inferred.vlt.md`
  entered the fuzz corpus. Four call sites, one missed.
- `crates/voltaic-cli/tests/annotate_before_emit.rs`, written in response, then
  found a **fifth** site nobody had looked at — `voltaic-mcp/vlt/tools.vlt`.

### 10.7 A call to a sibling contributed nothing, which only mattered once

`lookup` saw a clause's own parameters and handed back a fresh hole for every
other name, so `doubled n = scaled n` inferred `?3 -> ?6`. That was invisible
while every definition carried a signature — the types came from the annotations
either way — and it is the whole game once they do not.

`written_globals` seeds the environment with the types the programmer *wrote*,
and `grown_globals` then grows it to a least fixed point: each round solves, adds
back every definition whose judgement came out **hole-free**, and re-infers.
`quadrupled` needs the second round, because `doubled` is itself unsigned.

Two details are load-bearing:

- **Only hole-free types are added.** A partly resolved type in the table would
  make the next round depend on how far the previous one happened to get, which
  is how inference stops being a function of its input.
- **Methods are excluded.** `grown_globals` first added every definition,
  instance members included, and `Store::push` then shadowed every `.push` in
  the crate — including `Vec::push`, which is not a definition at all. A method
  is not in scope by its bare name. The answer key caught it as one disagreement
  out of 934.

### 10.8 What is *not* inferable, and why that is Rust's answer too

`across p = p.x` is refused. A field access on an unannotated binder does not
determine the receiver's type, and rustc cannot infer it either — the signature
there is load-bearing rather than ceremony. `VLT0128` says so and names the
command that explains the chain:

```
error[VLT0128]: cannot infer a signature for `across`
  --> signature_not_inferred.vlt:8:1
  |
8 | across p = p.x
  | ^^^^^^^^^^^^^^
  = help: Lattice reached `?0 -> ?2`, which has no Rust spelling. Write the
    signature, or annotate a parameter so inference can reach one.
    `voltaic sig --why across` shows the chain.
```

This is an **error**, not a lint, and the distinction from row 101 §10.1 is
exact: there, rustc is the authority and can overrule a judgement about a signed
program. Here there is nothing to overrule — the alternative to refusing is
emitting a parameter in the receiver slot.

`write_type` is the refusal's mechanism, and it refuses two things `Display`
happily prints: a **hole**, which has no Rust spelling, and an **arrow**, which
Rust writes three incompatible ways (`impl Fn`, `fn`, `&dyn Fn`) and Lattice does
not choose between. A refusal anywhere inside refuses the whole type, because a
partly written type would not compile.

### 10.9 Three diagnostics changed, and one was deleted

- **Deleted: "this equation defines X, but the signature above it is for Y."**
  The program it reported — `add : i32 -> i32` then `subtract a = a` — is now a
  signature for `add` and an unsigned definition of `subtract`. §2.3's *deleted*
  category, exactly as written.
- **Added: a signature with no equations.** This replaces it and catches strictly
  more: the old message fired only when a mistyped name happened to follow a
  signature; this fires on the missing body however the file continues.
- **Kept: `VLT0106`, the module-scope binding.** `main =` with an indented body
  is a nullary function; `main = 1` is a `let` at module scope, which Rust
  forbids. Making the signature optional must not make that legal, and the
  distinction is the newline.

Three tests that used "a definition with no signature" as their example of a
*malformed item* had to be repointed, which is worth noting as a pattern: a test
whose fixture is "something invalid" silently stops testing its axis when the
thing becomes valid. All three were about recovery, not about signatures.

### 10.10 The answer key after the widening

| Corpus | Written signatures | Congruent with inferred |
|---|---:|---:|
| `examples/` | 231 | **231** |
| `crates/*/vlt/` | 934 | **934** |
| | **1,165** | **1,165** |

Comparison is now **congruence** rather than equality, for one narrow reason:
Lattice has no module resolver — imports are wave 6 — so a type written
`voltaic_diag::Diagnostic` and the same type inferred from a call returning the
imported `Diagnostic` compared unequal while naming one type. A qualified name
is congruent with **its own final segment** and nothing else; `a::T` and `b::T`
stay distinct. Nothing is rewritten, so no diagnostic or sidecar line ever shows
a name the author did not write.

### 10.11 Wave 9's three gaps all depend on earlier waves, which §4 had right

Wave 9 reads as additive — three constructs *become reachable* — so it looked
like the one wave that could be taken out of order. It cannot, and each reason is
a different earlier wave:

| Gap | Blocked on | Why |
|---|---|---|
| or-pattern `\|` | **wave 2** | `1 \| 2` currently means `1` guarded by `2`, unambiguously. The guard ladder has to replace guards before `\|` is free in a pattern. |
| `as` cast | **wave 6** | `as` is reserved for `import … as`, and wave 6 deletes imports. |
| `ref` / `ref mut` | **wave 4** | `ref` is not a reserved word, and reserving it is what the keyword cull decides. The fixture argues against reserving it at all. |

§4 calls the waves "nine waves in dependency order" and this is the check that it
meant it.

### 10.12 One of the three gaps was already closed, and had been for four plans

`tests/unreachable/or_pattern.vlt` said:

> The nearest working thing is separate arms, which match the same values. What
> has no spelling is Rust's *binding* case, where one arm body serves several
> patterns.

One arm body serving several patterns **is** spelled, as `or`:

```
13 or 14 or 15 -> "young"
```

That is `examples/case.vlt.md:11`, witnessed and green, emitting
`13 | 14 | 15 => "young"`. The capability was never missing; the *punctuation*
was, and the punctuation is a strictly smaller gap.

The fixture has been rescoped to say so and to cite its witness. Nothing went red
for four plans because the fixture fails either way — `1 | 2` still parses as a
guard and still fails at rustc — so the corpus was asserting the right outcome
for the wrong reason. That is the two traps `AGENTS.md` records, together: *a doc
comment is not an oracle for its own code*, and *"I could not find it" is not "it
does not exist"*.

### 10.13 Waves 2–8 share one coordination problem, and it is sharper than §2.2 says

§2.2 says the surface the compiler is *written in* and the surface it *accepts*
diverge for this row's duration, and that the divergence is deliberate. Measured
against the tree as it now stands, the divergence has a specific consequence §2.2
does not name:

**every gate that parses the compiler's own source with the current compiler
breaks the moment the accepted surface changes.** That is not one test. It is
`inferred.rs` (which parses all 123 files), `no_comments.rs`, `port.rs`,
`directory_structure.rs`, `line_cap.rs`, `construct_coverage.rs` and
`grammar_inventory.rs` — and the count grew by one this session, because
`inferred.rs` is new.

The tree itself keeps building, because `bootstrap.sh` generates `src/` with
`seed/voltaic1.wasm`, which is generation 1 and stays generation 1. What breaks is
the *gates*, which use the freshly built compiler to read generation-1 source.

So wave 2 cannot be a parser change plus a corpus re-bless. It needs a decision
about which parser each gate uses — the seed's or the tree's — and that decision
belongs with row 102, which owns generation-tagged seeds. Recording it here
because the discovery is this row's, and because the next session should not
re-derive it.

**Resolved in §10.22**, and the decision went the third way: neither parser. The
gates **defer** for the duration, gated on one constant, because a
generation-switched parser is the dual implementation `AGENTS.md` already refused
for this class of problem.

### 10.14 Wave 2 is half the size §4 states: six of its eleven constructs were never keywords

§4's wave 2 reads:

> `if`/`else if`/`match`/`case`/`cond`/`switch`/`when`/`iff`/`unless`/`guard`/`then`
> collapse into the guard ladder and pattern rows.

Measured against `crates/voltaic-lexer/vlt/keyword.vlt.md`, **six of those eleven are
not keywords and never were**: `match`, `cond`, `switch`, `iff`, `unless`, `then`.
Five are: `if`, `else`, `case`, `when`, `guard`.

`keyword.vlt`'s own `leaves_ordinary_identifiers_alone` test already listed
`iff`, `cond`, `unless`, `switch` and `then` as free identifiers — so the
repository has asserted for some time that they are not keywords, while this
plan's wave list named them as constructs to delete. Nothing was wrong; the list
was written from the *languages being drawn from* rather than from Voltaic's
lexer, which is the right way to design a surface and the wrong way to size the
work of changing one.

So wave 2's real targets are `if`, `else`, `case`, `when`, `guard`, `otherwise`
and the loop set (`while`, `until`, `for`, `loop`, `in`). That is substantially
less than eleven-into-one.

### 10.15 `otherwise` → `_` is done, and it cost eight follow-throughs

The first of wave 2's real deletions. A guard ladder's catch-all arm is spelled
`_`, which is the wildcard it already is in a `case` arm, a parameter pattern and
a binding. One spelling for one meaning; the keyword set drops from 58 to 57.

The surface corpus was **three lines** — `examples/guards.vlt.md` twice and
`examples/testing.vlt.md` once — so this did not need wave 1's two-step
accept-then-reject. A deprecation window that exists for nobody is a second
spelling to carry.

What it did need was eight consequences, and they are the honest measure of what
deleting a keyword costs here:

| | |
|---|---|
| `voltaic-emit/tests/guards.rs` | two tests whose fixtures used it, and whose names said `otherwise` |
| `voltaic-fmt/vlt/item_text.vlt` | the formatter *printed* the keyword when a guard had no condition |
| `voltaic-lexer`'s round-trip test | the word moves from the reserved list to the free-identifier list |
| `editors/vim/syntax/vlt.vim` | coloured it |
| `editors/vscode/syntaxes/voltaic.tmLanguage.json` | the same |
| `tree-sitter-voltaic/grammar.js` | `choice("otherwise", $._expression)` |
| `construct_coverage.rs` | the *Guards* row's witness tokens |
| `editors.rs` | `otherwise` was one of six canaries proving the keyword scan still works |

The last one is the interesting one. A canary list exists to catch a scan that has
silently stopped working, and one of its six members was a construct being
deleted — so the deletion broke the test that watches the tests. `newtype`
replaced it, and **not** `guard`, for a reason worth keeping: `grammar.js` also
has `field("guard", …)`, and the extractor skips any literal that is also a field
name, so `guard` is not in the derived set at all.

### 10.16 The retired spelling gets a diagnostic, because rustc's answer was right and useless

Deleting the keyword left `otherwise` a free identifier, so `| otherwise = …`
still *parses* — as a guard whose condition is a variable of that name — and
fails at rustc:

```
E0425: cannot find value `otherwise` in this scope
```

That is rustc being the authority, which is the charter, and it is a poor
migration message: the program is not wrong about a value, it is written in the
previous spelling. `VLT0118` already exists for exactly this and already had
precedent in `item.vlt`, so:

```
error[VLT0118]: `otherwise` is no longer the catch-all arm of a guard ladder
  --> retired_otherwise.vlt:13:5
   |
13 |   | otherwise = "small"
   |     ^^^^^^^^^
  = help: write `_`, which is the same wildcard a `case` arm and a parameter
    pattern use. Row 99 wave 2 deleted the keyword: one spelling for one meaning
```

A parse error rather than a lint, because the construct is gone and the program
cannot mean anything else. `tests/ui/retired_otherwise.vlt` is the fixture.

**This is the shape every remaining wave-2 deletion should take**, and it is
cheap: the keyword's removal is three lines, and the retired-spelling diagnostic
is what turns an unrelated rustc error into an instruction.

### 10.17 `until` deleted, and the construct argued for its own removal

**58 → 55 keywords** across wave 2 so far: `otherwise`, `until`, `when`.

`until c` was `while !(c)` and nothing else — `Expr::While` carried a `negated`
flag because that is exactly how it lowered. One surface use in the whole tree,
`examples/control.vlt.md`.

What makes it a clean deletion rather than a judgement call is `VLT0107`.
`until` **declined a pattern test**, because `while !(let Some(v) = x)` is not
Rust and the nearest thing that compiles — `while !matches!(x, Some(_))` — binds
nothing. So the keyword meant as sugar for `while` could do **strictly less than
`while`**, and it needed a diagnostic to say so. A construct whose own error
message reads *"write `while` with the opposite pattern, or a `loop` with a
`break`"* is a construct arguing for its own deletion. `VLT0107` is retired with
it.

Three things went beyond the keyword, and each is part of the deletion rather
than tidying after it:

- **`Expr::While.negated` is gone.** With `until` deleted nothing constructs it
  as `true`, and a field that can only be false is a lie about the AST — the
  emitter and the formatter both still branched on it.
- **The parenthesisation tests became one refusal test.** They were plan 55's
  whole point: `until a && b` is `while !(a && b)`, not `while !a && b`, and
  nothing but the parentheses distinguished a correct lowering from a silently
  wrong one. The trap is now the author's to see — `examples/control.vlt.md` carries
  it as a comment beside the `while !(…)` it spells out — which is strictly more
  visible than a lowering that hid it.
- **`tests/ui/pattern_until.vlt` was re-pointed, not re-blessed.** §2.3 warns
  that a fixture which still fails for a *new* reason with an unexamined
  `.stderr` has stopped testing what it was written to test. It is
  `retired_until.vlt` now and its comment records both the old decline and why
  the asymmetry retired the keyword.

### 10.18 `when` was a reserved word with no construct

`Keyword::When` appeared in the lexer and in **no parser arm at all**. It had
taken an identifier from every program since generation 1 and reached nothing.

Deleting it cost no migration, because nothing was written in it — and it is the
only deletion in this wave with no corpus at all. Worth noticing how it survived:
`grammar.js` listed it, all three highlighters coloured it, and the lexer's
round-trip test asserted it round-trips. Four things agreed it was a keyword and
none of them asks what it *parses*.

`construct_coverage.rs` is the gate that would catch this class — a construct
graded reachable and witnessed by nothing — and `when` was never graded in
`docs/GRAMMAR.md`, so it was invisible to the one check designed to find it. An
*ungraded* keyword is outside every gate at once.

### 10.19 Pattern rows: wave 2's additive half, and two thirds already existed

§4 says `case` collapses into "the guard ladder and pattern rows". Measured
before writing anything, **two thirds of that was already the language**:

```
describe (Some n) = "some"
describe None     = "none"
```

lowers to a `match` and has since generation 1. `examples/case.vlt.md` witnesses the
`case` form. What had **no** replacement was `case` used as an *expression* in
the middle of a body, because multi-clause dispatch only dispatches on
parameters.

A guard ladder is the right home for it, and the only thing in the way was the
arm's type. `Guard.condition` was `Option<Expr>`; `if` already took a
`Condition`, which models `x is Some y` and carries `has_pattern`. Widening the
arm to `Condition` is the whole feature:

```
describe held
  | held is Some n = "some"
  | _ = "none"
```

→ `if let Some(n) = held { "some" } else { "none" }`

`emit_condition` already lowered a pattern test to `let Some(n) = x`, which is
exactly what `if` / `else if` wants, so a pattern row chains as `else if let`
with no new machinery. `examples/rows.vlt.md` witnesses three shapes: a row with a
catch-all, rows chained with an ordinary condition *between* them, and a binding
reaching the body. **Additive**, so nothing is deleted and no gate that parses
the compiler's own source is disturbed.

### 10.20 A pattern row's scrutinee is not a `bool`, and one obligation would have said it was

The arm used to carry one `expr_type … = bool` obligation over its whole
condition. A `Condition` is a list of operands, and a *pattern* operand's source
is **matched rather than tested** — `held is Some n` says nothing about `held`
being a boolean. Keeping the single obligation would have unified every
scrutinee with `bool`.

`Condition::sources` is the accessor the three `voltaic-lattice` consumers want,
and it is on `Condition` rather than open-coded three times for a specific
reason: each copy would have to decide independently what a pattern operand
contributes, and they would not have agreed. Two tests pin both directions — a
pattern row's scrutinee is unconstrained, and an ordinary arm still contradicts
when handed a `u64`.

### 10.21 Two things the gates caught that review would not have

**`condition`'s legacy check false-positived on the ladder's own separator.**
Plan 60 moved a pattern test off `=` onto `is`, and `condition` still reports the
old spelling helpfully — so `| spend > 10_000 = "gold"` was told *"a pattern test
is written `scrutinee is pattern`"*. `ladder_condition` is the same parse without
that check, and `condition` is now the check plus a delegation: factored rather
than copied, because the operand loop and the `||` refusal are the parts that
must not drift.

**I encoded my own taste and `generated_rust_is_rustfmt_clean` refused it.** The
single-line `if … { … } else { … }` form declined a pattern row on the grounds
that a binding is harder to read on one line. rustfmt collapses a short
`if let … else` itself, so the emitter was simply wrong and the gate said so on
the first run. The taste being encoded was mine; rustfmt's is the one that
counts, which is the whole reason that gate exists.

A third, smaller: `highlights.scm` in **two** places — `tree-sitter-voltaic` and
`editors/zed` — named `otherwise` and `until` as *node types*, so the queries
failed to load rather than merely mis-colouring. `grammar.js` itself also needed
the widened `condition`, and per `AGENTS.md`'s precedence trap it was **run** on
a pattern row rather than reasoned about: zero `ERROR` nodes.

### 10.22 §10.13's blocker is resolved: one switch, and the gates defer

§10.13 recorded the problem and left it open: the moment the accepted surface
changes, every gate that parses the compiler's own source with the freshly built
compiler breaks. That is `inferred.rs`, `no_comments.rs`, `port.rs`,
`directory_structure.rs`, `line_cap.rs`, `construct_coverage.rs`,
`grammar_inventory.rs` and `classify_corpus.rs` — the count grew by two over this
row's own work.

**`crates/voltaic-lexer/vlt/generation.vlt.md` holds `ACCEPTS`**, the generation the
compiler accepts, and `support::mid_turn()` is

> `ACCEPTS != "g1"` **and** some crate in `seed/GENERATION` is still marked `g1`

so the condition is *the surface is ahead of the tree*, computed from two facts
the repository already records rather than from a flag somebody remembers to set.

#### Why deferring, and not a second parser

A generation-switched parser is the obvious alternative and it is the one
`AGENTS.md` already refused for this class of problem: rustc pays for it with
`cfg(bootstrap)` double implementations and Go with a version chain, and *"both
are expensive because their seeds are releases"*. This seed is a build artifact,
so the recorded choice is two commands rather than a dual implementation.
Building the dual implementation here would be reversing that decision quietly,
in a test helper.

So the gates defer, and row 103 re-arms them as each crate crosses. That is a
real loss of coverage for the duration, and it is the loss §2.2 already accepted
when it called the divergence deliberate.

#### Why this is safe to have built before it is needed

`mid_turn()` is **`false` today and provably so**:
`the_surface_has_not_moved_yet` asserts `ACCEPTS == "g1"` *and* that `mid_turn()`
is false. Flipping the constant turns that red and says in its message what the
flip costs — so eight gates cannot begin deferring without somebody reading the
sentence that explains it.

Verified by doing it rather than by reasoning: with `ACCEPTS` set to `g2`, the
review gate failed, the four compiler-parsing tests in `inferred.rs` and
`classify_corpus.rs` deferred, and the deferral printed

```
deferred: the accepted surface is ahead of the tree's source, so this gate
cannot parse the compiler's own generation-1 files. Doc 97 §2.2 and
`support::mid_turn`; row 103 re-arms it crate by crate.
```

Then the constant was restored. **The skip is scoped, too**: within
`inferred.rs`, `the_excluded_example_is_the_lexer_catalogue` and
`both_corpora_are_the_size_the_tree_says_they_are` do not parse the compiler and
stay armed. A file-level skip would have switched off more than the turn
requires, which is how a deferral becomes a hole.

This is what waves 2–9 were waiting on. `if`, `else` and `case` can now be
deleted — 85 of the compiler's 105 files use one of them — because the gates that
would have broken have a defined behaviour for the window in which they must.

### 10.23 Wave 2's deletion list contradicts doc 87, and doc 87 is the surface

> **Withdrawn by §10.27.** This section's conclusion — that doc 87 does not
> delete `if`, `else` or `case`, and that wave 2 is therefore complete — is
> wrong. §1.4's eleven surviving keywords exclude `if` and `case`, which settles
> it the other way. The section is kept rather than deleted, per doc 04 rule 3,
> because §10.29 is about how it went wrong.

§4's wave 2 reads:

> `if`/`else if`/`match`/`case`/`cond`/`switch`/`when`/`iff`/`unless`/`guard`/`then`
> collapse into the guard ladder and pattern rows.

Doc 87 is the **normative surface** for generation 2 — this document is a plan for
reaching it — and doc 87 says the opposite twice.

**§2.2, "Pattern rows and guards, unchanged":**

> Several equations become a `match`; a `|` ladder becomes an `if`/`else if`
> chain; a ladder inside an equation lands inside that clause's arm. All exactly
> as generation 1 lowered them — **this part was already right and is carried
> over without change.** […] `otherwise` is deleted. The catch-all is `_`.

**§20, "What this surface does not change":**

> - pattern rows, guard ladders, `where` groups

So the only control-flow deletion doc 87 specifies is **`otherwise`**, and that is
done. It never deletes `if`, `else` or `case`, and it never shows an `if` in a
Voltaic code block at all — zero in the whole document.

### 10.24 The deletion `if` would need has no specified replacement

This was found by starting to build it rather than by reading, which is the part
worth recording.

A guard ladder is a **clause** form: it can be a whole function body and nothing
smaller. An `if` nested inside a loop has no ladder equivalent, so deleting `if`
requires the ladder to reach **expression** position — a construct that does not
exist. An `Expr::Ladder` variant was started here and then reverted, because
adding it would have been a surface-design decision taken in a parser, which is
the thing doc 87 exists to prevent.

Doc 87 §5 has no subsection on conditionals. §21 says:

> **Open items.** None.

That is not true while `if`'s fate is undecided. Either:

- **`if` stays**, and §4's wave 2 line is simply wrong — the reading §20 supports,
  and the one under which **wave 2 is complete**; or
- **`if` goes**, and doc 87 is missing the expression-position conditional that
  replaces it, which is a §21 open item and a surface decision for doc 87 to make
  rather than for this row to invent.

Taking the first reading until doc 87 says otherwise, because §20 is explicit and
a plan does not overrule a specification.

**Superseded by §10.30.** The first reading is the one §10.27 withdrew, and the
second is what happened: doc 87 gained §5.7 and the `Expr::Ladder` reverted here
was built against it. What stands from this subsection is the *reason* for the
revert — a surface decision does not get taken in a parser — and that reason is
why §5.7 was written before the variant was re-added rather than after.

### 10.25 What that makes wave 2

> **Superseded by §10.28.** The table below is right about the six constructs
> that were never keywords and about the three that are done; it is wrong that
> `if`, `else` and `case` are *"not doc 87's to delete"*.

| Item | Status |
|---|---|
| `otherwise` → `_` | **done** — doc 87 §2.2's one named deletion |
| `when` | **done** — a reserved word with no construct (§10.18) |
| `until` | **done** — argued for its own removal (§10.17) |
| pattern rows | **done** additively, and §20 says the ladder was already right |
| `match`, `cond`, `switch`, `iff`, `unless`, `then` | **never keywords** (§10.14) |
| `if`, `else`, `case` | **not deleted by doc 87** (§10.23) |
| `for`/`while` → comprehensions and iterator methods | doc 87 §5.4 and §5.6 **add** those; neither section deletes `for` or `while` |

Eleven named constructs: six were never keywords, three are done, and two are not
doc 87's to delete. **Wave 2 is complete on doc 87's terms.**

The general lesson is worth more than the wave. §4's nine wave descriptions were
written from the *languages being drawn from* and from an earlier reading of the
surface; doc 87 was written later and more carefully. **Every remaining wave
should be measured against doc 87 §20 and §5 before it is sized**, because two of
the three things wave 2 looked like turned out not to be there: six constructs did
not exist, and two were never scheduled for deletion.

### 10.26 Wave 3 measured against doc 87: it is specified, and it inverts `.`

Unlike wave 2, wave 3 **is** doc 87's. §5.3 deletes four operators with named
replacements, and §1 specifies the application form that replaces them:

| Spelling | Means |
|---|---|
| `f x` | `f(x)` — a free function |
| `x.f y` | `f(x, y)` — the same function, **receiver first** |

What §4's phrase "receiver-first dots" does not say is that this **inverts the
meaning of `.`**. Generation 1's own diagnostic says so in as many words —
`VLT0115`, raised on `xs.iter.map(f)`:

> method-call syntax is retired […] a method is a function whose last argument is
> its receiver, so write `.f args recv` or `recv |> .f args`. **`.` is field
> access and nothing else** (plan 57 §1.1)

So `x.f y` today is a *field access* `x.f` applied to `y`, and under doc 87 §1 it
is a *method call* `f(x, y)`. The token is not being extended; its meaning is
being replaced. `AGENTS.md` already records the near-miss version of this —
*"`(.f)` is a field section, not a method reference"* — which is the same
distinction seen from generation 1's side.

Two consequences this row should not discover at wave 3 leaf 4:

- **Doc 87 §5.1's chain example is not generation 1 syntax.** It reads
  `self.src.get(self.pos .. self.src.len).unwrap_or("")`, which is exactly the
  parenthesised method call `VLT0115` refuses. The chain form is new syntax to be
  *built*, not an existing form to be preferred.
- **Doc 87 §5.3's `>>>` replacement does not reach the position that matters
  yet.** `shout = (.trim.to_uppercase)` against `shout : &str -> String` is
  `VLT0103`, an arity disagreement, because the signature's spine takes one
  parameter and the equation binds none. A point-free *definition* needs either
  wave 1's optional signature or a rule that a chain section saturates the spine;
  neither is written down.

#### The size, measured

| Corpus | `.`-calls | Operator uses |
|---|---:|---:|
| `examples/` | 357 | 43 — `\|>` 32, `>>>` 9, `<<<` 2, `$` 0 |
| `crates/*/vlt/` | **8,479** | `\|>` in 79 of 105 files |

The second row is row 103's to migrate, not this one's — but it is the number
that makes the ordering matter. §10.22's deferral mechanism is what makes wave 3
*possible*: with `ACCEPTS = g2` the eight gates that read the compiler's own
generation-1 source stand down, and the tree keeps building because `bootstrap.sh`
runs the generation-1 seed. Without that, inverting `.` would break the build and
every gate at once.

`$` appears **zero** times in `examples/`, which is worth noting against §5.3's
paragraph justifying it at length: the operator it takes most care to explain is
the one the corpus does not use.

#### Why this row stops here

Wave 3 is one coherent change — the application rule — and §4 already calls it
*"the largest reader-facing change in the generation and the one most likely to
surface parser ambiguities"*. Landing half of it would leave the parser accepting
two incompatible readings of `.`, which is strictly worse than either. The two
gaps above are doc 87's to close first: the chain form has to be built before the
operators it replaces can go, and the point-free definition needs a stated rule.

### 10.27 §10.23 was wrong, and §1.4 is the evidence that settles it

§10.23 concluded that doc 87 does not delete `if`, `else` or `case`, and that
wave 2 was therefore complete. **That conclusion is withdrawn.** The reasoning
rested on doc 87 §20 listing *"pattern rows, guard ladders"* under what the
surface does not change, and §20 does not mean what §10.23 took it to mean.

§1.4 of this document lists the eleven keywords that survive:

```
data  class  where  pub  mut  self  test  loop  break  rust  else
```

`if` is not there. Neither is `case`, `while`, `for`, `in` or `guard`. `else`
**is** — it survives for the `… else` tail. So the eleven-keyword target does
delete `if` and `case`, and §1.3 row 2's *"63 keywords"* is the same statement
counted the other way.

The two readings reconcile, and the reconciliation is the useful part:

> §20's *"guard ladders unchanged"* is about the **clause** ladder, which is not
> changed by **adding** an expression form beside it.

An addition leaves the existing construct exactly as it was, so a ladder
expression is inside §20 rather than outside it. §10.24's revert of
`Expr::Ladder` was therefore over-cautious on that specific point.

### 10.28 What survives §10.23, and it is the thing that actually blocks wave 2

One half of §10.24 stands, and it is the half that matters:

> Doc 87 §5 has no subsection on conditionals.

That is still true, and §1.4's keyword list does not fix it. A list of surviving
keywords says `if` goes; it does not say what replaces it in expression position.
The ladder expression's **syntax** is undetermined — where it may appear, how it
interacts with a `case` arm's body, whether it needs a delimiter when nested —
and doc 87 §21 still says *"Open items. None."*

So wave 2 is **not** complete, and the blocker is narrower than §10.23 claimed:
it is one unwritten subsection of doc 87, not a contradiction between documents.
`Expr::Ladder` is the right construct and inventing its surface in a parser is
still the wrong way to get it.

What is genuinely settled by this pass, and stands:

- six of wave 2's eleven named constructs were never keywords (§10.14);
- `otherwise`, `when` and `until` are deleted (§10.15, §10.17, §10.18);
- pattern rows are added and the clause ladder is untouched (§10.19);
- `if`, `case`, `while`, `for`, `in` and `guard` are scheduled to go, and the
  first two need doc 87 to specify the expression form first.

### 10.29 The correction's own lesson

§10.23 read one list in doc 87 and did not read §1.4 of the document it was being
written into. The list it did read is normative about *change*; the list it
missed is normative about *the end state*, and they answer different questions.

`AGENTS.md` records this shape twice already — *"a doc comment is not an oracle
for its own code"* and *"a declaration read correctly still does not tell you the
behaviour, because another rule can intercept the same input"*. This is the
document-level version: **a section read correctly does not settle the question
when a second section answers it more directly.** §20 says what is carried over;
§1.4 says what is left. For *"is `if` deleted"*, §1.4 is the one being asked.

### 10.30 §5.7 is written, and the ladder reaches expression position

The blocker §10.28 named is closed. Doc 87 gained **§5.7 Conditionals**, and
`Expr::Ladder` is implemented against it: `voltaic-ast`, `value_or_ladder` in the
parser, `emit_ladder` in the emitter, the formatter's printer and precedence arm,
`ladder_expression` in `grammar.js` with three corpus cases, and
`examples/ladder.vlt.md` with its golden and `.stdout`.

**The premise that had this deferred was wrong, and that is the finding.** §10.24
declined to invent the construct, correctly. §10.28 then treated the specification
as someone else's to write — but doc 87 is one of the eighteen documents written in
*this* project, not part of the 01–85 record that is off-limits. A document being
a specification makes it authoritative over the parser; it does not make it
unwritable by the row that found the hole in it. The rule that applies is the one
§10.24 already stated: the surface decision goes in doc 87 first, then the parser
follows. Both halves of that were available the whole time.

**§5.7's hardest rule took three drafts, and the first two were wrong the same
way.** The construct's own shape is `_indent`, the arms, `_dedent` — specified
once and right once. Nesting is where it went wrong:

1. *A ladder nested inside an arm, indented past it.* Written from the shape of
   the construct. An arm's body is `inline_body` — one expression on one line —
   so this does not parse, and `examples/ladder.vlt.md` said so on the first run.
2. *A ladder in a `where` group attached to the guarded clause.* Written from
   §2.2's shape, which does have a `where`. It does not parse either, and the
   reason is worth keeping: **a `where` group cannot follow a guard list at any
   indentation.** `clause` consumes a `Dedent` to close the guard list where
   `where_locals` needs an `Indent` to open, so the guarded equation is the one
   equation shape with no `where` available to it. Both the inline-body and
   indented-block forms call `where_locals` in a position where it can fire; the
   guarded form calls it in a position where it structurally cannot.
3. *A ladder bound to a name in the enclosing block.* Parses, compiles, and runs.

The third draft is also the better rule, which is the part that makes this more
than a correction. §2.2's clause ladder **could never nest** — an arm takes one
expression and has no `where` to escape to. So admitting the ladder as a *value*
is not merely one more position for an existing construct: it is what makes
ladders nest at all, and it does so through the ordinary binding every other value
nests through. The subsection earns its place rather than tidying up after a
deletion.

What the two wrong drafts have in common is that each described a nesting read off
the shape of the construct instead of tried. `AGENTS.md` already carries the rule
for this — *"for anything involving precedence, conflicts, or a flat `repeat1` …
run the input"* — and the general form is wider than grammars: **a specification
can be wrong about the language it specifies, and the cheapest check is to write
the program.** A doc 87 subsection costs nothing to write and nothing to be wrong
in; `examples/ladder.vlt.md` is what made it answerable.

The asymmetry found in draft 2 is real and is **not** fixed here. A guarded
equation having no `where` is a gap in §2.2, not in §5.7 — closing it means
reworking `clause`'s indent bookkeeping and giving the emitter a place to put
`wheres` on a `Guarded` body, with its own gate surface, and §5.7's nesting needs
none of it. It is recorded for whoever wants it rather than folded into this row.

### 10.31 §5.6's `else` tail, and the second specification defect found the same way

§5.7 names the replacement for `guard … else` as *"a binding with an `else`
tail"*, pointing at §5.6. That construct did not exist either, so the deletion
§5.7 unblocked was still blocked one keyword further on. It exists now:
`Binding` carries `r#otherwise : Option<Block>`, `else_tail` parses it,
`control.vlt` lowers it to Rust's `let … else`, `else_tail` is in `grammar.js`
with two corpus cases, and `examples/else_tail.vlt.md` witnesses four shapes.

Three things it needed beyond the obvious, each found by running a program:

- **The inline tail cannot go through `parse_expr`.** §5.6 says *"`break` is an
  expression of type `!` … so it is a legal `else` arm and the two constructs
  compose without a rule saying they may"* — true of the language, and silent
  about this parser, where `break` and `continue` come from `control_flow` and
  `return` from `stmt`'s own branch. `else break` — §5.6's own example — does not
  parse until the tail asks all three. That is the subsection being right about
  the language and incomplete about the implementation, which is the ordinary
  case and a defect in neither.
- **A binding's pattern had to become refutable.** It never was, because
  `guard … is p else …` was the refutable form; with the keyword gone the tail has
  to carry refutability or the replacement cannot express what it replaces.
  Admitted exactly where an `else` tail follows — `reaches_an_else_tail` — so
  `Some v` with no tail is still not a binding and nothing that parsed before
  parses differently.
- **A multi-statement tail cannot be inlined.** `inline_body` joins with `\n`
  after stripping the pad, so inlining two statements puts the second at the wrong
  indentation. The formatter inlines a one-statement tail (§5.6's spelling, and
  the call `two_armed` already makes for a two-armed ladder) and keeps the block
  otherwise.

**§5.6's example was wrong, and in the same way §5.7's nesting rule was.** It read
`ch = self.peek else break`, with a plain name — which parses, emits
`let ch = self.peek() else { break; };`, and draws rustc's *"unreachable `else`
clause"*, because a name matches everything and the tail can never run. The
pattern has to be a constructor for the construct to do anything, so the example
is now `Some ch = self.peek else break`.

That is **two specification defects in two subsections, both found by writing the
program and neither findable by reading**. §5.7's was a nesting the parser rejects;
§5.6's parses and compiles and is merely pointless. The second is the worse kind: a
gate that only checks programs compile would have passed it, and `voltaic check`
reported it as a *warning*, which is exactly what §19's charter promises and
exactly what a green build swallows.

The general rule, which §10.30 stated for grammars and which is wider than that:
**a specification is a claim about a language, and the cheapest way to check a
claim is to run it.** Both subsections were written in the same sitting, by the
same reading, and both were wrong about the construct they introduced. What
separated them was not care — it was `examples/ladder.vlt.md` and
`examples/else_tail.vlt.md`.

### 10.32 Doc 87 cited a section of itself that does not exist, twice

§5.6's and §5.7's text attributed the eleven surviving keywords to *"§1.4"* of doc
87. **Doc 87 has no §1.4** — §1 runs §1.1, §1.2, then §2. The eleven are **doc 86
§9.1**, which is normative, and §1.4 of *this* document repeats them with the count
correction. Both citations are repointed.

Three things make this worth a subsection rather than a quiet fix.

**It is the same error as §5.6's and §5.7's examples, in a third form.** Those two
described constructs the parser rejects; this cites a section that is not there.
All three were written in one sitting, all three were written from recollection of
where a thing lives rather than from looking, and all three read as authoritative.
A citation is the cheapest claim in a document to make and the most expensive to
check, which is exactly the combination that produces this.

**The conclusion it was used to support is still right.** §10.27 withdrew §10.23
on the strength of *"§1.4's eleven surviving keywords exclude `if` and `case`"*,
and that is true — of doc 86 §9.1 and of §1.4 of this document, both of which list
the same eleven. So the repointing changes no conclusion, which is the trap: a
wrong citation supporting a right conclusion has nothing downstream to fail, and
survives indefinitely.

**A gate for this was measured and declined.** The obvious response is a test that
resolves every `§N.M` in docs 86+ against a heading. Three rounds of probe said
not to build it:

| | Dangling reported |
|---|---:|
| first probe | 92 distinct / 150 occurrences |
| case-insensitive, `plan`/`row` attribution added | 61 / 104 |
| inspected by hand | **1 real** (this one, ×2) |

The residue is not tunable away, because the false positives are *contextual*
references that are correct English and unresolvable text: `doc 87 §22.4 lists in
the §22 table` — the second `§22` is bare and means doc 87's; `Doc 86 §4.2–§4.4` —
the far end of a range inherits the attribution; `97 §10.13 records` — a document
named by bare number. And doc 89's headings are `## Milestone 13 —`, unnumbered, so
the probe reported every reference in it as dangling, which is the probe being
wrong about a document rather than the document being wrong.

A gate at that precision is worse than none: 60 false positives is a gate nobody
reads, and a gate nobody reads is how `:check-docs` ended up in the push gate with
514 errors in it (`AGENTS.md`). **Declined, with the numbers, so the next reading
of this does not re-derive them.** What does hold is the habit: a `§` is a claim,
so check it the way §10.30 and §10.31 say to check the others — by looking.

### 10.33 Wave 3's argument half: `x.f y` is `f(x, y)`

Doc 87 §1.2's inversion, in the half that needs no solver. `Expr::Dot
{ recv, name, args }`; `application` builds it where it used to return
`VLT0115`; the emitter writes `recv.name(args)`; the formatter prints
`recv.name args`. `examples/receiver_first.vlt.md` witnesses one argument, two
arguments, a parenthesised argument, a chain and a hole.

**Arguments settle field-versus-method without types, which is why this half
could land first.** A field access takes no arguments, so `n.max 3` can only be
a call — the solver is needed only for the *no-argument* case, where `"ab".len`
could be either. That half is still open; doc 101 §10.8 has what it needs, and
`MemberKind` is the query it will ask.

**`VLT0115` shrank from four spellings to one, and its help text was a lie.**
`s.len (1)`, `s.len ()` and `s.find "h"` are now the surface; only `s.len(1)` —
Rust's own, no space before the `(` — stays refused, because application here is
juxtaposition and a parenthesised argument list would make `.` mean two things
depending on whitespace. The help still said *"write `.len args recv` or
`recv |> .len args`"*, which is generation 1's receiver-last form that this wave
deletes: a diagnostic telling the author to write the retired spelling.

**Three defects, each caught by a different gate, and none by the one before it.**

- **rustc caught two missing match arms.** Adding an AST variant is exhaustively
  checked, so `voltaic-emit` and `voltaic-fmt` both failed to compile until they
  handled `Dot`. That is the charter paying for itself: the compiler's own source
  is Rust, so rustc audits a surface change to the compiler.
- **`formatting_preserves_meaning` caught a printer that produced plausible
  text.** `(n.max 3).min 8` printed as `n.max 3.min 8`, which reparses as
  `n.max (3.min) 8` — a different program. The cause was passing `u8::MAX` as the
  argument context instead of using `argument`, the helper `Call` uses. **Nothing
  but a round-trip could have caught it**: the text is well-formed, it compiles,
  and it is wrong.
- **`takes_a_postfix` and `stands_alone` needed the shape split, not widened.** A
  `Dot` with arguments is an application and needs its parentheses as a receiver
  or an argument; a `Dot` with none is a postfix access like `Field`. One arm for
  both is what dropped them. Two arms, with the args case first.

**The seed had to be refreshed in the same commit, and the gate that said so was
this session's own.** `across_the_turn.rs`'s
`the_g2_blob_and_the_tree_agree_on_the_examples` went red the moment
`receiver_first.vlt` existed, because the blob predated the inversion.
`AGENTS.md`'s rule — *a surface row the seed cannot parse must refresh the seed
in the same commit* — was enforced rather than remembered.

### 10.34 Adding an AST variant makes the workspace unbuildable, and the port cannot fix it

Worth its own subsection because the recovery is not the obvious one.

`Expr::Dot` lands in `voltaic-ast`, and every crate matching exhaustively on
`Expr` stops compiling until it is regenerated too. The port regenerates in
dependency order and stages each crate, compiling before it writes — so it is
built for exactly this. But `cargo test -p voltaic-cli --test port` has to **build
`voltaic-cli` first**, and `voltaic-cli` depends on the half-regenerated tree. So
the port cannot run, and the tool that exists to move the tree forward is locked
out by the state it exists to resolve.

**`./bootstrap.sh` is the way through**, because it needs no working workspace:
`seed/voltaic-g1.wasm` under `wasmtime` regenerates all fourteen crates in one
pass from the `.vlt`, and the seed parses generation-1 source regardless of what
the tree's Rust currently looks like. That is the seed earning its keep for a
reason plan 72 did not list — not a clean clone, but a mid-change tree.

So the loop for an AST change is **edit `.vlt` → `./bootstrap.sh` → `cargo build`**,
and `VOLTAIC_UPDATE=1 cargo test --test port` only once the workspace compiles
again.

**And the silence that hid it was a filtered grep.** `cargo build 2>&1 | grep -E
"^error"` reported nothing while the build was failing, because cargo colourises
`error` and the line starts with an ANSI escape. `AGENTS.md` records that trap
verbatim — *"do not grep compiler output for `^error` — it reads as green when it
is not"* — and it was walked into anyway, twice in one session, because a filter
written to keep output short is invisible once it is written. **Check exit codes.**

### 10.35 The no-argument half's missing primitive, and the two routes left

`voltaic_lattice::receiver_owner (&store) (&outcome) span` answers the one
question wave 3's remaining half needs: *at this span, what type is the
receiver?* With `MemberKind` from doc 101 §10.8 beside it, the pair is
`is_field (receiver_owner …) name` — which is doc 87 §2.2's *"resolved by the
solver, which knows whether `name` is a field or a method"*, now actually
answerable.

**Keyed by span**, because that is the only thing an `Expr::Field` node and a
`Member` obligation have in common: the obligation carries the provenance of the
access it came from, so the AST and the constraint store meet there and nowhere
else.

**Three ignorances collapse into one `None`, and that is the design.** No
obligation at the span; a receiver that never resolved past a hole; a resolved
type with no owner. All three mean *do not claim it is a field* — an authority
that guesses where it does not know is worse than one that declines, and the
caller's correct response to all three is to leave the node as it was. Two of
the four tests exist only to pin that: a span with no obligation, and a receiver
that is still a hole.

`owner_of` was exported rather than copied, because seeing through `&` and
`&mut` to the owning type is the kind of two-line rule that drifts the moment it
exists twice.

**What remains, and the two routes are not equal.** The rewrite needs to reach
every `Expr::Field` with no arguments and turn it into a `Dot`. Either:

- **a `&mut Expr` walker in the driver**, run after `annotate`'s solve — which
  means a match over all ~50 `Expr` variants, none of which exists today
  (`annotate` walks items and methods, never into expressions); or
- **thread the resolution into the emitter**, which already walks every
  expression — `emit_expr`'s `Field` arm is where the decision belongs, and
  `indent` is already threaded through that whole call graph, so one more
  parameter follows the same path.

The second is smaller and the first is more honest: an AST that still says
`Field` where the program means a method call is an AST that lies to every other
consumer — the formatter, the LSP, `voltaic sig`. §10.33's own lesson argues for
the walker, since the formatter is what caught the last defect and it reads the
AST rather than the emitter.

Not decided here, because it is a structural choice and this subsection exists to
record that the primitive is in place and the choice is the next thing, not to
make it in passing.

### 10.36 Wave 3's no-argument half: the solver decides, and the emitter asks

`c.pos` emits `c.pos`; `c.depth` emits `c.depth()`. Doc 87 §2.2's *"resolved by
the solver, which knows whether `name` is a field or a method"*, working.
`examples/dot_resolution.vlt.md` witnesses a field, a method, both in one
expression, and the two boundaries below.

**The emitter asks an ambient scope, and the default is `field`.**
`MethodScope`/`MethodTable` hold the spans the solver resolved to method calls;
`emit_expr`'s `Field` arm consults them. Outside a scope the answer is always
*field*, so a caller that never solved emits exactly what generation 1 emitted.
That is the same restriction the SOLVE-stage judge follows — speak only where
sure — and it is what makes a missing scope safe.

An ambient scope rather than a threaded parameter because the emitter already
receives two answers that way: `BindingScope` and `ArityScope`. §10.35 argued for
a `&mut Expr` walker instead, on the grounds that an AST saying `Field` where the
program means a call lies to the formatter and the LSP. **That argument was
wrong, and the correction is the useful part**: the formatter prints `x.f` either
way, because `x.f` *is* what the author wrote. `Expr::Field` names the syntax, and
the interpretation is the solver's — so there is nothing to rewrite and no lie to
tell. The only consumer that needs the answer is the one that emits Rust.

**The safe default is also what made the bug invisible, and that cost a gate.**
The no-argument half was wired into `compile_dir.vlt`, verified end to end by
`voltaic-driver`'s own tests, and did nothing at all through `voltaic build` —
because `build_command.vlt` has its own emit path, as do `check.vlt`,
`migrate.vlt`, `voltaic-fuzz/vlt/target.vlt` and `voltaic-mcp/vlt/tools.vlt`. Six
emit sites, one wired, nothing failing, because an absent scope is
indistinguishable from a scope that found no methods.

`annotate_before_emit.rs` already existed for exactly that shape — its header
records finding a *fifth* site nobody had looked at — so it gained
`every_emit_site_also_installs_the_method_scope`, and that gate **found two more
on its first run**: the fuzz target and the MCP tool. The same two. A gate written
once for a class of defect earns its keep the second time the class recurs.

**Two boundaries, both measured rather than assumed.**

- **`std` is outside the declaration environment.** It knows the fields and
  methods of types declared in the program and nothing of `Vec` or `str`, so a
  receiver-first `v.len` is not resolved and emits `v.len` — `E0615`.
  Receiver-last `.len v` is unaffected, because it was never an `Expr::Field`.
- **A `self` receiver is not resolved either, and that is the sharper limit.**
  `self.depth` inside an `instance Cursor` method emits `self.depth`, because the
  solver does not bind `self` to the enclosing instance's target and
  `receiver_owner` has nothing to answer with. A method calling a sibling method
  still needs `.depth self`.

Both are pinned by tests that assert the *absence* —
`a_self_receiver_is_not_resolved_so_a_method_call_on_self_stays_a_field_read`
asserts `analysis.methods` is **empty** for a program whose only method call is on
`self`. A test that asserts a limitation is how the limitation stops being a
surprise, and it is the test that will fail when the limitation is lifted, which
is the point.

**Six `needless_borrow` and three `collapsible_if` errors, all in new test
bodies.** A method call's receiver auto-borrows, so `.is_empty (&table)` emits
`(&table).is_empty()` where clippy wants `table.is_empty()`. Worth one line
because it is a *Voltaic* surface fact with a *Rust* lint attached: the
receiver-last spelling makes the `&` look necessary, and it is not.

### 10.37 Wave 5's juxtaposition, and the formatter is what migrated the examples

Doc 87 §4.1: `name Type` rather than `name : Type`, the headless record
`data Point { x f64, y f64 }`, and the newtype shape `data Tag String`. The `:`
form still parses, because the compiler's own 105 `.vlt` files are written in it
and row 103 is what migrates them.

**The canonical form is generation 2's, so `voltaic fmt` is the migrator.** That
is the finding worth the subsection. Doc 101 §2.1 says *"the examples and
fixtures were migrated by row 99 **by hand**, wave by wave"* — and for this wave
no hand was needed: making the printer emit §4.1's form and running `voltaic fmt`
over `examples/` migrated **fourteen files** in one pass, and
`tests/golden/` did not change by a byte.

That last clause is the whole proof. A spelling change that leaves every
generated `.vrs` identical is exactly doc 101 §1.1's identity gate, satisfied
over the examples corpus without the migrator existing yet. Wave 5 is the wave
where the formatter *is* leaf 2, for the one construct whose two spellings parse
to the same AST.

It does not generalise. The formatter can migrate a construct whose spelling the
AST does not record — a field's `:` is punctuation, so printing it or not is the
printer's choice. It cannot migrate `if` into a ladder, because those are
different nodes.

**Two restrictions found by the round-trip.**

`newtype` keeps its `=`. The headless form is `data`'s only: §4.1 *deletes* the
`newtype` keyword, so `newtype Meters f64` is not a generation-2 spelling of
anything and printing it produced a file that did not round-trip.

A constructor named something other than its type keeps its `=` too.
`data Shape = Circle f64` is one constructor whose name is load-bearing, so the
condition is on the *name* rather than on the count — and `data Point = Point {…}`
drops the head because `Point` there carries no information.

### 10.38 `formatting_preserves_meaning` was wrong about its own normaliser, again

The round-trip reported that formatting **changed the program** in
`examples/data.vlt.md`, naming a `CaseArm` sixty lines from anything this wave
touched. It had not changed. `Pattern::Wildcard(Span)` carries its span
*positionally*, so it prints as `Wildcard((2132, 2133))` and the normaliser's scan
for `span: (` walks straight past it — and shortening
`data Celsius = Celsius f64` to `data Celsius f64` shifted every later byte offset
by ten.

The test's own doc comment already records this, for the *first* version:

> The first version of this test failed for that reason and not because any
> program had changed, which is worth recording: a property test whose
> normaliser is wrong reports a defect in the subject.

Same test, same class, second occurrence. The normaliser now blanks a labelled
span **and** any bare `(integer, integer)` — safe because a span is the only
two-integer tuple this AST prints; every other tuple holds nodes, which print as
`Name {` or `Name(`.

### 10.39 A formatting change is a fresh draw for a byte-indexed fuzzer

`voltaic-fuzz`'s sweep mutates a byte and requires that the parser's acceptance
imply the emitter's output parses. Reformatting fourteen examples moved every
later byte, so the sweep explored a different set — and immediately found a hole
that had been there all along.

**`import std::iter8:once` was accepted and emitted `use std::iter8:once;`**,
which is not Rust. `import_path` concatenates every token until a newline, so
anything on the line reached the generated `use` verbatim. A lone `:` is
unambiguously wrong there — `::` lexes as `ColonColon` — so it is now a
diagnostic. One deleted character in `std::iter::once` is what found it.

The sweep's own `assert_eq!(fenced, 15)` then failed at **14**, and that one was
not a defect either: the mutation positions are byte indices, so a mutation that
used to land beside a fence introducer now lands on it. The assertion is a range,
`12..=18`, and both ends are structural — below 12 the corpus has lost its inline
Rust or the sweep stopped reaching it, and above 18 the skip is excusing something
with no fence, because 2 files × 9 mutations is every input there is.

An exact count there turned every reformatting into a false failure. Its comment
argued for exactness because catching 18 was the case for having it; catching 14
is the case against, and the range keeps both signals the count had.

### 10.40 Wave 5's computed derives, and the two things that had to opt out

Doc 86 §4.3: `Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash` derived
for every `data` whose fields all support them, `deriving (…)` never written,
`data !Copy` to opt out. Generation 1 wrote `deriving` on **109 of its 128**
declarations, every one restating what the fields already imply.

Six cases, all in `examples/derives.vlt.md`: all eight for `u64` fields, seven for a
`String` (no `Copy`), five for an `f64` (no `Eq`, `Ord` or `Hash` — the
intersection doing the work rather than a float special case), seven for
`!Copy`, and **nothing** twice.

**The nothings are the design.** The emitter sees a field's type as *text*, so it
cannot reason about a type it has no table for. Returning the empty set there is
the only sound answer: deriving `Eq` for a field with no `Eq` is a compile error,
and the conservative direction costs a `deriving` line where the aggressive one
costs a build. Clause 2, as §4.3 states it — Lattice derives only what `core` can
derive.

**An explicit `#[derive(…)]` attribute suppresses computation, and the example
written to document that hatch is what proved it.** §4.3 says a trait no table
could know is "written where it always was, as an attribute". The first attempt
computed on top of one, and `examples/attributes.vlt.md` — which exists to witness
exactly that escape — failed with `E0119`, *conflicting implementations of trait
`Debug` for type `Point`*. A declaration carrying `#[derive(…)]` has said what it
derives.

**And the formatter dropped the `!Copy`**, because `no_copy` is a field on
`DataDecl` and the printer did not know it. Caught by formatting the new example
and reading the result, which is the same check §10.38's round-trip makes and the
reason to run `fmt` on an example before blessing it.

### 10.41 A frozen seed cannot survive an emitter change, and that is structural

`a_clone_without_the_generated_rust_bootstraps_from_the_seed` went red on
`voltaic-driver/cache.rs`: the in-tree compiler now emits a `#[derive(…)]` line
that `seed/voltaic-g1.wasm` does not, so a clean clone would have built
**compiling but different** code. The test's own message says why that matters —
on a clean clone the seed's output *is* the crate.

`AGENTS.md`'s rule covers the parser case: *a surface row the seed cannot parse
must refresh the seed in the same commit.* This is not that. g1 parses the source
fine; it emits differently. And **g1 cannot be refreshed, ever**: rebuilding it
from the tree would make its `built by` and `compiles` both `g1`, which
`blob.rs` refuses by doc 100 §1.2's invariant. So the divergence is permanent from
the first emitter change after plan 72 froze the blob, and no refresh closes it.

Three ways out, and only one is honest. Refreshing g1 is forbidden. Flipping
`seed/GENERATION`'s column to `g2` would make `bootstrap.sh` use the current blob
but would also claim row 103's migration had happened, and the column is
documented — `bootstrap.sh` line 33 and doc 100 §1.4 — as *the generation the
`.vlt` is written in*.

**So the column keeps its meaning and the dispatch gains one: the newest blob that
reads that generation.** g2 reads generation 1 as well as generation 2 — mid-turn
the compiler accepts both and g2 was built from that compiler, which
`across_the_turn.rs` proves byte-for-byte over all fourteen crates — so a `g1`
crate is regenerated by g2 once g2 exists. Verified by deleting every `src/` and
bootstrapping: the clean clone now builds the derives.

g1 stays, unused, for doc 100 §3.1's reason read exactly: *retired last, and not
when it stops being needed.* It stops being needed here; it is kept anyway, so
that a defect found in g2 still leaves something able to rebuild the repository.

### 10.42 Wave 5 is complete: `errors` is deleted as a construct and kept as a shape

Doc 86 §4.4. A `data` whose variants carry a trailing string literal **is** an
error type, and the emitter it reaches is the one `errors` already had — enum,
`#[derive(Debug)]`, `Display`, `Error`. `examples/error_data.vlt.md` is the
generation-2 spelling of `examples/errors.vlt.md`'s type, and both are kept until
wave 4 deletes the keyword.

**Delegation, not reimplementation.** `is_error_type` asks whether any
constructor carries a message and `as_errors` builds an `ErrorsDecl` from the
`DataDecl`; `emit_errors` does the rest. That matters because `errors` is the one
Voltaic construct emitting more than one Rust item, and a second copy of it would
be a second place for the `Display` arms to drift from the variants they
describe.

**The parity claim is exact, and the gap is §4.4's own decision.** Generation 1's
`from std::num::ParseIntError as Parse` variant has no `data` form, because §4.4
says `From` conversions "are derived from the effect row rather than declared" —
row 95's work, not a hole here. A `data` error type reaches `errors`' parity minus
the `from` variants, and `examples/error_data.vlt.md` says so in a comment rather
than leaving a reader to notice.

### 10.43 The formatter dropped a new AST field three times in one wave

`!Copy`, then the trailing message, and before them the `Ladder`'s arms. Each
time the parser read a field, the AST carried it, the emitter used it, and **the
printer silently did not print it** — so `voltaic fmt` deleted the construct from
the source file.

Three for three is a pattern worth naming: **adding a field to an AST node is
four edits, not three.** Parser, AST, emitter, *printer* — and the printer is the
one with no compile error to force it, because a struct field nobody reads is not
an error in Rust.

`formatting_preserves_meaning` catches it: parse, print, reparse, compare. It
would have caught all three. What caught them *faster* was running `voltaic fmt`
on the new example and reading the result before blessing anything — one command,
and the construct is either still there or it is not.

So: after adding an AST field, `fmt` a file that uses it. §10.37's
formatter-as-migrator is what makes that unavoidable rather than tidy — a printer
that drops a field does not merely format badly, it **migrates the field away**.

### 10.2 Both corpora were necessary, and that was not the expectation

The plan treats the compiler's own source as the demanding corpus — 11,668 lines
nobody wrote to be easy to infer, against 43 small examples. The measurement says
the opposite: **the compiler's source found neither defect, and the examples found
both.** 594/594 was already true at the first run.

The reason is that the compiler's source happens never to return an interpolated
string from an annotated function, and happens never to write the same type alias
twice in one signature. A gate on the large corpus alone would have been green
while inference was wrong in two ways — which is the same shape as plan 66's
grammar gates passing before `grammar.js` knew `>>>`.

So the gate runs both, and `both_corpora_are_the_size_the_tree_says_they_are`
asserts neither has quietly shrunk.

### 10.3 The two defects

**An interpolated string is `String`, not `&str`** — 15 of the 16 disagreements.
`"#{tier n}"` lowers to `format!`, which returns `String`; a plain `"abc"` is
`&str`. `expr_type` typed both as `&str`, so every function written
`f : i32 -> String` whose body ends in an interpolation read as inferring
`i32 -> &str`. `Expr::StrInterp` was already a distinct variant, so the fix is one
arm.

**The alias cycle guard was per-type instead of per-path** — the 16th, and a defect
in the alias support this row's SOLVE-stage commit had just added.
`double : Depth -> Depth` expanded the parameter, pushed `Depth` onto the shared
`seen` list, and then declined to expand the return as a cycle, yielding
`f64 -> Depth`. Each branch now carries its own path. The cyclic-alias test was
green throughout, because one `Depth` is all it ever had.

That is the general shape and it is worth stating on its own: **an occurs-style
guard that is shared across sibling branches under-expands rather than looping, so
it fails quietly.** The looping it prevents is loud; the over-reach it causes is
not.

### 10.4 What wave 1 still owes

The agreement is a statement about *inference*, not about *emission*. Wave 1 also
has the emitter write the inferred signature, and deleting the signature lines
changes the parser's accepted surface — neither has happened. The number above is
the licence to do that work, not the work.

### 10.44 An inherent `instance` needs no signature, and the refusal was about the wrong component

Doc 63 §6 held that an inherent `instance` member **cannot** elide its
signature, and `tests/ui/elided_without_a_class.vlt` pinned the refusal with its
reasoning written out: *"an inherent `instance` has no class, so there is
nothing for an elided signature to be taken from. That is a property of the
construct and not a limit of the lookup — widening the resolver would not
help, because no class is named."*

Every clause of that is true, and the conclusion does not follow. It is a fact
about the **resolver**, which *looks a signature up*; it says nothing about the
**solver**, which *computes one*. Nothing was being taken from anywhere:

- the receiver's type is already pinned from the instance header — `generate.vlt`
  emits `Unify { hole, Ty::named target }` for the `self` binder;
- each parameter's type follows from the body, the same way it does for a
  top-level unsigned definition;
- the mode on `self` is what `infer_mode` already computes for every other
  parameter.

The parser was simply never wired to the path that existed: `unsigned_equations`
in `parser.vlt` had been handling top-level unsigned definitions since wave 1,
and the inherent-instance branch raised `VLT0101` instead of falling through to
it. The fix is that fallthrough plus two small things the unsigned path had no
reason to do before — `receiver` now recognises an **untyped** parameter named
`self` (so it is moved to Rust's first position), and `annotate.vlt`'s `fill`
decorates that parameter with the inferred mode rather than giving it a type.

Measured on `tests/run/inherent_inference.vlt`, with no signature written
anywhere: `fn current(&self) -> u32`, `fn bump(&mut self)`, and
`fn plus(&self, extra: u32) -> u32` — both receiver modes, the parameter type,
all three return types, and the reorder.

**Three things this did not do, each worth more than the capability.**

**It did not make the signatures deletable.** Re-measuring `signature_pass`
across the compiler's 1,001 signature lines moved **31** of them out of *"needs
it to compile at all"* (974 → 943) and into *"compiles without it, but the Rust
changes"* (16 → 48). Removable went 4 → 3. So the relaxation is real and it is
not the binding constraint: inference now *reaches* those 31, and the identity
gate still rejects them because the inferred mode or type spelling is not the
written one. **The remaining work is fidelity, not reach** — which is wave 8's,
and is a different claim from the one row 99 wave 1 licensed.

**It cannot be used in `crates/*/vlt/**` at all.** Not by policy — measured.
Running `seed/voltaic-g2.wasm` under `wasmtime` over an unsigned inherent member
still prints `VLT0101 ... has no class to take one from`, and the blob is what
builds `src/` on a clean clone. Deleting one of these signatures from the
compiler's own source would therefore break the bootstrap, and the refresh that
would fix it is illegal: `SEED.md` records g2 as `built by: g1`, g1 is retired,
and `blob.rs` refuses a blob whose `built by` names the generation in its
`compiles`. The capability is available to user code today and to the compiler's
own source at g3.

**The same seed wall moved the witness out of `examples/`.**
`the_g2_blob_and_the_tree_agree_on_the_examples` stages every example that has a
golden and requires the blob to emit what the tree emits, so an `examples/`
witness fails for exactly the reason above. It lives in
`crates/voltaic-cli/tests/run/` instead, and the file says so in its own header
rather than leaving the placement to look like a judgement about how narrow the
case is.

**One case is still inferred wrong, and it is a Lattice bug.** A member that
moves a non-`Copy` field out of `self` — `tag_of self = self.tag` — is emitted
with `&self` and rejected by rustc as `E0507`. Per `AGENTS.md`, a program
Lattice accepts and rustc rejects is filed as a Lattice bug, and this one is
filed here: `infer_mode` has no notion of a field *move* demanding an owned
receiver, because deciding that needs the field's type and `mode_of` is
syntactic. It is **ungated** — there is no corpus for "Voltaic emits it, rustc
rejects it", `tests/unreachable/` is read against `GRAMMAR.md`'s rows and this
is not a grammar gap, and inventing a corpus for one bug was declined. So it is
recorded and not pinned, which is the weaker outcome and is stated as such.

### 10.45 The third lever is declined on arithmetic, and the second was disproved

§10.44 is one of three levers proposed for *"almost no signatures"*. All three
were measured, and only one survived, which is worth recording because the two
that failed did so for unrelated reasons.

**Lever: teach `expr_type` the `Expr::Dot` form.** `generate.vlt`'s `expr_type`
covers 15 expression shapes and falls through to `.fresh_hole store`, so a
method call contributes nothing to inference — which looked like the obvious
reason signatures cannot be dropped. Adding the arm made it **strictly worse**:
removable fell 4 → 0, and the sidecars changed only by hole renumbering
(`?42` → `?50`), meaning the new constraints carried no information and merely
perturbed the numbering the gate compares. Reverted. A hole that resolves to
nothing is not better than no hole.

**Lever: move the method-shaped free functions into instances.** 159 of the
compiler's free functions take a receiver-shaped first or last parameter and
could be `instance` members, which §10.44 would then let go unsigned. Declined,
on two independent grounds:

- it **cannot** be identity-preserving. `fn f(x: T, …)` becoming
  `impl T { fn f(&self, …) }` changes the generated Rust by construction, and
  changes every call site with it. So it is a refactor needing its own review,
  not a respelling a gate can bless — the identity gate that carried row 103's
  migration does not apply;
- its entire payoff is unavailable. The signature can only be *dropped* once
  the seed accepts an unsigned inherent member, and §10.44 measured that it does
  not. An instance member with a written signature costs exactly what a free
  function with a written signature costs: one line.

So at generation 2 the lever is 159 mechanical refactors, a large diff, zero
signatures removed, and a second review at g3 when the deletions become
possible. It is deferred to g3, where it is done **with** the deletion in one
reviewable step instead of twice.

The honest summary of the three: one shipped a capability and no deletions, one
was disproved by measurement, one is arithmetic. What binds *"almost no
signatures"* is not the parser's willingness to accept them missing — that is
now settled for inherent instances — but mode and type-spelling fidelity, and
the seed. Neither is a surface question.

### 10.46 Wave 4's first cull: 55 keywords to 52, and a keyword has two jobs

Commit 2dbd1af, 2026-11-14. Wave 4's first question is which keywords are still
load-bearing, and it has to be answered by the **lexer**, not by a substring
scan: `struct`, `enum` and `impl` all appear in `crates/voltaic-emit`'s source as
the Rust it *writes*, so a grep reports every keyword as used. An earlier attempt
did exactly that and got 54 of 54.

Lexed properly, over 234 `.vlt` files (the examples, every fixture set and the
compiler's own source), **seven keywords were never used as keywords**, and the
parser consumes none of them. Three were culled: `not`, `implements` and `pure`.
55 → **52**. The other four are `struct`, `enum`, `trait` and `await`, and they
are the finding.

A reserved word does one of two jobs. It **spells a construct**, which the parser
reads, or it **shields the generated Rust**, by stopping a user from naming a
binding after one of Rust's own keywords. §1.4's eleven counts the first job only.
Those four spell nothing and still shield: culling `struct` while the emitter
writes identifiers verbatim would let a binding named `struct` emit invalid Rust.
So the cull to eleven needs `r#` escaping in the emitter first, which §4's wave
list did not schedule. §10.47 is that prerequisite, in part.

The gate is `crates/voltaic-cli/tests/keyword_usage.rs`.
`every_keyword_spells_a_construct_or_shields_the_output` asserts that every
keyword is parser-consumed **or** a Rust keyword; it fails on adding a keyword
that does neither and on culling one that still shields, and it was falsified by
restoring `pure`. `the_corpus_says_which_keywords_are_live` prints the counts
wave 4 works from (52 declared, 48 used in the corpus, least-used first) and
asserts every corpus-unused keyword is one Rust needs shielded.

Wave 4's closing assertion, that the set has exactly eleven members, does not
exist yet. `crate`, `self`, `Self` and `super` cannot take `r#` at all, so they
stay reserved whatever the count becomes; how they are counted against §1.4's
eleven is an open question on Industrial/voltaic#32, not settled here.

### 10.47 `r#` escaping, at the binder and the read

Commit 5ebe420, 2026-11-14. A live defect found while measuring §10.46:

```
shadowed =
  ref = 7
  ref
```

emitted `let ref = 7;`. `ref` is a Rust keyword Voltaic does not reserve, so
nothing stopped it, and rustc rejected the output with Voltaic's own help text,
*"this is on a line Voltaic generated, so it has no place in your source"*. A
program Voltaic accepts and rustc rejects is what the charter forbids.

`voltaic_ast::rust_word` (`crates/voltaic-ast/vlt/rust_word.vlt.md`) is the fix: a
Rust keyword becomes `r#name`, anything else is untouched, and the match is on
the whole word (`reference` stays `reference`). `crate`, `self`, `Self` and
`super` are listed apart as `UNESCAPABLE` and returned unchanged, because `r#`
is not permitted on them. It was applied at **both** places a local name reached
the output: `Pattern::rust_text` for a binder and `binding_text` for a read.
Escaping only one gives `let r#ref = 7; ref`, which does not compile either.
`crates/voltaic-cli/tests/rust_words.rs` pins both halves and the whole-word
rule.

Later, 11a8832 (2026-11-21) extended the escaping to member names after `.` and
path segments after `::`, through `member_word` and `path_word` in
`crates/voltaic-emit/vlt/binding.vlt.md` (`union` stays bare there, because Rust
reserves it only contextually).

**What it does not cover.** Definition sites still write the name verbatim: a
function's name in `item.vlt`, a method's in `datatype.vlt`, a field's. So a
definition named `struct` would still emit invalid Rust once `struct` stopped
being reserved, and the cull of `struct`, `enum`, `trait` and `await` (52 → 48)
waits on `rust_word` reaching every emitted identifier. That is the next slice of
wave 4, not part of this record.

### 10.48 `r#` at every definition site, and the cull to 48

Industrial/voltaic#183. §10.47's gap is closed: `rust_word` now reaches every
name the emitter writes, not only binders, reads, members and paths. The sites
are a function's name and its parameters (and the `match` scrutinee a
multi-clause function builds from them), a `const` or `static`, an `extern`
function, an `import … as` alias, a `module`, a type alias, a `data` type's name,
its constructors and record fields, an `errors` type and its variants (in the
enum, its `Display` arms and its `From` impls), a `class` and its associated
types, constants and methods, an instance's methods, a record literal's and a
record update's field names, `@field` and `Self::name`, a lambda's parameters,
a `for` binder, a `catch` handler's binder, a draw's closure parameter, a
comprehension's generator, a field section's path, and an `as`/named-rest
pattern's name. Fields, methods and member paths go through `member_word`, so
`union` stays bare there as it does after `.`; everything else is `rust_word`.

`crates/voltaic-cli/tests/run/keyword_definitions.vlt.md` is the proof, compiled by
rustc and run: a record with fields `ref`, `box` and `enum`, a class method
`yield`, an inherent method `trait`, a function `match` whose parameters are
`struct` and `await`, a lambda over `gen` and a loop over `let`. Each reaches
rustc as `r#name` at the definition and at every use.

With nothing left that a reserved word shields, `struct`, `enum`, `trait` and
`await` were culled from `keyword.vlt`: **52 → 48**. All four were §10.46's
shield-only set: the lexer finds none of them used as a keyword anywhere in the
corpus and the parser consumed none of them. `token.vlt`'s `member_name` had
excluded `await` after `.`; with `await` an identifier, `x.await` is a field
named `await` and emits `x.r#await`, and the exclusion was deleted. Voltaic's
await is `<-` (doc 30), so nothing is lost. The tree-sitter grammar and the
three editor keyword lists never listed the four, because they colour only what
the grammar spells, so none of them changed.

**The seed was not refreshed**, since #32's Q1 is open. It did not need to be:
no compiler `.vlt` and no example names anything after a Rust keyword at a site
this escapes (such a program would have emitted invalid Rust until now), and
none uses the four culled words at all, so `seed/voltaic-g2.wasm` and the tree
still agree byte for byte on every ported crate and every example
(`across_the_turn`). The fixture is under `crates/voltaic-cli/tests/run/` and
not `examples/` for exactly that reason: the blob, which predates the escaping,
would emit it unescaped.

What remains of wave 4 is the cull from 48 to the eleven of §1.4, which deletes
construct-spelling keywords and so is a surface change, and the counting
question for `crate`, `self`, `Self` and `super` (#32 Q4).

### 10.49 `guard` deleted: the migration was checked before the keyword went

Industrial/voltaic#189, 2026-12-06. Wave 2's fourth deletion, and the first that
needed a migration of the compiler's own source: **130 statements**, 128 of them
in `crates/*/vlt`, one in `examples/draw_condition.vlt.md` and one in
`benchmarks/pairs/guard.vlt.md`. `guard e is p else …` and the binding's `else` tail
`p = e else …` (doc 87 §5.6, e4ed1cc, §10.31) lower to the same Rust let-else and
differ only in word order, so the keyword was a second spelling to carry. **48 → 47.**

**The order was the argument.** The rewrite is mechanical — every use had exactly
one ` is ` and ended in `else` — and it was done and measured *before* the keyword
was touched: `seed/voltaic-g2.wasm` regenerated every crate from the migrated
source **byte-identically** to its output from the original. Then the keyword
went, and then `voltaic fmt` inlined every one-statement tail, which is the
canonical form (§10.31); the blob regenerated every crate byte-identically again,
with only the `.rs.map` line tables moving. So the deletion is legal at g2 without
a seed refresh, which #32's Q1 left open: the blob still accepts `guard`, but
nothing it is asked to build spells it.

**`Expr::Guard` went with the keyword**, as `Expr::While.negated` went with
`until` (§10.17): nothing constructs it, and an arm for an unconstructible node is
a claim no gate checks. Removing it found two places that had handled a guard's
else block and **not** a binding's, and that would have silently stopped looking
at code the migration moved into a tail:

| | before | after |
|---|---|---|
| `Expr::statement_blocks` | a guard's else block, so the lint walk and the callback-tail `return` check (`VLT0044`) looked inside it | a binding's tail, when it has one |
| `voltaic-lattice`'s `infer_mode` | a guard's source and else block | a binding's value and tail, **when it has a tail** — exactly the old coverage |

The first was caught by `callback_tails.rs`, whose `return` inside a guard's else
block stopped being reported the moment the fixture was migrated. The second has
no test of its own; the restriction to bindings *with* a tail is deliberate,
because `infer_mode` has never walked an ordinary binding, and widening it would
change inferred modes for programs this deletion has nothing to do with. That gap
is recorded here rather than fixed in passing.

**Closed by Industrial/voltaic#198.** Measured on `origin/main` after this
deletion, the gap was a real miscompile and not only a sidecar under-report: an
unsigned member whose only `&mut self` use was `first = self.bump ()` inferred
`@ self shared`, was emitted with `&self`, and rustc rejected it as `E0596`. The
same was true of a use in an `if` condition, which neither walk had ever visited
either. Both walks now visit a binding's value with or without a tail, `if` and
`while` conditions, and `break` values. Eight compiler sidecars moved, every one
to a stricter mode, and the generated Rust of every crate is byte-identical.

**The retired spelling is `VLT0118`**, the shape `otherwise` and `until` set
(§10.16): `guard … is … else` at the start of a statement, scanned at depth zero,
names `Some v = e else …`. Requiring both `is` and `else` keeps the check from
catching a binding or call that is now free to be named `guard`;
`tests/ui/retired_guard.vlt` pins both halves.

Follow-throughs, for the cost table §10.15 started: the tree-sitter grammar's
`guard_statement` and its regenerated parser, three highlighters, the lexer's
round-trip lists, `editors.rs`'s canary of live keywords, two emit test files, the
formatter's statements fixture, `keyword_usage.rs`'s count and `GRAMMAR.md`'s
example of a refused bare keyword. One gate was wrong rather than stale:
`pipeline_pass.rs` decided whether a surviving `|>` was quoted by reading its
90-character excerpt, and an inlined tail in `item.vlt` put a help string quoting
`|>` past the cut, so it read as a pipeline the pass had declined. It reads the
whole line now. `classify.vlt` still recognises `guard`,
because it classifies **generation-1** sources, which spell it.

Wave 2 still owes `if`, `case`, `while`, `for` and `in` (#32's triage); each
replacement already parses in the g2 blob, so each can follow this shape.

### 10.50 `>>>` and `<<<` deleted, and `$` kept

Industrial/voltaic#32, 2026-12-07. This is wave 3's operator half, scoped by the
owner's answer to #32 Q3: **`$` stays**, because owner decision F5 (#21/#122,
618f295) had made it the formatter's canonical spelling of a final argument.
Deleting it would have meant deleting the formatter's own output. So doc 87 §5.3
loses two of its four operators, not four, and carries a dated correction saying so.

**Nothing in the compiler had to migrate.** A lexed count over `crates/*/vlt`
finds no use of either operator. The only appearances are the implementation:
the AST variant, the parser's precedence arm, the emitter's lowering and the
formatter's printer. So the generated Rust of every crate is unchanged by
construction, and `across_the_turn` holds without a seed refresh (the blob still
accepts both operators, but nothing it is asked to build spells them). The
corpus that did use them was `examples/compose.vlt.md`, rewritten with lambdas
(`tidy = \s -> wrap $ trimmed s`). Its `.stdout` is byte-identical. Its golden
differs only in closure binder names (`|s|` where the operator lowering wrote
`|__vlt_1|`) and in the two composed sections, which become plain lambdas.
`crates/voltaic-fmt/tests/fmt/rewrites/method_compose` tested E4 on composition
operands. It is deleted with the construct, and `tree_rewrites.rs`'s fixture
floor drops from 17 to 16 to match.

**The token survives, and that is deliberate.** `>>>` is also a **triple type
closer**: `capture_type` decrements its angle depth by three on it, and
`Vec<Vec<Vec<i32>>>` lexes its end as one token. So the lexer keeps `Compose`
and `ComposeBack`, the parser's angle-depth arithmetic keeps reading `Compose`,
and only `BinaryOp::Compose` and `BinaryOp::ComposeBack` are gone from
`voltaic-ast`. The tree-sitter grammar's operator run is flat, so it accepts
`>>` and then `>` either way (AGENTS.md's precedence trap), and its two literals
were left alone. The vim and VS Code highlighters keep colouring the token,
which is still in the language as a closer.

**Doc 87 §5.3's replacement was wrong.** It gave `(.f.g)` for `>>>`. That
spelling is plan 88's **composed selector**, a field path, so `(.trim.len)`
selects a field named `trim`. §10.26 found the neighbouring arity problem and
did not reach this one. The replacement that works today is a lambda, and that
is what the retired spelling's diagnostic names: `VLT0118` *"`>>>` and `<<<` are
no longer operators"*, raised where the binary operator loop or a section meets
either token. `tests/ui/retired_composition.vlt` pins it, beside a
`Vec<Vec<Vec<i32>>>` signature that must still report nothing.

`|>` is the other operator in §5.3 and is **not** deleted here. 32 files outside
the compiler still pipe across lines (`examples/application.vlt.md` and others),
and a one-line `.` chain cannot carry them: a bare `.` leads no continuation
(§1.3). That needs multi-line `.` chains, an addition, which the owner's answer
to #32 Q1 has now made legal at g2 with a seed refresh.

**Landed 2026-12-09 (#289 wave 3, slice 7a), additive.** A line that begins `.name` and is indented deeper than the statement above continues that expression: `next_line_continues` in `lex.vlt` joins it when the previous token ends an expression (and the line is not a `with` head), so a `.` first in a block, or at the block's own indent, stays a receiver-last statement. The parser needed no change. `voltaic fmt` prints such a chain on one line (`tests/fmt/dot_chain_lines`); tree-sitter already parses it as a continuation. Witness: `tests/run/dot_chain_lines.vlt`. `|>` is still lexed; deleting it is slice 7b.

### 10.51 Wave 2's remaining deletions, measured against the blob

Measured 2026-12-07 by running `seed/voltaic-g2.wasm` over a probe that writes
each remaining keyword beside its replacement, as #191 did for `while`:

| Deleted | Replacement written | Rust the blob emits | Identical? |
|---|---|---|---|
| `x = if c` / `a` / `else` / `b` | `x =` / `\| c = a` / `\| _ = b` | `let x = if c { a } else { b };` both | **yes** |
| `if c` as a statement, no `else` | `_ =` / `\| c = s` / `\| _ = ()` | `if c { s }` → `let _ = if c { s } else { () };` | no |
| `case e of` / `Some n -> n` / `None -> 0` | a ladder of pattern rows | `match e { … }` → `if let Some(n) = e { n } else { 0 }` | no |
| `for c in r` / body | `r.for_each (\c -> …)` | `for c in r { … }` → `r.for_each(\|c\| …)` | no |
| `while c` / `while e is p` | `loop` + `if !(c)` + `break` / `p = e else break` | see #191 | no |

Three consequences:

- **A ladder in value position already replaces `if … else` byte for byte.** That
  part of `if`'s deletion needs no new emitter work.
- **A statement-position `if` has no replacement yet.** The ladder has to reach
  statement position (no binding, no `_` arm) and lower to a bare `if`, which is
  additive surface. With #32 Q1 answered, that is now legal at g2 with a refresh.
- **`case` → pattern rows is not a rewording but a different lowering, and a worse
  one.** An `if let` chain gives up rustc's exhaustiveness check, which `match`
  has. AGENTS.md says every check rustc can make, rustc makes, so the
  replacement needs the fold #191 chose for `while`: a ladder whose rows all test
  one scrutinee by pattern, ending in `_`, lowers to `match`. `for` is the same
  shape of problem. A closure is not a loop, because `break`, `continue` and
  `return` do not cross it, so `for`'s replacement is doc 87 §5.4's
  comprehension or a `loop` over `.next`, and either needs its own fold back to
  `for` to stay identical.

So `while` (#191) is the template for the rest of wave 2: **fold, refresh, then
migrate**, with byte identity checked across the turn.

### 10.52 `while` deleted: fold, refresh, migrate

Industrial/voltaic#191, 2026-12-07. Wave 2's fifth deletion, and the first that
could not reuse `guard`'s procedure (§10.49). `guard` and its replacement lowered
to the same let-else. `while` and its replacement, a `loop` whose first statement
leaves, did not: the g2 blob wrote `loop { if !(c) { break; } … }` and
`loop { let p = e else { break; }; … }` where the keyword had written `while c`
and `while let p = e`. The owner's answer to #191 Q1/Q2 chose the more idiomatic
output, so the order was **fold, refresh, migrate**:

1. **Fold.** `control.vlt`'s `loop_head` recognises a `loop` whose first statement
   has no trivia and is either `if !(c)` / `if !c` with a then-block holding only a
   bare `break` (no label, no value) and no `else`, or a binding with no type, not
   `mut`, whose `else` tail is a bare `break`. Such a loop is emitted through
   `emit_while`, the same code the `while` arm used, with the rest of the body.
   Anything else stays a `loop`. Accepting `!c` without parentheses mattered:
   `voltaic fmt` drops the parentheses around a negated call, so a fold that
   needed them would have missed every `while f x` the migration produced.
2. **Refresh.** A blob built from the tree with the fold, and allowed by the
   owner's answer to #32 Q1, folds too. The previous blob builds the tree that
   builds it, and rebuilding from the tree that blob bootstraps gives the same
   bytes (sha256 identical), which is the fixpoint.
3. **Migrate.** 110 statements: 103 in 38 compiler files, and the rest in
   `examples/control.vlt.md`, `examples/draw_condition.vlt.md` and the formatter and
   Lattice fixtures. A single pattern test became `p = e else break`, everything
   else became `if !(c)` + `break`, and then `voltaic fmt` ran. One condition
   spanning lines, in `operand.vlt`, was rewritten by hand. #191's triage had
   estimated 102 statements in 37 files.

**Measured, not argued.** The refreshed blob regenerates every crate from the
migrated source **byte-identically** to its output from the unmigrated source,
except for the files edited to delete the keyword. One file changed that the
migration did not touch: `voltaic-driver`'s `unchain.vlt` already had a
`loop` opening with `Some inner = method_call current else break`, and it now
emits as `while let`, which is the fold doing its job on code written that way
by hand. `examples/else_tail.vlt.md` is the same case, and its golden moved for
the same reason.

`examples/control.vlt.md`'s `settle` no longer folds. Its `while !(n > 5 && …)` is
now the plain exit `if n > 5 && n % 2 == 0` / `break`, because that is what the
example was about (§10.17's parenthesisation trap) and the `loop` states it with
nothing to negate. A new `countdown` witnesses the fold, and `construct_coverage`
witnesses both shapes.

**What a `while` analysis did that the replacement must also do.** Every
`Expr::While` arm was read before it was deleted. `infer_mode`, the driver's
visitor and the specialiser walked the condition and the body. The `if` and the
binding inside the `loop` are walked by their own arms (#198 made both mode walks
visit a binding's value and an `if`'s condition), so nothing is lost. Lattice's
`generate` typed `while` as `()` and `loop` as a hole. No compiler function's
inferred signature moved (byte identity above), and plan 55 §1.6 makes a unit
body end in `()` anyway. **One gap is real:** `hypothesis.vlt` assumed a
`while`'s condition at the top of its body (`while_loop.vlt`). The replacement
needs the statements after an early exit to hold the exit's negation, which is
exactly #232's `after_exit` (plan 97 leaf 4), so this deletion lands after it and
the fixture passes through that rule.

**A let chain loses its one-line form.** `while q is Some v && v > 0` has no
single-binding spelling. It becomes `Some v = q else break` followed by
`if !(v > 0)` + `break`, and the Rust becomes `while let Some(v) = q { if !(v > 0)
{ break; } … }`. That is the same program, but not the same text. No corpus file
used one.

The retired spelling is `VLT0118`: `while` at the start of a statement, followed
by anything but `=`, `:=`, `:` or the end of the line, so a binding named `while`
is untouched (`tests/ui/retired_while.vlt` pins both halves). `until`'s help no
longer recommends `while !(…)`. Follow-throughs: `Keyword::While` and
`Expr::While` with their arms in emit, fmt, driver, lattice and lean, the
tree-sitter grammar and its regenerated parser, the three highlighters, the
emit tests (rewritten as fold tests), the formatter fixture, `GRAMMAR.md`'s row,
`keyword_usage.rs`, and `seed/SEED.md`, whose provenance table now records the
previous blob, because `built by` names g2 (§1.2 as corrected by #32 Q1).
**47 → 46 keywords.** `classify.vlt` keeps recognising `while`, because it
classifies generation-1 sources, and `RUST_KEYWORDS` keeps it, because it is a
Rust keyword.

### 10.53 `if` deleted: the ladder reaches statement position

Industrial/voltaic#32, 2026-12-07. Wave 2's sixth deletion. §10.51 measured that a
value-position `if … else` already migrated to a ladder byte for byte, and that a
statement-position `if` had no replacement. This closes that gap and deletes the
keyword. Unlike `while` (§10.52), no emitter fold was needed, because the parser
folds the rows into the node `if` produced.

**The surface.** A ladder written where a statement is (doc 87 §5.7's rows, unchanged)
is the conditional statement:

```
| n > 3 =
  x := 1
| n > 1 = x := 2
| _ =
  x := 3
```

- A row's body is inline or an indented block, as an equation's guard row already was.
- `| _ =` is the `else`, and ends the ladder.
- **A blank line ends a ladder.** Two `if`s in a row without an `else` would otherwise
  read as one `if … else if` chain, which is a different program. Nothing else ends a
  statement ladder at the same indentation, because no other construct opens with `|`.
- A `|` right after a dedent opens a row. Before this, the expression parser read it as
  a bitwise or continuing the block-ending expression before it (a `case` or a value
  ladder), which is how 40 rows first failed to parse.
- A row whose condition holds an `=` before the row's own `=` is plan 60's
  pattern-on-equals diagnostic, so `tests/ui/pattern_test_on_equals.vlt` keeps its
  purpose with the keyword gone.

**The node.** The rows fold into the `Expr::If` chain `if … else if … else` built,
for statements and for values alike: a value ladder now produces `Expr::If` too, and
a block-bodied row is the block itself rather than a block wrapped in a statement,
which had emitted a doubled `{ { … } }`. So every analysis that read `Expr::If`
(Lattice's rows, modes and hypotheses, the driver, the Lean printer, the `while` fold)
reads the ladder unchanged. `Expr::Ladder` is no longer constructed. Removing the
variant and its arms in twelve files is mechanical, and is left for its own change.
The formatter prints `Expr::If` as rows, flattening an `else` that holds only a
ladder into further rows, and keeps a row inline only where its author wrote it so.

**The order: add, refresh through an intermediate blob, migrate.** The previous blob
cannot parse a statement ladder, so the chain gained a link (`seed/SEED.md`):

1. The parser's addition alone, with the tree still written with `if`, bootstrapped
   by the previous blob, built an intermediate blob.
2. Every `if` was migrated by a script: 2,433 rewrites in 175 files, 1 of them by hand
   (`examples/control.vlt.md`'s parenthesised argument, below), and 2 compiler conditions
   that held a multi-line `case` or `if` became `matches!`. `voltaic fmt` then ran
   over the migrated files.
3. The intermediate blob bootstrapped the migrated tree, whose blob is the one
   committed, and that blob rebuilt itself byte for byte.

**Measured, not argued.** The committed blob's output for the migrated tree equals the
intermediate blob's output for the unmigrated tree in every generated file **except
for blank lines**: 344 lines, one between each pair of `if`s that had no `else` and
stood next to each other, which the separator rule above needs and the emitter carries
into the Rust as trivia. `diff -B` over all fifteen crates is empty.

**What could not move.** An `if` in argument position (plan 65's parenthesised
conditional) has no ladder spelling: doc 87 §5.7 nests a ladder through a binding. So
`examples/control.vlt.md`'s `bracketed_block` binds it, and its golden moved. The
tree-sitter grammar reads `f x = 'label` followed by a loop whose body opens with
anything but a keyword as a lifetime expression. That gap predates this change (main's
grammar fails the same way on a body of `x = c`), and `if` stepped around it, so
`first_square_over` now binds its labelled block.

Follow-throughs: `Keyword::If` and `if_statement` removed; `if` at the start of a
statement or a binding's value is `VLT0118` (`tests/ui/retired_if.vlt`, which also pins
a binding named `if`); the `until` and `while` helps and `voltaic migrate`'s `until`
respelling now write the row; the tree-sitter grammar's `if_statement` and
`conditional_expression` became `ladder_statement`; the three highlighters,
`construct_coverage`, `GRAMMAR.md`'s rows, `keyword_usage.rs`, the formatter fixtures,
and the Rust tests that embed source. **46 → 45 keywords.** `classify.vlt` keeps
recognising `if`, because it classifies generation-1 sources, and `RUST_KEYWORDS`
keeps it, because it is a Rust keyword.

### 10.54 `case`/`of` deleted: rows on one scrutinee are the `match`

Industrial/voltaic#32, 2026-12-07. Wave 2's seventh deletion. §10.51 measured that a
ladder of pattern rows lowered to an `if let` chain where `case` lowered to `match`,
which gives up rustc's exhaustiveness check. So this follows `while`'s order (§10.52):
**fold, refresh, migrate**, and the fold is in the parser, as `if`'s was (§10.53).

**The fold.** A ladder of **two or more** rows that all test the same scrutinee by
pattern, the last optionally `_`, is folded into `Expr::Case`, the node `case … of`
built. Each row's pattern is an arm's pattern, the rest of its condition (`&& g`) is
the arm's guard, and its body is the arm's body. "The same scrutinee" is compared on
tokens, so `self.stmts.as_slice ()` in every row is one scrutinee and is evaluated
once. Every analysis that read `Expr::Case` (emit, Lattice, the driver, the Lean
printer, the formatter) reads the rows unchanged. A lone pattern row stays an
`if let`, as does a ladder over different scrutinees or with a plain condition among
its rows. A lambda whose body is only such a ladder is the `match`, as `\v -> case v
of` was.

**The rule reaches ladders that were never `case`.** §10.53 migrated every `if x is P`
/ `else` to rows, and those are rows on one scrutinee too. Measured with the previous
blob and the intermediate blob over main's unmigrated source, **29 `if let … else`
sites in 18 generated files now emit `match`**, and one statement chain with no `else`
(`specialise.vlt`'s `substitute_site`) became a non-exhaustive `match`, which rustc
refused (`E0004`); it gained the `| _ = ()` row it had implied. That is the rule
working rather than a regression: the alternative, folding only ladders with two or
more *patterns*, would have moved the 231 `case`s with one arm and `_` to `if let`
instead, including every `n | n > 0 ->` arm, whose `if let n = x && n > 0` rustc warns
about as irrefutable.

**Three defects the migration found.**

| | found by | now |
|---|---|---|
| `emit_condition` dropped the brackets of every operand, so `x is P && (a \|\| b)` emitted `let P = x && a \|\| b` | `voltaic-lattice`'s `ty.rs` differing after the migration (an arm guard `args.len () == 1 && (name == "&" \|\| …)`) | a bracketed `\|\|` joined to other operands keeps its brackets. No existing `if` had one, so nothing else moved |
| a value ladder dropped the trivia above its first row | the formatter's `statements` fixture losing `-- The literals first.` | a `match`'s first arm keeps it, as `case`'s did |
| the formatter printed a binding's pattern bare, so `(Tagged flag _) = tag n` came back as `Tagged flag _ = tag n`, which does not parse | the lone-arm migration below | a pattern that opens on a name and goes on is bracketed, unless the binding has an `else` tail |

**The order: fold, refresh through an intermediate blob, migrate.** The previous blob
parses the rows but does not fold them, and the migrated compiler needs the fold (an
exhaustive `case` with no `_` becomes rows with no `_` row, which only a `match`
types), so the chain gained a second link (`seed/SEED.md`):

1. The fold alone, with the tree still written with `case`, bootstrapped by the
   previous blob, built an intermediate blob (sha256 `900ee715a8af545b801b1bd1a3d136aecfb1a2d050aa70eed491de490c359f04`).
2. Every `case` was migrated by a script: **852 in 173 files, 761 of them in the
   compiler**. 837 were mechanical. A `case` at the start of a statement became a
   statement ladder; any other `case` (a binding's value, an assignment, a clause body,
   a lambda body, an arm) kept its line and the arms became rows in place. Blank lines
   between arms went, because a blank line ends a ladder. A scrutinee or guard holding
   `||`, `$` or a lambda was bracketed. 15 were by hand: 14 single-arm `case`s are
   irrefutable, so each became a binding (`(a, flag) = pair n`), and one typed arm
   (below). The 15 Rust tests that embed a `case` and the 2 tree-sitter corpus cases
   went through the same rewrite. `voltaic fmt` then ran over the migrated files.
3. The intermediate blob bootstrapped the migrated tree, whose blob is the one
   committed, and that blob rebuilt itself byte for byte.

**Measured, not argued.** The committed blob's output for the migrated tree equals the
intermediate blob's output for the unmigrated tree in every generated file of every
crate, **ignoring blank lines**, apart from the two files edited by hand: `visit.rs`,
whose tests embed source, and `specialise.rs`'s `_ => ()` arm.

**What went with `case`.** Plan 62 leaf 3's pattern ascription, `Err e : Oops ->`, was
only ever read in an arm, and a row's pattern takes no type for the reason a typed
binding's pattern does not. It lowered to a `let` at the top of the arm, so
`examples/ascription.vlt.md` now writes that `let` (`e : Oops = e`) and its golden moved
only in comments. `CaseArm.ty` and `Expr::Ladder` are no longer constructed; removing
them is mechanical and left for its own change. In `examples/case.vlt.md` the comment
above the first arm of a statement ladder now leads the `match` rather than its first
arm, because a statement's leading trivia is the statement's.

Follow-throughs: `Keyword::Case` and `Keyword::Of`, `case_of`, `case_arm` and the
plan-60 `condition` entry that only `case` arms used; `case … of` is `VLT0118`
(`tests/ui/retired_case.vlt`, which also pins a binding named `case`); a function
whose whole body is one `match` needs no `()` tail, as an inline `case` body did not;
the formatter prints a `match` as rows and keeps a row's body where its author wrote
it (fixture C2); the tree-sitter grammar loses `case_expression` and `case_arm`, and a
row takes the inline assignment and exits an arm took (#15); the three highlighters and
both `locals.scm`; `construct_coverage`, `keyword_usage.rs` (which reads
`from_text`'s rows now), `editors.rs`, `classify_corpus.rs` (whose `case ` test matched
`is_uppercase ||`), `GRAMMAR.md`'s rows, and the Rust tests that embed source.
**45 → 43 keywords.** `classify.vlt` keeps recognising `case`, because it classifies
generation-1 sources.

### 10.55 `for` deleted: a loop over a cursor is the `for`

Industrial/voltaic#32, 2026-12-07. Wave 2's eighth deletion. §10.51 measured that
`for`'s replacement could not be the iterator method alone: a closure is not a
loop, so `break`, `continue` and `return` do not cross it. Doc 87 §5.6 names `loop`
as the only imperative iteration construct, so the replacement is a `loop` over a
cursor, and it follows `case`'s order (§10.54): **fold, refresh, migrate**, with the
fold in the parser.

**The surface.**

```
mut it = xs.into_iter ()
loop
  Some x = it.next () else break
  total += x
```

**The fold.** In any statement list, a binding `mut c = e` (a plain name, no type, no
`else` tail, no trailing comment) followed by a `loop` whose first statement is
`Some x = c.next () else break` (or `Some _`) becomes the node `for x in e` built,
with the rest of the loop as its body and the loop's label as its label. Every
analysis that read `Expr::For` (emit, Lattice's generation, hypotheses, modes and
rows, the driver, the specialiser, the Lean printer) reads it unchanged. A trailing
`.into_iter ()` on `e` is the `for`'s own conversion, so it is dropped with the
brackets it needed, and `(0 .. n).into_iter ()` is the range again. The node keeps
the cursor's name and whether `.into_iter ()` was written, which is all the
formatter needs to print the loop back.

The fold removes the cursor's binding, so it requires that nothing else reads the
cursor: its name appears exactly once in the loop (the `.next ()`), and its first
appearance after the loop in the same block, if any, is a new binding of the same
name (`mut it = …`, or `it = …`). Otherwise the loop stays a `loop`, which the
`while` fold (§10.52) emits as `while let Some(x) = it.next()` after the
`let mut it`. That is the program as written, not a refusal.

**The migration.** Every `for x in e` statement became the three lines above: **793
in 130 files, 753 of them in the compiler**, all by script. `e` kept its text when
its last link already yields an iterator (`.iter ()`, `.chars ()`, `.enumerate ()`
and the like, 443 sites) and gained `.into_iter ()` otherwise (350), bracketed unless
`e` was a path or a field chain. A loop inside another loop's body names its cursor
`it1`, `it2` and so on by depth, so the fold sees each cursor once in its own loop;
sibling loops reuse `it`, which the rule above admits. A comment on the `for` line
moved to the `loop` line. The 4 Rust tests that embed a `for` and the one
tree-sitter corpus case went through the same rewrite, and `voltaic fmt` then ran
over the migrated files.

**Measured, not argued.** The intermediate blob (the fold alone, bootstrapped by the
previous blob, sha256 `0e7d8bda02bc4b2d823afd61c02d9808d7eed263a4bc2aeefb602275412058b5`) regenerates every crate from the migrated tree
**byte for byte** as it did from the unmigrated tree, blank lines included. The
committed blob does the same, and rebuilt itself byte for byte. Unlike `if` and
`case`, no file needed a hand edit and no generated line moved. The first attempt
found 8 loops that did not fold, all for one reason: a later sibling statement held
a nested loop that rebound the same cursor name in an inner block, which the first
version of the rule counted as a use. The rule now reads only the first appearance
after the loop, as stated above.

**The cost, stated.** The cursor form is two lines longer than `for` at each site,
1,586 lines over the corpus, and it states the iterator protocol Rust's `for` hides.
That is doc 87 §5.6's choice (one imperative loop) and not one this row re-opens;
bounded iteration that needs no early exit can still be a comprehension or an
iterator method, which the migration did not attempt because neither folds back to
`for` and the byte identity above was the gate.

**`in` is contextual.** It is no longer a keyword: a comprehension's draw reads it
by its text after a name, and so does `export(in path)`. A binding named `in` is
legal and escapes to `r#in`, because `RUST_KEYWORDS` keeps it. The highlighters keep
colouring it, which `editors.rs` now lists among the coloured words that are not
keywords.

Follow-throughs: `Keyword::For` and `Keyword::In`; `for`, a name and `in` at the
start of a statement is `VLT0118` (`tests/ui/retired_for.vlt`, which also pins a
binding named `for`); the label message no longer offers `while`, `until` or `for`;
`Expr::For` gains `cursor` and `into_iter`; the tree-sitter grammar loses
`for_statement` (a cursor loop is a binding and a `loop_statement`), and the
highlighters and both `locals.scm` follow; `construct_coverage`'s `for` row
witnesses the step, `keyword_usage.rs`, `editors.rs`, `GRAMMAR.md`'s row, the emit
tests (rewritten as fold tests, with one that a cursor read after the loop is not
folded), and `examples/control.vlt.md`'s comments. **43 → 41 keywords.**
`classify.vlt` keeps recognising `for`, because it classifies generation-1 sources,
and `RUST_KEYWORDS` keeps `for` and `in`, because they are Rust keywords.

### 10.56 Wave 6 measured: it is three changes, and the ticket mislabels the first

Measured on `main` at 98f08f40, before any change.

**`pub` is the keyword, not the thing to remove.** §1.4's list and doc 87 §8.2 name
`pub` as the one visibility keyword; `export` is the Voltaic 1 spelling, and it is what
every corpus file writes today. `pub` is not a Voltaic spelling yet (the only `pub` in
any `.vlt` is a string in `RUST_KEYWORDS`). `MIGRATION.md`'s row 6 and the #289
checklist read "no `pub` (`export` becomes the only marker)", which inverts doc 87;
doc 87 is the surface (§10.23), so the row is corrected and the checklist item means
"`pub` replaces `export`".

| Count, 756 `.vlt` files | lines |
|---|---|
| `export` as a line's first word | 2,289 (2,077 in `crates/*/vlt`) |
| of those, `export(crate)` | 891 (39%, not the 3% doc 87 §8.2 assumes) |
| of those, `export(in …)` or `export(super)` | 9 |
| `import` | 620 (542 in `crates/*/vlt`), in 165 files |
| `module` | 142 |
| `use`, `mod`, `island` as a line's first word | 0 |

**Three independent changes**, in the order they can land:

1. **`export` becomes `pub`.** Lexer keyword, parser, formatter, emitter, tree-sitter,
   editors, a `voltaic migrate` transform, `export` refused as `VLT0118`, and a
   corpus-wide respell whose generated Rust is identical. Mechanical; needs a seed
   refresh as a recorded chain because the compiler's own `.vlt` is respelled.
2. **`export(crate)` and `export(in …)` are deleted.** Doc 87 §8.2 maps them to "no
   marker: visible in its own file and its directory's descendants". That is
   `pub(super)`-shaped, not `pub(crate)`, so 891 corpus items would change their
   generated visibility, and cross-directory users of those items would stop
   compiling. This changes the generated Rust of existing programs and the plan's
   97% premise is off by an order of magnitude, so it needs an owner decision
   before any code (options: keep `pub(crate)` spelled in a `rust` block only;
   or emit `pub(crate)` for every unmarked item, which erases the privacy the
   marker-less default was meant to give).
   **Declined (#349, orchestrator decision, owner-delegated, reversible):** `pub(crate)`
   stays spelled and the 891 items keep their generated visibility; doc 87 §8.2's
   deletion of crate-visibility is declined for 3.0.
3. **No imports: resolution against the crate, `Cargo.toml` dependencies and `std`,
   `VLT0501` on ambiguity, `import` and `module` deleted.** This is a resolver the
   compiler does not have (Lattice has none, §10.10; the driver reads `Cargo.toml`
   only to find the workspace root, `resolve.vlt:24`). It is the whole of the
   18% saving, and it is its own multi-PR slice: cross-file name resolution, the
   ambiguity diagnostic and its ui fixture, a transform that deletes the 620 imports
   it can prove redundant, and a seed refresh.

Slice 1 is the only one that is both unblocked and additive in effect; 2 waits for
an owner decision and 3 for design of the resolver.

**Applied to the corpus (#350 PR 3a).** The g2 seed was refreshed as a two-link chain (`seed/SEED.md`) so the blob carries the resolver, and `voltaic migrate --imports` ran over `crates/*/vlt`, `examples` and `tests/golden`: **816 import names removed, 717 kept; import lines 562 to about 340 (generate.vlt and parser.vlt keep theirs: the resolver emits a `use` per name and their generated Rust would pass the 1,500-line cap), about 120 `.vlt` files touched.** Generated Rust is identical ignoring `use` order (`generated_snapshot` unchanged; two goldens, `module.vrs` and `operator.vrs`, moved in `use` order only). `generated_snapshot`, `port`, `examples` and `across_the_turn` pass with no skips.

Why the rest stay: 141 `module` lines (not touched by `--imports`); 177 of the 338 remaining import lines name only lowercase items (functions, modules, constants), which the resolver does not look up (it resolves capitalised type names); 104 are `pub import` re-exports, which are API and not redundant; 9 are glob, `as` or `self` forms, which the migration leaves alone; and the remainder name a capitalised item that the resolver cannot prove (ambiguous at its level, or not in the dependency's root API).

One resolver gap found by building the migrated tree: a name spelled only inside a `rust """` hatch or a macro argument (`thread_local!`, `matches!`) is invisible to the resolver, and removing its import broke `voltaic-emit` and `voltaic-lean`. `voltaic migrate --imports` now keeps any name spelled inside a hatch or on a macro-call line. Teaching the resolver itself to see them is a follow-up and a precondition of refusing `import` (PR 3b).

**Declined for 3.0 (#350 PR 3b, orchestrator decision, owner-delegated, reversible): `import` and `module` stay keywords.** About 340 import lines remain after PR 3a and cannot be removed: 177 name only lowercase items the resolver does not index, 104 are `pub import` re-exports (API), 9 are glob, `as` or `self` forms, names used only in a `rust """` hatch or a macro argument are invisible to the resolver, the rest are capitalised items it cannot prove, and generate.vlt and parser.vlt hit the line cap; 141 `module` lines are untouched by any resolver. What shipped instead: the import-free resolver (#352), `VLT0501` (#353) and `voltaic migrate --imports` (#354), whose hatch/macro guard is now tested (`tests/migrate/imports_opaque.vlt`). Teaching the resolver to see hatches and macros remains a possible follow-up, but is no longer a precondition of anything.

#### Milestone 16 note: the keyword count is 39 (#289 wave 4, 2026-12-09)

the count is 39, not doc 97 section 1.4's eleven. Measured 2026-12-09: all 40 lexer keywords were read by the parser, and none shielded only the output. `try` was the one that existed only to refuse a retired spelling (VLT0118), so it is now an identifier, and the parser refuses `try` followed by an indented body (`voltaic migrate` respells it as before). A user may now name a binding `try`; it emits as `r#try`. Kept, and the decision that keeps each:
  - `import`, `module` (#350, declined deletion); `pub` (#348 and #350, the export marker stays); `else` (#332, `else`-infix); `is` (pattern test, kept with `else`); `or` and `as` (waves 9 and #133 still spell or-patterns and casts); `self` (#320 not landed, the final count is ten once it deletes `self`); `Self`, `true`, `false` (the reserved list in owner Q4 on #32, counted separately from the eleven).
  - `data`, `newtype`, `deriving`, `errors`, `union`, `type`, `class`, `instance`, `given`, `where`, `impl`, `dyn`, `fn`, `const`, `static`, `mut`, `move`, `async`, `unsafe`, `extern`, `loop`, `do`, `break`, `continue`, `return`, `with`, `test`, `rust`: each spells a construct in the corpus today (the lowest counts: `union` 2, `errors` 3, `extern` 3, `with` 4, `fn` 5, `static` 5), and no ruling has chosen the replacement spelling that would let it go contextual. Reopen as a keyword-by-keyword decision for 3.0; `keyword_usage.rs` asserts 39 so each cull changes the number on purpose.

### #313: juxtaposed type arguments

Type arguments in <…> (#313): refused as VLT0118 wherever a juxtaposed spelling exists (write Vec i32, Map K V). Kept, because they have none: lifetime arguments (Parser<'a>, for<'a>), const arguments (Foo<3>, Foo<{N}>), associated-type bindings (impl Iterator<Item = X>), and given <…> signatures. voltaic migrate respells Vec<i32> through fmt (uppercase heads only).

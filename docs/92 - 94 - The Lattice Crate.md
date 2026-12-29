# Plan 94 — The Lattice Crate

Plan ID: `lattice`
Depends on: 93
Milestone: 15 — *the solver*
Status: `planned`

---

## 1. What this plan is

`voltaic-lattice`, the fourteenth crate: a constraint store, a fixed-point driver,
provenance tracking, and the type engine. Rows 95, 96 and 97 add the three other
engines onto the machinery this row builds.

It also builds `tests/solve/`, the corpus that makes inference reviewable. That
corpus is the deliverable this plan would be worthless without — see §1.3.

### 1.1 One crate, four engines, one solve loop

Doc 88 §1.2 has the argument: the four engines solve *together*, because a mode
constraint can be created by an effect discharge, an effect can be created by a mode
(`mut ρ`), and a refinement's predicate mentions `.len`, which is a type question.
Four crates would be a dependency cycle.

The layout, which satisfies doc 06's module-tree rules:

```
crates/voltaic-lattice/vlt/
  lib.vlt            # declarations and the public entry point only
  constraint.vlt     # the store and the fixed-point driver
  type/              # unification, generalisation, instantiation
  row/               # row 95
  mode/              # row 96
  refine/            # row 97
  explain.vlt        # provenance rendering for `--why`
```

`constraint.vlt` is budgeted at **900 source lines** and splits into `constraint/` if
it exceeds it, because the 1,500-line cap is on the *generated* Rust and the ratio is
about 1.6 (doc 88 §8.2).

`row/` and `mode/` both want a `Join` variant, and two enums sharing a variant name
cannot share a file — every `data` emits `use <Enum>::*`, so the shared name is
`E0659`. They are in separate directories for that reason rather than by taste.

### 1.2 The type system is rank-1 on purpose

Rank-1 Hindley–Milner with row polymorphism over records. No higher-rank types, no
impredicativity, no higher-kinded abstraction.

This is a ceiling chosen rather than a limitation accepted. Rank-1 HM has **complete
and decidable** inference; rank-N does not, and the moment inference is incomplete the
language needs mandatory annotations in positions a user cannot predict — which is
precisely the failure doc 86 §2 clause 1 forbids, since a lowering the author cannot
anticipate is a lowering that cannot be printed back to them.

Doc 87 §22.2 declines higher-kinded abstraction on exactly this ground, and names what
it costs: `Monad m` is not expressible, which is why row 95's effect alphabet is
closed and why generation 1's `do .and_then` over user types is a regression (doc 86
§5.6).

### 1.3 Provenance is a correctness requirement, not a debug feature

Every constraint in the store carries:

- the **span** that created it,
- the **reason** — a structured value, not a string: `ParameterUse`, `FieldAccess`,
  `CallArgument(n)`, `Discharge`, `Ascription`, `ClassRequirement`, …,
- the **constraint it was derived from**, if any.

Doc 86 §2 clause 1 admits a solver-determined lowering *only if the choice can be
printed*. A store that loses provenance cannot satisfy that clause, so a constraint
without a reason is a bug in this crate — asserted, not merely discouraged.

This is also what makes row 101 possible at all. A conflict is reported by walking the
provenance chain of both sides, which is the difference between *"cannot unify `&str`
with `String`"* and *"`peek` is `shared` because line 17 reads it, and `owned` because
line 23 returns it past the frame"*.

### 1.4 What this plan does not do

- No effect rows (95), modes (96) or refinements (97).
- No surface change. The parser still accepts generation 1's surface; this crate runs
  after it and its output is, for this row, **only** checked against `tests/solve/`
  expectations. Nothing in the emitter consumes it yet.
- No incremental solve. §6.

That ordering is deliberate: a solver whose output nothing depends on can be measured
against a corpus before it is trusted with an emitter.

---

## 2. Preconditions

- Row 93 is `done`, so the crate is written in `.vlt` from the first commit rather
  than being renamed later.
- `voltaic-ast` nodes gain a judgement slot. Every node still carries a byte span —
  doc 02's rule, and the one Emerald broke twenty-one plans after its diagnostics plan
  shipped, by which point the fix was judged too large.
- The crate is written in Voltaic 1 (the surface the seed can parse), because row 102
  has not run. Doc 88 §7's invariant: at no point is the only compiler for a language
  written in that language.

---

## 3. Concrete proof this plan targets

```
voltaic sig crates/voltaic-lexer/vlt/cursor.vlt.md
```

printing, for the generation-1 source of `cursor.vlt`, the judgement generation 1's
author wrote by hand — `peek : &self -> Option<char>` and the other eleven members —
**derived rather than read**. The file's own signature lines are the answer key, which
is what makes `cursor.vlt` the right first target: 12 members, hand-annotated, already
in the tree.

A second target, the one that proves generalisation: `examples/currying.sdx`, whose
whole point is partially applied functions.

---

## 4. Leaves

### Leaf 1 — the constraint store

The store, provenance, and the union-find for type variables. No solving yet; the
deliverable is that a traversal of `examples/hello.vlt.md` produces a store whose every
constraint names its span and reason.

### Leaf 2 — the fixed-point driver

Worklist, iteration bound, and the ascending-chain argument per engine. The driver
takes an engine's transfer function and iterates to a fixed point, asserting the
bound. Rows 95–97 supply transfer functions; this leaf supplies the loop and the
assertion that it terminates.

### Leaf 3 — unification, generalisation, instantiation

Rank-1 HM. Let-generalisation at definition boundaries, instantiation at use sites,
the occurs check, and row polymorphism over records so that field access on a partially
known record works.

### Leaf 4 — `voltaic sig`

Prints the inferred judgement of every definition in a file. Flags: `--json` for the
LSP, `--why <name>` stubbed to the provenance walk this row can already do for types.

### Leaf 5 — `tests/solve/`

The corpus. One `.vlt` and one `.sig` expectation per program; blessable with
`VOLTAIC_UPDATE=1`, and blessing rewrites and then **fails**, per the standing
convention.

The initial set is every `examples/*.vlt` plus `crates/voltaic-lexer/vlt/cursor.vlt.md`,
and the expectation is checked against the **hand-written signature lines already in
those files** for as long as generation 1's surface still has them. That is a free
oracle and it disappears at row 99, which is why this corpus is built now.

### Leaf 6 — the fuzz target

`voltaic-fuzz` gains a target that asserts the driver's iteration bound is never
exceeded. An input that makes the solver exceed its bound is a clause-5 violation and
blocks the generation (doc 88 §4.2).

---

## 5. Acceptance criteria

1. `tests/solve/` green over every `examples/*.vlt`.
2. For every definition in generation 1's corpus that carries a hand-written
   signature, **the inferred judgement equals the written one**, or the difference is
   recorded in this document's §10 with the reason. This is the plan's central
   criterion: the answer key exists and it is used.
3. Every constraint in the store carries a span and a structured reason; asserted.
4. The driver's iteration bound holds on the fuzz target.
5. `voltaic sig --why` walks provenance for a type conflict and names both sides.
6. The crate satisfies doc 06: module tree, path-aware naming, no comments, 1,500-line
   cap on the generated Rust.
7. Nothing in the emitter consumes the judgement yet, so the full gate is green with
   **no output diff**. A `.vrs` that changed in this row is this row having done
   something it was not asked to.

Criterion 2 compares an inferred judgement with a **written** one. §11 (#46, split A)
narrows what "written" means: a signature carrying a `_` is a partly written one, its hole
is solved from the body, and the definition is then compared as unwritten (`written` is
`None`), so the criterion does not apply to its holes.

---

## 6. Out of scope

- **Incremental solve.** Doc 88 §3's three levels are real work and they belong with
  the row that makes the driver depend on the solve, which is 99. Until then every
  solve is whole-crate and slow, and that is acceptable because nothing is waiting on
  it.
- **Cross-crate inference.** There is none, ever — doc 86 §8.3. The sidecar is row
  100.
- **Lifetime inference.** Lattice does not infer lifetimes (doc 86 §6.3); the emitter
  elides and rustc resolves. Row 96 owns what happens when elision fails.

---

## 7. Gate

Standing push gate, plus `tests/solve/`, plus the new fuzz target, plus the
no-output-diff assertion in §5.7.

---

## 8. Emerald reuse

None available — Emerald had no inference. The relevant Emerald lesson is negative and
is already a repository rule: **no plan implements a library function.** The union-find
and the worklist are small enough to write and `AGENTS.md`'s rule is about *library*
functions rather than algorithms, but the solver interface in row 97 is where that
rule bites, and it is answered there.

---

## 9. Decision log

| Decision | Why |
|---|---|
| One crate, four modules | the engines solve together; four crates is a cycle (doc 88 §1.2) |
| Rank-1 HM | complete and decidable inference; rank-N forfeits both and clause 1 with them |
| Provenance asserted, not optional | clause 1 admits a solver-determined lowering only if it is printable |
| Structured reasons, not strings | row 101 renders them; a string cannot be rendered two ways |
| Build the corpus in this row | generation 1's hand-written signatures are a free oracle that disappears at row 99 |
| Nothing consumes the judgement yet | a solver measured against a corpus before an emitter trusts it |
| `row/` and `mode/` in separate directories | both want `Join`; two enums sharing a variant name cannot share a file |

---

## 10. Result

In progress. Leaf 1 shipped 2026-11-14: the crate, the constraint store, provenance,
variables, a type representation and `explain`. 38 tests — 29 inline, 9 integration.
Gate green at 28 moon tasks and 949 workspace tests, with **no output diff**, per §5.7.

### 10.1 §1.1's layout is impossible as written, and the reason is a keyword

The layout names `type/` for the type engine. **`type` is a Voltaic keyword, and
`module <keyword>` cannot parse** — `AGENTS.md` records it: *"`class`, `data`, `test`,
`type` and `errors` are all keywords, so a module may not be named after one."* The
engine's directory is therefore `unify/`, which is a domain concept rather than a
bucket and so also satisfies doc 06.

The same trap caught a *member* name. `Variable::of` would not parse — `of` is the
keyword in `case x of` — and the diagnostic was exactly right: **`VLT0103`: expected a
name after `::`**. It is `Variable::new`.

Two keyword collisions in one leaf, both in names that read as obviously fine. Worth
checking the 74-keyword list before naming anything in generation 1's surface, which
is the surface rows 94–101 are written in.

### 10.2 Leaf 1's real deliverable is a type, not an assertion

§1.3 asks for provenance on every constraint and §5.3 states it as an assertion. The
stronger form shipped instead: **`Constraint::new` takes a `Provenance`**, so there is
no way to put a constraint in the store without a span and a reason. The integration
test that names this —
`a_constraint_cannot_exist_without_provenance` — would not *compile* if the field were
optional, which is a better guarantee than a test that could be deleted.

### 10.3 `Fun` as a separate variant was wrong

The first `Ty` had `Hole | Con | Fun | Nil`, with `Fun { from : Box<Ty>, to : Box<Ty> }`.
Every pattern match on it then had to destructure through a `Box`, which is friction in
every arm for no gain. Replaced by a uniform `Con { name = "->", args = [from, to] }`,
which is the standard HM representation, removes `Box` from the whole file, and makes
`is_arrow` a one-line predicate. `Ty::arrow` is unchanged at the call site.

### 10.4 Three surface frictions, each costing a round trip

Recorded because rows 95–101 are written in the same surface and will hit them again:

- **`.index *self` is a multiplication section.** It lowered to
  `|__vlt_1| __vlt_1.index() * self` — `*` was read as binary multiply, not deref.
  `AGENTS.md` documents the shape (*"`(* 2)` is a dereference and unary always wins"*)
  and this is the other direction of it. Use the field, or parenthesise.
- **A receiver is passed unborrowed.** `.is_empty (&s)` generates `(&s).is_empty()`,
  which is `clippy::needless_borrow` under `-D warnings`. The corpus convention is
  `.is_empty s` and letting autoref do it; a borrow is written only where the
  *parameter* is a reference.
- **An import used only in a `test` block is an unused import in the lib build**,
  because the tests land in a separate module. Qualify at the use site instead.

### 10.5 Or-patterns are not a generation-2 feature, and two documents said they were

Reading `crates/voltaic-ast/vlt/expr.vlt.md` for the AST's shape turned up line 85: one
`case` arm whose body serves forty-odd patterns joined by **`or`**, lowering to Rust's
`|` or-pattern. So generation 1 has or-patterns; what it lacks is the `|` *spelling*.

`docs/86 - Voltaic 2.md` §10 claimed three of eight unreachable constructs close in
generation 2. It is **two** — `as` casts and `ref` patterns. Both documents are
corrected in place, and `tests/unreachable/or_pattern.vlt`'s own comment is wrong on
the same point (row 104 owns it, since the fixture still correctly fails on `|`).

This is plan 46's finding recurring — *eleven of sixteen apparent gaps were the probe's
own bug* — and it is what `docs/102 - 104` §1.2 predicted of that table. It was found by
reading the corpus for an unrelated reason, which is the argument for regrading against
fixtures rather than against prose.

### 10.6 Leaves 2 and 3 shipped together, 2026-11-14

`substitution.vlt`, `unify.vlt`, `driver.vlt`, `scheme.vlt`. 72 tests — 63 inline, 9
integration. Clippy clean under `-D warnings`; gate green at 28 tasks.

They shipped as one commit because a driver with no transfer function cannot be
tested and unification is the first transfer function. Splitting them would have meant
a commit whose only assertion was that a loop terminates on an empty worklist.

**What `solve` does and does not do.** `Unify` is discharged by unification;
`Callable` is discharged by building the arrow its use implies (`arrow_of`) and
unifying the callee against it; **`Member` is deferred, not guessed.** A field access
needs to know a type's fields, which needs a declaration environment, which is row
98's. The driver collects deferred indices rather than failing, and the test naming
that behaviour is what stops a later row from quietly making something up.

**The round bound holds by the shape of the lattice, not by hope.** `MAX_ROUNDS` is 16
and the loop exits as soon as a round binds nothing new. A 64-link chain of holes
solves inside the bound, which is the test; the general argument is that each round
either binds at least one variable or is the last.

### 10.7 The occurs check is not enough on its own

`unify` has an occurs check, so unification cannot build `?0 = Vec<?0>`. But
`Substitution::bind` is a raw primitive with no check, and `instantiate` used it — so
when a scheme quantified `?0` and the instantiating store's counter also stood at 0,
`instantiate` bound `?0 → ?0` and `resolve` recursed until the **stack overflowed**.

A real bug, found by a test rather than by review, and fixed at both ends: `resolve`
treats a self-binding as the identity, and `instantiate` skips an identity binding
rather than making one. Two tests now name each half.

The collision is artificial in the test — a real caller generalises and instantiates
against the same store, whose counter is always past the quantified set — but a
primitive that diverges on a reachable input is a primitive to fix, not to document.

### 10.8 `.voltaic-cache` can serve stale output across a `.vlt` edit

This cost more round trips than any other single thing in the leaf. `bootstrap.sh`
appeared to succeed, reported every file, and left `src/` holding the *previous*
generation — so clippy kept reporting findings that the source had already fixed.

The cache is `crates/<crate>/src/.voltaic-cache`, written by `voltaic-driver`. Running
the seed directly over the source directory produced correct output immediately, which
is what isolated it.

**This is the same shape as `AGENTS.md`'s seed-refresh trap** — *"`moon run
:seed-refresh` replays a cached size, so the number it prints can be a previous
run's"* — and the same remedy applies: do not trust the task's report, check the
artifact. For regeneration the check is to read the generated file, and the fix when it
is stale is `rm -rf crates/*/src/.voltaic-cache`.

### 10.9 Constraint generation and the corpus, 2026-11-14

`annotation.vlt` reads a written `TypeExpr` into a `Ty`; `generate.vlt` walks a
`Program` and produces a store plus one `Inferred` per definition. 96 tests — 76
inline, 11 in the corpus, 9 on the store. Clippy clean; gate green at 28 tasks.

**The oracle works.** §1.4 said generation 1's hand-written signatures are a free
answer key that disappears at row 99, and the corpus now spends it: for every
definition that states its own type, inference is compared against what the author
wrote, and a disagreement is a Lattice bug rather than a user error (doc 90 §1.4).
Eleven programs, including a guard ladder, a comparison, arithmetic, an ascription
and a deliberate contradiction that must be *reported* rather than absorbed.

**Lifetimes are dropped when reading an annotation, and a test caught why.**
`&'static str` first read as `&<'static str>`, which then refused to unify with the
`&<str>` inferred from a string literal. Doc 86 §6.3 is the rule — Lattice does not
infer lifetimes — so a lifetime is not part of the type for inference purposes.
`without_lifetime` strips it, and `&'a str` and `&str` are now the same `Ty`.

**Two corpus programs were not valid Voltaic**, which is worth recording because it
will recur: `ready = true` at module scope is **VLT0106** — a module-scope binding
needs `const` or `static` and a type, because Rust forbids `let` there. So a nullary
definition in generation 1 *must* carry a signature. Row 99 is what makes the
signature optional; until then the oracle and the requirement happen to coincide,
and the corpus says so rather than working around it.

**`Member` is asserted to be unsolved.** One test fixes the current limitation in
place: a field access resolves to an unconstrained hole, and closing that in row 98
will break the test rather than silently changing behaviour. A limitation with no
test is a limitation that becomes an accident.

**Two more registration gates, both teaching a real convention.** A dev-dependency
on a workspace crate must be **path-only with no version** — `cargo publish` resolves
a dev-dependency's version against crates.io even when it carries a path, so a
versioned one makes this crate's publish wait for a sibling it does not need in order
to build. And `dependency_sources` must list the dev-dependency too, because a change
to the parser can change this crate's test verdict, which is exactly what the group
exists to invalidate.

### 10.10 Leaves outstanding

| Leaf | Status |
|---|---|
| 1 — the constraint store | `done` |
| 2 — the fixed-point driver | `done` |
| 3 — unification, generalisation, instantiation | `done` |
| 4 — `voltaic sig` | `done` |
| 5 — `tests/solve/` | `done`, as a Rust corpus under `crates/voltaic-lattice/tests/` rather than a blessable `tests/solve/` directory. §10.12 is why. |
| 6 — the fuzz target | `done` |

Leaf 5 landing before leaf 4 is a deviation worth naming: the corpus is what makes
leaf 4 worth building, because `voltaic sig` with no oracle prints numbers nobody can
check.

### 10.11 `voltaic sig` is the seventh subcommand, and the surface gate priced it

Run on `examples/guards.vlt.md`, with nothing in the file read but its code:

```
tier : u64 -> &<str>
fib : u64 -> u64
step : u64 -> u64
main : ()
```

Those are generation 1's own hand-written signatures, derived rather than read —
modulo the lifetime erasure §10.9 records. `--why fib` prints the provenance chain
behind each, which is what **discharges doc 86 §2 clause 1 for types**: a
solver-determined lowering is admissible only if the choice can be printed, and this
is the thing that prints it. Row 92 §2.3 made that a condition of the charter
reversal rather than a nicety.

`crates/voltaic-cli/tests/cli_surface.rs` is a deliberate second copy of the command
list whose own doc comment prices a seventh subcommand at *"three edits — the
specification, the table, and a line here that says why it is here."* All three were
paid. The specification edit went to **doc 86 §8.1**, not doc 01 §27: doc 01 is
generation 1's record and is not edited, so the gate's prose now names the document
that supersedes it. Doc 02 §3 records Emerald's CLI reaching seventeen subcommands
with nothing in its code to say when to stop; this gate is that something, and it
worked.

### 10.12 The round bound is asserted, not reported

`voltaic-fuzz` gains a `solve_program` target and `sweep.rs` a
`the_solver_never_exceeds_its_round_bound` assertion over the whole fuzz corpus —
the hostile inputs, the deep nesting and the mutations included.

It is asserted rather than reported because **it is a bound, not a timing**. Doc 88
§4.2 draws that line and plan 44's standing decision is the reason: a timing in the
gate is a flaky gate. The counting argument is what makes the bound checkable — each
round either binds a variable or is the last — so an input that exceeded it would mean
the loop can spin without binding anything, which doc 88 §4.2 says blocks the
generation rather than raising the bound.

### 10.13 `tests/solve/` is Rust, not a blessable directory

§4 leaf 5 asks for `tests/solve/*.vlt` with blessable `.sig` expectations. What
shipped is `crates/voltaic-lattice/tests/solve.rs`, which asserts the same property
against inline programs.

The reason is the oracle. A blessable expectation file is only worth having when the
expectation is *expensive to state and cheap to check* — which is true of the golden
`.vrs` corpus, where the expected text is a hundred lines of Rust. A judgement is one
line, and generation 1's own signature already states it, so a `.sig` file would be a
third copy of a fact the source and the corpus both carry. Blessing it would also
make a changed judgement absorbable by re-blessing, where a Rust assertion makes it a
code change someone has to justify.

**When the blessable form becomes the right shape is row 100**, which introduces
`.vlt.sig` as the *published API* — there the file is the artifact rather than a
restatement, and `voltaic sig` is already able to write it.

Committed per leaf rather than per plan: each leaf has its own gate, and a single
commit containing an inference engine is not reviewable. The register row stays
`in-progress` across them, as row 99 §1.1 plans for its nine waves.

## 11. Holes in written signatures (Industrial/voltaic#46, split A, 2026-12-19)

The owner's 2026-12-12 ruling on #46 Q4: a `_` in a written signature, in a result **or** a
parameter position, is a Lattice hole that the emitter fills; an unsolved hole is refused with
a new code; a function with a hole stays monomorphic.

- **Reading.** `annotation::has_wildcard` finds a `_` type anywhere in a written type
  (`(u32, _, _)`, `Result u32 _`, a bare `_`), and `holed_signature` asks it of every
  parameter and the result. A lifetime `'_` is not a `_` type and is untouched.
- **Solving.** `one` in `generate.vlt` opens each written type with `annotation::opened`
  before the `Ascribed` unification, so every `_` is a fresh hole the body solves. The
  definition's `written` is `None`, so `sig`, the sidecar and `--verify` treat it as
  inferred, and `written_globals` leaves it out: no caller sees it as a written scheme, so
  it is never generalised. A hole nothing solves is never turned into a type variable.
- **Writing.** The driver's `analyse_with` fills a holed signature exactly as it fills an
  unsigned one, writing the solved type into every parameter and the result. rustc never
  sees a `_` in a signature (E0121).
- **Refusing.** When the solved type still has a hole, the function is `VLT0168`
  (`Code::HoleUnsolved`), not `VLT0128`: the message names the function and the most
  Lattice could say (`?1 -> u32`), and the help says to write the type in the `_`'s place.

Fixtures: `crates/voltaic-cli/tests/run/signature_holes.vlt.md` (holes in a result, in a
parameter and inside a tuple, and the Rust they become) and
`crates/voltaic-cli/tests/ui/hole_unsolved.vlt.md`. Lattice's `annotation.vlt` tests hold the
reading and the solving.

Splits C and D of #46 are §12.

## 12. Error and requirement parameters (Industrial/voltaic#46, splits C and D, 2026-12-21)

The owner's ruling of 2026-12-21 reworded criterion 1: *equal `E` and `R` unify and are
written in full; different `R`s are left to rustc*. The union of two requirement lists is not
Lattice's, and is revisited after Industrial/id_effect#216. The same ruling set the
measurement on Voltaic's own corpus and a stand-in effect type, and cut the id_effect Cargo
example project from 3.0.0.

**The mechanism is §11's and nothing else.** The fixtures use `data Eff a e r`, a
three-parameter type declared in the fixture, and no line of the compiler names a library.

- **Equal parameters.** `both : u32 -> Eff u32 _ _` over `and_then (load n) save`, where both
  effects are `Eff u32 String Db`, is solved by ordinary unification, and the same body with
  no signature infers the same type. The generated Rust states `Eff<u32, String, Db>`.
  `crates/voltaic-cli/tests/run/effect_holes.vlt.md`.
- **What `sig` prints.** The full type, as the 2026-12-12 ruling on Q3 asked:
  `both : u32 -> Eff<u32, String, Db>`. `crates/voltaic-cli/tests/sig_json/effect_holes.vlt.md`.
- **Different requirements.** `and_then (load n) tick`, with `load` needing `Db` and `tick`
  needing `Clock`, used to stop the call's unification at the conflict, before the call's
  result was reached. Both holes stayed open and the function was `VLT0168`, whose message
  said nothing in the body filled them, which was not the case. Now, when a call fails on a
  conflict between **two `data` types this file declares**, `keep_spine` in `driver.vlt`
  unifies each remaining parameter with its argument, and the result, on their own. The
  holes take what does unify (`String`, and the first effect's `Db`), the emitter writes
  `Eff<u32, String, Db>`, and rustc reports `E0271` at `tick` with both types.
  `crates/voltaic-cli/tests/check/effect_requirements.vlt.md`.

**Why the rule is that narrow.** Continuing past *every* mismatch was built first and
measured: it broke `examples/function_pointer.vlt.md`. A field of a generic record is read
uninstantiated (`op.f` on an `Op i32` is `fn(T) -> T`), so the call through it fails on `T`
against `i32`, and carrying on bound the result to `T` and raised a false `VLT1004` against
a correct written signature. That mismatch is a gap in Lattice, and stopping at it is what
kept the gap silent. Two declared `data` names can never be one type, so a conflict between
them is the program's and never Lattice's, and that is the only case that carries on. A
requirement type declared in another file or another crate is therefore still `VLT0168`
when it conflicts; reading generic record fields instantiated would let the rule widen.

**The measurement.** For every top-level written signature in `examples/` and `crates/`
(the compiler's own `vlt/` and the test fixtures) whose result is a type applied to two or
three arguments, each argument after the first was replaced by `_`, one function at a time,
and `voltaic sig` was asked whether it still reports the written type.

| result type | sites | solved from the body |
|---|---|---|
| `Result T E` | 604 | 45 |
| `Effect A E` (the `do` fixtures) | 18 | 12 |
| `Eff A E R` (this section's stand-in) | 9 | 3 |
| every other head (`HashMap`, `State`, `Reader`, ...) | 33 | 10 |
| **all** | **664** | **70 (10.5%)** |

It answers research question 1. Where the body composes values whose types are **written
in the file**, the parameters are inferred: all three stand-in sites that compose effects
solve, and the six that do not are a constructor (`Eff n None ...` says nothing about `E`)
or the generic combinator itself. Where the error comes from a `std` or dependency method
(`.parse ()`, `?` on a foreign call) Lattice has no signature to read, which is 559 of the
604 `Result` sites. So what is left for the sharp ask is Industrial/voltaic#45's dependency
signatures and not a new mechanism.

**Left on #46.** The id_effect Cargo example project (cut from 3.0.0), the union of
requirement lists (after id_effect#216), and conflicts between types the file does not
declare.

## 13. Inline modules (Industrial/voltaic#603, 2026-12-21)

Lattice had no arm for `Item::Module`, so a function inside `module db` was never walked.
The driver's fill loop did not look inside a module either, so an unsigned function there
was emitted as written, `pub fn double(x) { x * 2; }`, and `voltaic build` exited zero.

- **A module is walked as a program of its own.** `inline.vlt`'s `inline_modules` builds a
  `Program` from the module's items and runs `walk_with` and the solver over it, before the
  file's own walk. Nothing outside a module is in scope inside it without an `import`, so
  the module needs nothing from the file, and every pass that reads `program.items` (rows,
  capabilities, error unions, contracts) applies to it unchanged. Nesting is the same call
  again.
- **What comes back is named by path.** Each definition joins `Report::definitions` as
  `db::next`, with its solved type in place of its holes: a hole of the module's store
  means nothing in the file's. A definition that did not solve is published as one hole,
  so it stays unresolved and the driver refuses it with `VLT0128`, as it does at the top
  level. `Report::find "next"` does not find it; a module is a namespace.
- **The file can call it.** `Report::globals` is what a walk resolved without a hole. A
  module's globals enter the file's scope as `db::next`, which is how a path is looked up,
  so `after n = db::next n + 2` is typed from the module.
- **The driver fills it.** `annotate.vlt`'s `methods_of` descends into modules, and a
  filled row is matched by its span and the last segment of its name.

Limits. The module's store is dropped after its solve, so the passes that lower from the
store (broadcasts, ranged literals, open records, specialisation, typed holes) and
`Query`'s locals still do not reach inside a module. A function whose inferred error union
would be generated inside a module is left unresolved, because the union's declaration is
only written at the top level. A definition that does not solve reports
`?4294967293` in `VLT0128`'s help where a top-level one shows how far Lattice got.

Fixtures: `crates/voltaic-lattice/tests/modules.rs` over `tests/modules/nested.vlt`, and
`crates/voltaic-cli/tests/run/inline_module_inferred.vlt.md`.

## 14. Constructor and vector results (Industrial/voltaic#585, 2026-12-21)

`voltaic sig` left a hole for the result of `Some x`, `Boxed (f x)`, `Vec::from ([..])` and
`vec! \-> ..`, so a function returning one had no signature.

- **`Some` and `None`** are in scope in the default (shallow) mode, as `Ok` and `Err` were.
  All four are left out of a file under `@!voltaic::propagate`: a call there is emitted with
  `?`, which Lattice does not model, so `Some held` after `held = lookup ..` would be judged
  `Option<Option<T>>`.
- **A user's tuple constructor** is a scheme: `data Boxed a = Boxed a` gives
  `Boxed : a -> Boxed a`, instantiated afresh at each use (`variant.vlt`'s
  `constructor_schemes`). It is in scope as `Boxed` and as `Boxed::Boxed`; a name two types
  share is in scope only by its path. Record constructors were already typed by
  `record_type`. The same `propagate` rule applies in the shallow mode.
- **`Vec::from ([a, b])` and `vec! \-> a \-> b`** are `Vec<T>`, with every element unified
  with `T` (`collection.vlt`). `Vec::from [a, b]` without the parentheses is an index and
  does not parse, and `vec! [a, b]` is a verbatim macro whose body Lattice never sees, so
  neither is typed.

**A member's written result outranks its body.** Typing `Some` exposed this:
`plain : Option (&Block)` over `Some block`, where `block` is a pattern binder, solved the
body to `Option<Block>` first and made the ascription the contradiction. A receiver member
has no written type for `self`, so the driver fills its whole signature from the judgement,
and voltaic-ast was emitted with `-> Option<Block>`. Match ergonomics are rustc's, so `one`
takes the written result as the judgement of such a member.

`binary_type` moved from `generate.vlt` to `measure.vlt`, beside its one caller, because
`generate.rs` had reached 1,516 lines.

Fixtures: `crates/voltaic-cli/tests/sidecar/option_results.vlt`, and
`tests/run/constructor_results.vlt` and `tests/run/written_borrow_kept.vlt`, which rustc
compiles.

## 15. Requirement types declared in another file (Industrial/voltaic#624, 2026-12-22)

§12 carries on past a conflict between two `data` types **this file declares**, and left a
requirement type from another file or crate at `VLT0168`. This section closes the part of
that which can be closed exactly, and says what is still open.

**What is done.** `import crate::caps::{Clock, Db}` and `mixed n = and_then (load n) tick`,
with `load` needing `Db` and `tick` needing `Clock`, is now solved as §12's fixture is: the
holes take what does unify, the emitter writes `Eff<u32, String, Db>`, and rustc reports
`E0271` at `tick`. The same holds for a type imported from another Voltaic crate of the
workspace (`crates/<name>/vlt/`).

**How.** `keep_spine` is unchanged, and so is its guard: both names must be in
`Declarations::types`. What changed is who may be in that list at the driver's final solve.
`analyse_with` solves once. If a failure is a conflict between two names and one of them is
not declared in this file, `declared_elsewhere` (`resolve.vlt`) looks the name up among the
file's imports, finds the directory the import's head names (this crate's `vlt/` or `src/`
for `crate::`, `super::` and `self::`; `crates/<head>/vlt/` for a workspace crate), and
parses the sources there that mention the name. The name is added, and the store solved a
second time, only when one of those sources declares it with `data` and none declares it
with `type`. A program with no such failure is solved once and reads no file it did not
read before, which is every program that built.

**Why the source, and why `type` refuses it.** §12's argument is that two declared `data`
names can never be one type, so a conflict between them is the program's and never
Lattice's. That is not true of two imported names: `type Conn = Db` in the sibling makes
`Db` and `Conn` one type, the program is valid, and carrying on would bind the call's
result to `Eff<_, _, Db>` and then contradict a correct written `Eff u32 String Conn` with
a false `VLT1004`. A sidecar cannot settle it. It lists the owners of fields and methods,
and a unit type such as `data Db = Db`, which is what a requirement usually is, has neither
and is not in it at all. The source is beside the sidecar, and reading it only on this
failure costs nothing on the path that builds.

**A sibling's `type` (v4.0.0).** A name the sibling declares with `type`
(`tests/cross_file_requirements/aliased.vlt`) is no longer refused. `declared_in` returns
the sibling's aliases of that name, read by `collect` exactly as the file's own are, and
`declared_elsewhere` adds them to the declarations before the second solve. `Conn` then
expands to `Db`, the conflict is gone, and the holes take `Db`. An import that renames
the alias (`import crate::caps::{Conn as C}`) adds nothing and stays `VLT0168`, since the
alias would be read under a name the file does not use.

**A name written by its path (v4.0.0).** `crate::caps::Db` written in a signature with no
`import` (`tests/cross_file_requirements/pathed.vlt`) is read as an import of that path
under that same name: `declared_elsewhere` adds each path-written side of a conflict whose
head is `crate` or a workspace crate to the imports it searches, and the second solve fills
the holes with `crate::caps::Db`. An alias reached by a path adds nothing, for the reason a
renamed import adds nothing.

**A function whose signature is in another file (v4.0.0).** Lattice gave a call to an
imported Voltaic function only its members and fallibility (`upstream`), so `and_then (load
n) load` with both imported (`signed.vlt`) left the holes open. `sibling.vlt.md` now reads
the signature the function's module publishes in its sidecar — `crate::effects::load` is
`effects.vlt.sig`'s `load` row, `kin::effects::load` the one under `crates/kin/vlt/` —
and gives it to Lattice as it gives a Rust dependency's signatures, through
`Declarations::external`, under the name the file imports. A sidecar's one-letter capitals
are its type variables, and the row a callback parameter carries (`(A -> B ! e)`) is
dropped, since a type does not read it. A conflict between two such functions
(`conflicting.vlt`) is then §12's case, and the holes take what does unify.

The walk with those signatures is **a second walk, taken only when the first leaves a
written `_` open** (`wants_siblings`): every program that built is walked once, as before,
so the change touches no generated output that compiled, the compiler's own included. A
filled hole names the sibling's type as the sibling spells it, so the file must import that
type for rustc to find it, as `signed.vlt` imports `Db`. A sibling with no sidecar gives
nothing, and the file stays `VLT0168`; run `voltaic fmt` on the sibling.

**`voltaic sig` (v4.0.0).** `sig`, `sig --emit`, `--json`, `--verify` and `--require` used
to print the first solve, so a function the build filled was listed with its holes. Each
now hands that solve to `voltaic_driver::resettled`, which takes the build's two extra
steps: the types `declared_elsewhere` finds, solved again on a conflict, and the sibling
signatures, walked again when a written `_` is still open. It does not merge the
sibling declarations `upstream` gives the build, since a sidecar renders the members it
holds and would then list every sibling's. A file whose first solve needs neither step is
printed exactly as before, and no committed sidecar of the compiler changed.

**Still `VLT0168`.**

- A type of a Rust dependency read through `sig --import`. This section used to say its
  rustdoc rows name structs and enums apart from aliases; they do not. A dependency's
  sidecar lists a type only through its fields, methods and impls, so a unit struct such as
  `pub struct Db;`, which is what a requirement usually is, has no row at all
  (`tests/rustdoc/probe.imported`). Giving it the rule needs a type row in the imported
  sidecar, which is a change to that format and moves with the interface file (#529);
  Industrial/voltaic#757 tracks it.
- An alias renamed by its import or reached by a path, as above.

**The union of `R`.** Split out of #624 by the owner's ruling on doc 138 Q30
(2026-12-23) into Industrial/voltaic#756: it waits on Industrial/id_effect#216, which is
open, and does not block 4.0.0.

Fixtures: `crates/voltaic-cli/tests/cross_file_requirements/` (`mixed.vlt`, `aliased.vlt`,
`pathed.vlt`, `signed.vlt` and `conflicting.vlt`, with the siblings `caps.vlt` and
`effects.vlt`), run by `cross_file_requirements.rs`.

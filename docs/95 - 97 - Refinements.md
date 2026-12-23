# Plan 97 — Refinements

Plan ID: `refine`
Depends on: 94
Milestone: 15 — *the solver*
Status: `done` 2026-12-07 (Industrial/voltaic#30; §10.6–§10.10); the cold threshold met 2026-12-12 (#247, §10.12); postconditions and `@checked` 2026-12-15 (#155, §10.14); **experimental** since 2026-12-21 (#500, §10.20)

---

## 1. What this plan is

`voltaic-lattice/vlt/refine/`: predicate extraction, the QF_ALIA fragment, a solver
interface and its pin, the timeout-is-a-diagnostic policy, and `tests/refine/`.

```
head (xs [a] where xs.len > 0) = xs.0
get  (xs [a]) (i usize where i < xs.len) = xs.i
```

Checked at every call site at compile time, **erased** at runtime. `head []` does not
compile. No runtime check, no panic branch, no `Option` in the return type.

### 1.1 It is the only row in the generation that adds expressiveness

Every other row deletes tokens for behaviour Rust already has. This one lets a Voltaic
program state something Rust cannot state at all, which is what satisfies doc 86 §2
clause 4 for the generation as a whole rather than construct by construct.

It is also the only row that makes a program smaller by deleting **work** rather than
syntax: a `head` with a refinement has no `Option` to unwrap, so its callers have no
discharge to write.

### 1.2 One feature, not a family

Dependent types, quantified refinements, user function calls in predicates and
const-generic arithmetic are all **declined** (doc 87 §22.1), each with a venue.

The reason is clause 5. Unrestricted refinement checking is undecidable, and the
honest way to ship a decidable fragment is to state it in the specification and refuse
everything outside it — not to ship a solver and hope. Doc 86 §7.3 states the
fragment; this plan implements the refusal.

### 1.3 The fragment

**Quantifier-free linear integer arithmetic with the theory of arrays** — QF_ALIA —
restricted to:

- integer-valued expressions over parameters, their fields, and `.len`
- comparison (`<`, `<=`, `==`, `!=`, `>=`, `>`) and the boolean connectives
- `.len` and indexing of built-in sequences and maps

> **Narrowed 2026-12-07: QF_LIA plus `.len`.** The owner's decision on #30's question 2
> drops indexing (the "A") from generation 2 and routes it to #134; doc 86 §7.3 and
> `docs/COMPILER.md` §6 carry the same note. The solver script declares
> `(set-logic QF_LIA)`.

Nothing else. Specifically **not**: multiplication of two variables, division,
quantifiers, user function calls, recursion, floating point, or anything reached
through a trait method.

A predicate outside the fragment is **`VLT0801`**, naming the offending subterm and
the rule it broke. Not a warning, not a best-effort check — a refusal.

### 1.4 The timeout is an answer

Even inside a decidable fragment a query can be slow. The policy, from doc 88 §4.1:

1. The solver runs **only** on definitions with a refinement in scope. A crate with no
   refinements pays nothing, which is most crates and all of generation 1's corpus
   except the fixtures this row adds.
2. Queries are **cached by predicate hash plus call-site context hash**.
3. A timeout is **`VLT0802`**, naming the predicate and the call site. **It is never a
   pass.** This is the clause-5 commitment: an unanswered query is a diagnostic, not
   an assumption.
4. `--no-refine` skips the stage entirely and is what the fast CI gate uses; the full
   gate runs it.

Point 3 is the one that matters and the one most likely to be eroded under schedule
pressure. A refinement checker that passes on timeout is a refinement checker that
reports success for programs it did not check, which is worse than having none.

---

## 2. Preconditions

- Row 94 `done`. A predicate mentions `.len`, which is a type question, so the
  refinement engine asks the type engine — doc 88 §1.2's reason these are modules.
- A solver must be **vendorable and offline**. The project builds in a devenv shell
  with a pinned toolchain and CI has no network at build time; a solver fetched at
  build time is not admissible.

### 2.1 The solver is a dependency, and `AGENTS.md` has a rule about this

*"No plan implements a library function. Voltaic has crates.io. Emerald spent 112 of
its 203 plans building a standard library."*

So: **the solver is a dependency, not an implementation.** This plan does not write a
decision procedure. What it writes is the *interface* — predicate extraction, the
fragment check, the encoding, the cache, the timeout policy — and it binds that
interface to a pinned external solver.

The requirement on the choice, stated here so `docs/COMPILER.md` can record the pin
with a reason:

| Requirement | Why |
|---|---|
| vendorable, offline, reproducible under Nix | §2 — CI has no build-time network |
| a stable QF_ALIA front end | §1.3 is the fragment; a solver that only speaks a richer logic invites scope creep |
| a hard timeout the caller controls | §1.4 point 3 |
| a license compatible with MIT | the repository is MIT |
| incremental solving, or cheap process startup | the cache in §1.4 point 2 is the fallback if startup dominates |

`docs/COMPILER.md` records the pin. This document states the requirements; it does not
pick, because a pin without a measured startup cost is a guess and the measurement
belongs to leaf 2.

### 2.2 This is the one unbounded stage, and the only one with a thresholds table

Doc 88 §4.2's falsification thresholds exist mostly for this row:

- cold full-workspace solve above **10×** generation 1's transpile time is a design
  failure
- a refinement cache hit rate below **80%** on a warm incremental edit means the
  context hash is too fine

---

## 3. Concrete proof this plan targets

Four programs, and the fourth is the important one:

1. `head` on a known-non-empty literal — compiles.
2. `head []` — **`VLT0803`**, precondition unsatisfied, naming the predicate and the
   call site.
3. `get xs i` inside `if i < xs.len` — compiles, because the branch condition is a
   path constraint the solver has.
4. A predicate with a variable product, `where i * j < xs.len` — **`VLT0801`**,
   outside the fragment, naming `i * j`. This is the one that proves the refusal
   works, and it is more important than the three positive cases: a refinement
   engine that quietly accepts a predicate it cannot decide is the clause-5 failure.

---

## 4. Leaves

### Leaf 1 — extraction and the fragment check

Parse `where` inside a parameter's parentheses, build the predicate, and **check the
fragment before anything else runs**. `VLT0801` on the way in, not after a failed
solve — a fragment violation is a syntactic property and must not depend on solver
behaviour.

### Leaf 2 — the solver interface and the pin

The encoding, the process or library boundary, the timeout, and a **measurement of
startup cost** that decides whether the cache in leaf 3 is sufficient or whether
incremental solving is required. Amends `docs/COMPILER.md` with the pin and the
measurement.

### Leaf 3 — the cache

Predicate hash plus call-site context hash, in `voltaic-driver`'s existing cache. Hit
rate reported by `voltaic-bench`.

### Leaf 4 — path constraints

Proof target 3. A call inside a guarded branch gets the branch condition as a
hypothesis. Without this the feature is nearly useless, because the common shape is
`if xs.len > 0 then head xs`.

### Leaf 5 — erasure

The emitted `.vrs` contains no trace of the predicate: no assertion, no `debug_assert`,
no comment. Asserted by text search over the goldens. A refinement that emitted a
runtime check would be a worse `Option`.

> **One exception, ruled 2026-12-12 (Industrial/voltaic#52), §10.13.** A refined `data`
> whose author names a checking constructor has a runtime check, and it is the author's
> own function: the compiler still inserts nothing, and erasure stays the default for
> every other program.

### Leaf 6 — `tests/refine/` and `VLT08xx` fixtures

The corpus of accepted and rejected predicates, and a UI fixture per code.

---

## 5. Acceptance criteria

1. §3's four programs behave as stated, the fourth included.
2. Erasure asserted: no generated `.vrs` in the corpus contains a check derived from a
   predicate. The gate (`a_refinement_is_erased_from_the_generated_rust`) is an identity of
   the refined and unrefined outputs that ignores exactly the `let _ = &name;` lines the
   emitter writes for a parameter used only in a refinement, so rustc does not warn of an
   unused variable (owner's ruling 2026-12-21, #605).
3. A timeout produces `VLT0802` and **fails the build**. Tested with a deliberately
   slow predicate inside the fragment.
4. A crate with no refinements shows **no measurable solve time** for this stage.
5. Doc 88 §4.2's two thresholds are measured and reported in `benchmarks/REPORT.md`.
   Exceeding either is a design failure to record in §10, not a tuning task to defer.
6. The fuzz target cannot make the stage exceed its timeout without producing
   `VLT0802`.
7. `docs/COMPILER.md` carries the pin, the license, and the startup measurement.

---

## 6. Out of scope

- **Everything in doc 87 §22.1.** Dependent types; quantified refinements (venue: a
  later generation, and only with a measured bounded-instantiation strategy); user
  function calls in predicates; const-generic arithmetic.
- **Refinements on return types.** A predicate on what a function *returns* is a
  postcondition, which needs the solver to reason about the body rather than the call
  site. It is a natural extension and it is not in this generation; venue is a later
  row, after §5.5's thresholds have been measured in real use.
- **Refinements on `data` fields.** Invariants on a type rather than on a parameter.
  Same reason: the obligation moves to every constructor and every mutation, which is
  a larger design than this row.

  > **Narrowed 2026-12-12 (Industrial/voltaic#52), §10.13.** One shape is admitted: a
  > `data` with one unnamed field, refined by `where`, naming its checking constructor.
  > The obligation is on every construction, which the solver proves. Mutation needs
  > no rule of its own, because the predicate is never an invariant of every value of
  > the type: it is a hypothesis only on the check's `Some` / `Ok` branch, and §10.4's
  > walk drops it at anything that may change the binder. Records, several fields and
  > several constructors stay here.

---

## 7. Gate

Standing gate, plus `tests/refine/`, plus the erasure assertion, plus the two
thresholds reported. Per plan 44's standing decision the thresholds are **reported,
not asserted** — a timing in the gate is a flaky gate — except the iteration and
timeout bounds, which are bounds rather than timings and therefore *are* asserted.

---

## 8. Emerald reuse

Negative, and it is the rule in §2.1: Emerald spent 112 of 203 plans on a standard
library. This plan's entire discipline is that the decision procedure is somebody
else's code.

---

## 9. Decision log

| Decision | Why |
|---|---|
| QF_ALIA, stated in the specification | clause 5 requires a stated fragment, not a best effort |
| Fragment check before the solve | a fragment violation is syntactic and must not depend on solver behaviour |
| Timeout is a diagnostic, never a pass | §1.4 point 3; the alternative reports success for unchecked programs |
| Solver is a pinned dependency | `AGENTS.md`: no plan implements a library function |
| Pin chosen in leaf 2, not here | a pin without a measured startup cost is a guess |
| Erasure asserted by text search | a refinement that emitted a check would be a worse `Option` |
| Path constraints in scope | without them the common shape does not work |
| Postconditions and field invariants out of scope | both move the obligation somewhere this row does not reach |

---

## 10. Result

**Done 2026-12-07** (Industrial/voltaic#30), every leaf, with one threshold recorded as a
design finding (§10.9) and one narrowing left to the type engine (§10.10). Leaf 1 shipped
2026-11-14: the predicate representation and the fragment check. 196 tests in the crate.
Clippy clean; gate green at 28 tasks. Leaf 4's engine shipped 2026-12-06 (#164, a child
of #30): the path constraints at a program point, §10.4. The owner's decisions on #30's
five questions (2026-12-07) unblocked the rest: Z3 as an SMT-LIB2 process, the fragment
narrowed to QF_LIA plus `.len`, `08xx` allocated here, the surface staged in corpora the
seed tests do not read, and `MIGRATION.md` §7 corrected.

### 10.1 The representation *is* the fragment, which is stronger than checking it

§1.3 states the admitted fragment and leaf 1 asks for a check that refuses anything
outside it. What shipped makes the refusal **structural**: a `Term` is a `BTreeMap`
from names to integer coefficients plus a constant, so it is a linear combination *by
construction* and a product of two variables cannot be built at all.

`term_of` therefore cannot *silently* accept something it would be unable to decide —
there is nowhere to put it. The refusal depends on the shape of the expression and
never on how a solver behaved, which is what §1.4 asks for in its strongest form: not
"a timeout is a diagnostic" but "the undecidable case has no representation".

Two consequences worth naming:

- **There is no `Not` constructor.** Comparisons are closed under negation
  (`!(a < b)` is `a >= b`), so negation needs no node and the predicate type stays
  exactly the fragment rather than the fragment plus a case that might escape it.
- **`.len` is a reserved variable name**, `len xs`, rather than a function. A
  sequence and its length are two different unknowns, which is what makes
  `i < xs.len` linear instead of a call.

§3's fourth target is the one the plan calls *"more important than the three positive
cases"* and it passes: `i * j` is refused naming `RULE_PRODUCT` and the offending
subterm, before any solve runs.

### 10.2 Leaf 2 is blocked on a measurement, and that is §2.1's own rule

§2.1 is explicit that the solver is a **dependency, not an implementation** —
`AGENTS.md`'s *no plan implements a library function*, applied to the largest possible
instance of the temptation. §4.1 then says the pin is recorded *"together with the
measured startup cost, because a pin without a measurement is a guess"*.

That measurement cannot be made here: CI has no build-time network, the solver must be
vendorable and offline (§2's requirement list), and vendoring one is a toolchain
decision that `docs/COMPILER.md` §6 deliberately leaves to this leaf rather than
pre-empting. So leaf 2 stays outstanding **by its own criterion** rather than for want
of effort, and §6 of `docs/COMPILER.md` already carries the requirement list a
candidate has to satisfy.

What is *not* blocked and is done: everything a solver would be handed. A predicate
reaches it already normalised into a linear form, with its free names enumerated, and
anything the solver could not decide has been refused before it was called.

### 10.3 Leaves outstanding

| Leaf | Status |
|---|---|
| 1 — extraction and the fragment check | `done` |
| 2 — the solver interface and the pin | `done` 2026-12-07 (§10.5): Z3 4.16.0 as a process speaking SMT-LIB2, measured and pinned; §10.2's block was lifted by the owner's decision on #30 |
| 3 — the cache | `done` 2026-12-07 (§10.7): verdicts remembered by the SMT-LIB2 script's hash; hit rate in `voltaic-bench` |
| 4 — path constraints | `done`: engine 2026-12-06 (§10.4), three more sources and the hand-off to the solver 2026-12-07 (§10.6) |
| 5 — erasure | `done` 2026-12-07 (§10.8): asserted as an identity, refined against unrefined, not by text search alone |
| 6 — `tests/refine/` and `VLT08xx` fixtures | `done` 2026-12-07 (§10.8): five accepted programs that run, and a UI fixture per code (`VLT0801`–`VLT0803`). This row said `done as tests/fragment.rs` until #30's triage showed there was no `tests/refine/` and no `08xx` code |

The `where` *spelling* is generation 2 surface and so row 99's, like rows 95's leaf 3,
96's leaves 4–5 and 98's leaves 1, 2, 4, 5. The pattern is now consistent across four
rows: **the engines are ahead of the surface by design**, each measured against
generation 1's own source while that source still states the answers.

### 10.4 Leaf 4: path constraints, and why a missing hypothesis is the safe error

`crates/voltaic-lattice/vlt/hypothesis.vlt.md` exports `hypotheses`, which takes a function
and a byte offset and returns the predicates that hold there, outermost first, and
`admitted`, which reads a condition into the fragment (`read` plus `!`, which negates
through `Comparison` and De Morgan, so there is still no `Not` node). Where they come
from:

| Construct | Into the branch |
|---|---|
| `if c` | `c`, split at `&&` into one hypothesis per conjunct |
| its `else` | the negation of `c`, only when every conjunct is in the fragment |
| a `case` arm's guard | the guard; the arm's pattern binders first drop what was known about those names |
| an earlier `_ \| g` arm that was skipped | the negation of `g`; a refutable arm's guard says nothing, because it may never have run |
| a ladder row or a guarded clause | its guard, and the negation of every row above it |
| a `while` body | the condition, at the top of each iteration |

**A hypothesis is an assumption the solver will not question**, so every rule is
one-sided. A condition outside the fragment contributes nothing — `i * j < n` gives its
branches no hypothesis, while an enclosing `i >= 0` is kept — and `i < n && f k` gives
the then-branch `i < n` and the else-branch nothing, because the negation needs both
halves. The same rule governs change: a hypothesis is dropped by anything before the
point that might rebind or modify a name it mentions — a binding, `:=`, a method call
on it, `&mut` of it, passing it to a call, a loop body that runs again, a lambda body
that may run more than once — and a construct the walk does not know drops all of them.

**Passing a name to a call drops it, and that is deliberately conservative.** Without
types, `f i` cannot be told apart from `f` taking `&mut i`, so `tests/hypotheses/passed_on.vlt`
loses `i < n`. Leaf 2 can narrow this by asking the type engine which arguments are
`Copy` or shared — the facts are already there, the walk just does not consult them
yet. It is the right order: a refinement that fails to discharge is a diagnostic the
user can answer; one discharged by a stale hypothesis is the clause-5 failure.

Not yet a hypothesis, as first shipped: `case n of 0 -> … ; _ -> …` gave the second arm
nothing about `n`, an early `return` gave the statements after it nothing, and a `for`
binder over a range said nothing about its bounds. Each was additive and none was needed
by §3's target 3. Tests: `crates/voltaic-lattice/tests/hypotheses.rs`, nineteen of them
over seventeen fixtures under `tests/hypotheses/`.

**2026-12-07: all three are hypotheses now** (#30). The one-sided rule decides each:

| Construct | Into the program point |
|---|---|
| an arm whose pattern is an integer literal `k` | `s == k` inside it; `s != k` in every later arm, **only when the arm has no guard** (a guarded `0 \| g` may have matched `0` and failed `g`) |
| an arm whose pattern is a range `lo..=hi` | `s >= lo` and `s <= hi` inside it; `s < lo or s > hi` after skipping it, same proviso |
| `if c` with no `else`, whose body ends in `return`, `break` or `continue` | the negation of `c`, for the statements after it in the same block |
| `for i in a..b` (or `a..=b`) | `a <= i` and `i < b` (`i <= b`) at the top of the body, **only when the body assigns neither bound** and neither bound names the binder |

The scrutinee `s` must itself be a fragment term (`term_of`), so `case f x of 0 -> …`
learns nothing. A literal the fragment cannot read as an integer (`'a'`, `0x10`, `true`)
contributes nothing. An `if` with an `else` gives nothing after it even when the
then-branch exits, because the `else` body may have assigned a name in `c`. A bound is
read once before the first iteration, so a body that assigns it — even after the
program point, since an earlier iteration ran that statement — drops the bounds.
Tests: twenty-six over twenty-four fixtures.

### 10.5 Leaf 2: Z3 as a process, and only `unsat` is a proof

§10.2 left the pin to an owner decision and a measurement; #30's question 1 settled the
first (Z3, MIT, a separate process speaking SMT-LIB2, cvc5 the fallback, a missing
solver a diagnostic) and this leaf made the second. `docs/COMPILER.md` §6 has the pin,
the CI sha and the numbers: **9.7 ms of startup in a 10.8 ms query**, so the cache of
leaf 3 is sufficient and incremental solving is not needed.

`crates/voltaic-lattice/vlt/solver.vlt.md` is the whole boundary. `encode` writes one
`declare-const` per name a hypothesis or the goal mentions, `(>= |len xs| 0)` for every
length (a length is never negative, and `head []`'s refutation needs nothing else), each
hypothesis, and **the negated goal**; `Solver::prove` runs it and maps the answer:

| Z3 says | `Verdict` | What the stage does |
|---|---|---|
| `unsat` | `Proved` | the call site is discharged |
| `sat` | `Refuted` | `VLT0803`, the precondition is not established |
| `unknown`, `timeout`, anything else | `Unanswered` | `VLT0802` — never a pass |
| the process cannot start | `Missing` | `VLT0802` — never a pass |

The deadline is the caller's: Z3's `-t` is a per-check soft limit, so the process is
also killed 1,000 ms after it, and that kill is `Unanswered`. Both halves are tested.
`a_solver_that_never_answers_is_killed_at_the_deadline` uses a stand-in that sleeps,
which is deterministic. `a_slow_query_inside_the_fragment_is_unanswered_and_never_proved`
is §5 criterion 3: a four-row market-split instance over thirty 0/1 unknowns, linear
integer arithmetic and nothing else, which Z3 4.16.0 cannot answer in 3 s while the
three-row instance takes 53 ms. Tests: `crates/voltaic-lattice/tests/solver.rs`, eight.

### 10.6 The surface and the stage

**The spelling is `(name where predicate)` in an equation head**, doc 87 §9's form without
the type: generation 2 has no `(name Type)` parameter form, so the type stays on the
signature line (`head : &[i64] -> i64` above `head (xs where xs.len > 0) = xs[0]`). The
parser (`head_patterns`, `crates/voltaic-parser/vlt/pattern.vlt.md`) reads it only where a
parenthesis opens on a name followed by `where`, binds the parameter as a plain name, and
records a `Refinement { param, name, predicate, span }` on the `Clause`. The formatter
prints it back. §10.3's claim that the spelling was row 99's was wrong: row 99's plan never
mentions refinements, and leaf 1 here names the parse.

**Staged, not in `examples/`.** The construct appears only in `tests/refine/` and in
`crates/voltaic-cli/tests/ui/refinement_*.vlt`, corpora the seed tests do not read (doc 103
§1.1's venue), so no seed refresh was needed; the compiler's own `.vlt` does not use it.
The owner's decision on #32/#36 makes a later promotion into `examples/` legal.

**The stage** is `crates/voltaic-driver/vlt/refine.vlt.md`, run by `analyse_with` after
specialisation, so `build`, `check`, `gen` and the directory compile all see it.
`voltaic build --no-refine` skips it. For every top-level function with a refinement it
reads each predicate into the fragment (`VLT0801` names the subterm and the rule, before
any solver runs) and renames each parameter to a positional placeholder, so clauses that
name a parameter differently share one goal. It then walks every item for uses of those
names (a new `Pass::Uses` over the existing visitor):

| Use | What happens |
|---|---|
| a direct call with every argument | each placeholder becomes the argument: a path (`xs`, `&xs`, `p.items`) by name, a list literal's `.len` by its count, an integer expression by its term; anything else a fresh unknown. The hypotheses at the call are §10.4's, and the solver must prove the goal from them |
| a partial call, or the name as a value | `VLT0803`: a refinement that is not checked where it is used would be a pass by omission |
| on a method in an `instance` | `VLT0801`: only top-level functions are refined in generation 2 |

`Proved` discharges the call; `Refuted` is `VLT0803`, naming the predicate as written and the
negation the hypotheses do not rule out; `Unanswered` and `Missing` are `VLT0802`.

The walk learned four things to make §3's targets reachable from ordinary code, each by
the one-sided rule: a function's **own refinements are hypotheses** inside it (they are
proved at its callers); `xs.len ()` is read as `len xs` and **does not count as a
mutation**; **a binding to a list literal** states its length (`ys = [1, 2, 3]` gives
`len ys == 3`); and **only operands evaluated before** the program point are forgotten, in
Rust's left-to-right order (assignment keeps the old forget-everything rule, because its
order depends on the operator). A shared borrow `&xs` passed to a call no longer counts as
modifying `xs`. String interpolation's operands are read rather than clearing everything.

### 10.7 Leaf 3: the cache is keyed by the query, so it cannot be too coarse

A verdict is remembered under the BLAKE3 hash of **the whole SMT-LIB2 script** — the
hypotheses at the call site and the instantiated, negated goal — in `VOLTAIC_REFINE_CACHE`,
else `$XDG_CACHE_HOME/voltaic/refine` or `~/.cache/voltaic/refine`. §1.4's "predicate hash
plus call-site context hash" is that, without a second hash to keep consistent with the
first. Only `unsat` and `sat` are remembered: they are facts about the formula, so they
survive a solver upgrade, while a timeout or a missing solver is asked again every time.
`crates/voltaic-driver/tests/refine_cache.rs` asserts the leaf's gate (a second run asks
the solver nothing), that an unanswered query is never remembered, and §5 criterion 4 (a
program with no refinements asks nothing).

### 10.8 Leaves 5 and 6: erasure as an identity, and the corpus

The emitter never reads `Clause::refinements`, so erasure holds by construction; the test
makes that a checked claim. `crates/voltaic-cli/tests/refine.rs` builds every program in
`tests/refine/` twice, as written and with each `(name where …)` cut back to `name` by the
span the parser recorded, and requires **byte-identical** `.vrs`, then searches it for
`assert`, `panic!`, `unreachable!` and `Option<` as well. Each program also runs and prints
its `.stdout`. The five cover §3's targets 1 and 3, an early exit, a refined caller and a
skipped literal arm; targets 2 and 4 are UI fixtures, with one per code:

| Fixture | Code |
|---|---|
| `refinement_outside_fragment.vlt` (`i * j < xs.len`) | `VLT0801`, naming `i * j` |
| `refinement_unanswered.vlt` (a four-row market split, §10.5) | `VLT0802` |
| `refinement_unproved.vlt` (`head (&empty)`) | `VLT0803` |
| `refinement_as_value.vlt` (`pick = head`) | `VLT0803` |

§5 criterion 6 is `the_refinement_stage_never_outlives_its_deadline` in
`crates/voltaic-fuzz/tests/sweep.rs`: over every corpus file and its mutations, the stage
finishes inside its per-query bound, and a run that spends more than the solver's own limit
has reported `VLT0802`.

### 10.9 The thresholds: the hit rate holds, the cold ratio does not

`cargo run -p voltaic-bench` now reports both of doc 88 §4.2's thresholds over
`tests/refine/` in `benchmarks/REPORT.md`. Measured 2026-12-07, debug build:

| Threshold | Measured | Verdict |
|---|---:|---|
| cache hit rate on a warm incremental edit, ≥ 80% | **83%** (one literal edited, 1 of 6 queries asked again) | holds |
| cold solve ≤ 10× transpile | **78×** (67.5 ms against 0.86 ms, 6 queries) | **fails** |

**The cold ratio is a design failure, recorded as §5 criterion 5 requires.** It is the
process boundary the owner chose (#30, question 1): every query starts Z3, about 10 ms of
which is startup, against a transpile measured in microseconds, so even one process per
build would sit near 12× on a corpus this small. Two things bound its weight: a crate
with no refinements (every one of the compiler's own crates, and every example) asks nothing and pays
nothing, and a warm rebuild runs at 0.4× transpile because every verdict is remembered.
The remedy is batching every query of a build into one Z3 process with `(push)`/`(pop)`,
which keeps the boundary and pays startup once; it was filed as #247 rather than
built here, because it changes the timeout's unit from a query to a batch and that wants
its own measurement. **#247 shipped it, and the cold ratio is now 6× (§10.12).**

### 10.10 What is not yet a hypothesis, and why that is the safe side

**Passing a name to a call still forgot it** until #248 (§10.11), as §10.4 said. `second (xs where xs.len > 1)
= get xs 1 + head xs` is therefore `VLT0803` at `head xs`: `get xs 1` might, as far as the
walk can tell, have changed `xs`. With types it could not — `xs : &[i64]` is a shared
reference — and the narrowing is to ask Lattice which arguments are shared or `Copy`, which
the walk does not yet consult (#248). The same rule makes `for i in 0..xs.len ()` with
`get xs i` in the body unprovable. Both fail closed, with a diagnostic the author can
answer by restructuring; neither can make a wrong program compile.

### 10.11 A name a call cannot change is not forgotten (#248)

§10.10's narrowing shipped, from the **written** types rather than from Lattice's result:
`hypotheses` takes a `FnDecl`, and the parameter types in its signature are already there,
so the walk needs no second input. A parameter stays known across a call that receives it
when three things hold:

- its signature type is a **shared reference** (`&T`, `&'a T`; not `&mut`) or an integer,
  `bool` or `char` — which a callee cannot change: a shared reference cannot be written
  through, and a `Copy` value is passed as a copy;
- its pattern is a plain binding, so it is immutable, and `&mut` of it is rustc's error;
- **nothing in the clause rebinds it** — no binding, `for`, lambda parameter or case arm of
  the same name, and no `:=` to it. The type is the parameter's, so a shadowing binding of
  another type must not inherit it.

Such a name is also kept across a method call on it. The binder of a `for` over a range in
the fragment is kept the same way when its body never rebinds it, because a range of
integers yields integers. Everything else is forgotten as before: an unannotated
parameter, a `&mut`, an owned value, a field path, and any name a construct the walk does
not know might touch. `second` and `for i in 0..xs.len ()` with `get xs i` in the body
(§10.10) are now accepted; `tests/refine/shared_argument.vlt.md` runs both, and
`crates/voltaic-lattice/tests/hypotheses/passed_*.vlt` and `for_range_{passed,rebound}.vlt`
pin each side of the rule.

A parameter with no written type, whose type only Lattice infers, is not consulted yet: it
is still forgotten when passed, which is the safe side.

### 10.12 One Z3 process per build, and the cold threshold now holds (#247)

§10.9's remedy shipped. `voltaic_lattice::Session` holds one Z3 process and sends it
each query between `(push)` and `(pop)`; `(set-logic QF_LIA)` is sent once, when the
process starts. The driver keeps one session for the life of the compiler process and
`refine_in` takes it, so every file of a build, and every query of every file, reaches
the same process. A program with no refinement still starts nothing. The process
boundary the owner chose (#30, question 1) is unchanged: Z3 is still a child process
speaking SMT-LIB2, and nothing of it is linked.

**The timeout is still per query, not per batch.** Each `check-sat` has Z3's own `-t`
and the caller's deadline 1,000 ms beyond it, as before. The verdict is the next line
the process prints. Anything but a clean `sat` or `unsat` (a deadline missed, an
`unknown`, a line that is not a verdict, the process ending) is `VLT0802` for that
query, and the process is killed. The next query starts a fresh one. A hung query
therefore costs its own deadline and nothing else, and a process that printed an
`(error …)` is never trusted to stay in step. `crates/voltaic-lattice/tests/solver.rs`
pins both: `counting.sh` answers `unsat` only to the first query a process sees, so
`Proved, Refuted, Refuted` shows three queries reached one process, and `Proved` after a
hung query shows the next one got a fresh process.

**The cache key is unchanged.** It is still the BLAKE3 hash of the whole script,
`(set-logic QF_LIA)` included (`encode` is `LOGIC` followed by `query`), so every verdict
remembered before #247 is still found.

Measured 2026-12-12 with `cargo run -p voltaic-bench`, debug build, Z3 5.4.1, over the
six programs `tests/refine/` now holds (ten queries; #248 added one program). Both
columns are on the same machine and the same corpus, three runs each. The "before"
column kills the process after every query, which is the old one-process-per-query
behaviour:

| | process per query (before) | one process per build (#247) |
|---|---:|---:|
| cold solve | 72.2–91.4 ms | **8.4–9.0 ms** |
| cold solve / transpile (1.41 ms) | 51–64× | **6×** |
| warm solve | 0.4–0.6× transpile | 0.3× transpile |
| hit rate after the one-literal edit | 80% (2 of 10 asked) | 80% (2 of 10 asked) |

**The cold threshold now holds:** 6× against doc 88 §4.2's 10×. A build pays Z3's startup
once, and each query after the first costs well under a millisecond. The hit-rate
threshold still holds, but only just. It reads 80% rather than §10.9's 83% because #248's
corpus has ten queries and the edit re-asks two of them. The edit is the same; there are
more queries for it to touch.

`cargo run -p voltaic-bench` panics on `examples/` in the emitter on main
("an unresolved `do` reached the emitter"), before it reaches this section. That has
nothing to do with the solver. The figures above were taken with the throughput corpus
pointed at `tests/refine/`, and `benchmarks/REPORT.md`'s Refinements table was updated
from them by hand.

### 10.13 Refinements at the boundary: the one exception to erasure (#52)

The owner's ruling of 2026-12-12 on Industrial/voltaic#52 accepted its triage's five
recommendations. They are this section's design, so they are restated here rather than
cited.

1. **The exception.** Leaf 5's erasure stays the default. A runtime check exists only
   where the author names a **checking constructor**, and #156's generated `new` for a
   ranged `data` is ruled under the same exception. `crates/voltaic-cli/tests/refine.rs`
   keeps passing for every program without such a declaration.
2. **The hook.** A `data` with one unnamed field carries the predicate after `where`,
   about that field as `it.0`, and names its checking constructor with an attribute:

   ```
   @voltaic::refine check = Port::parse
   data Port u16 where it.0 >= 1 && it.0 <= 49151
   ```

   The compiler checks only that `Port::parse` exists in the file and returns
   `Option Port` or `Result Port _`; Lattice assumes the predicate on the `Some` / `Ok`
   branch of a call to it.
3. **The boundary is marked by the author**, at the call to the checking constructor. It
   is not inferred from the `io` row, which would make the lowering depend on effect
   inference and would leave nothing in the source showing where data enters.
4. **The export.** The sidecar line carries the linear form verbatim; JSON Schema is
   produced only for single-variable bounds.
5. **Order.** This lands before #156, which reuses the checking-constructor path and the
   predicate printer (shared later with #58).

**What the predicate does, written once.** `voltaic_lattice::checked_types` reads every
refined `data` into a `Checked` (type, constructor, check, predicate over `it.0`), and
refuses every other shape as `VLT0804` (a refinement with no check, a check with no
refinement, a check that is missing or returns anything but `Option T` / `Result T _`, a
type with more than one field or constructor) or `VLT0801` (a predicate outside the
fragment, or one that mentions anything but `it.0`). The refinement stage then uses it
twice:

| Where | What the stage does |
|---|---|
| every construction `Port e` | a call to a refined function of one parameter whose goal is the predicate with `it.0` replaced by `e`, proved with §10.4's hypotheses at the call. Inside `Port::parse`, the guard `\| n >= 1 && n <= 49151 =` is the hypothesis that proves `Port n`; `Port 0` elsewhere is `VLT0803`, and `Port` passed as a value is `VLT0803` as for any refined function |
| the `Some` / `Ok` branch of a call to `Port::parse` | `hypotheses_checked` adds the predicate with `it.0` replaced by `p.0`, at a ladder row `\| Port::parse s is Some p =` and after a binding `(Some p) = Port::parse s else …`. A refined function such as `listen (port where port.0 >= 1)` is proved there without a second check |

So the check the author writes is proved to establish the predicate, the values inside
the program are proved to satisfy it, and nothing is emitted: `tests/refine/checked_port.vlt.md`
builds to byte-identical Rust with the type's `where` and its attribute cut away, which
`refine.rs` asserts as it does for parameters. Only its search for `Option<` is skipped for
such a program, because the `Option` is the author's.

**The predicate is never an invariant of the type.** A `Port` parameter gets no hypothesis,
and neither does a `Port` built any other way. That is the one-sided rule of §10.4: the
check's branch is the only place the predicate is known to hold of a value, and anything
that may change the binder (`:=` to its field, `&mut`, a method call, passing it on)
drops it. A type-wide invariant would need every value of the type to have come through a
proved construction, which a derive (`Default`), inline Rust or another crate can bypass.
The binder also has no written type, so §10.11's narrowing does not reach it: the first
call it is passed to forgets the predicate, and `checked_port.vlt` makes one refined call
per branch for that reason. Keeping it across calls would need the binder's type from
Lattice, which is the same open step §10.11 names for unannotated parameters.

**The export.** `voltaic_lattice::Predicate`'s `Display` is the printer: the linear form
the solver holds (`it.0 >= 1 and it.0 <= 49151`). The sidecar gains one line kind, after
the requirement lines:

```
Port refines it.0 >= 1 and it.0 <= 49151 by Port::parse
```

It has no ` : ` and its first word has no `.`, so an older reader skips it. `voltaic sig
--json` adds a `refinements` list to a file that has any, each with `type`, `check`,
`predicate`, a `schema` object and an `unmapped` list. `voltaic_lattice::schema_of` maps a
comparison whose difference has a single variable with coefficient ±1 — `it.0` or
`len it.0` — to `minimum`, `exclusiveMinimum`, `maximum`, `exclusiveMaximum`, `const`,
`minLength` or `maxLength`, splits conjunctions, and lists anything else (a disjunction, a
scaled variable, a second name) verbatim as unmapped. #156 and #58 call the same two
functions.

**The fragment is unchanged.** The predicate is read by the same `fragment::read`, the
solver script still declares `(set-logic QF_LIA)`, and the type-level predicate adds no
construct to it.

Tests: `crates/voltaic-lattice/tests/contract.rs` (the reading, the refusals, the granted
hypotheses and the schema, over `tests/contract/`), `tests/refine/checked_port.vlt.md` (runs,
and rejects `0` and `50000` at decode), `crates/voltaic-cli/tests/ui/refinement_construction.vlt.md`
(`VLT0803`), `refinement_check_shape.vlt` and `refinement_unchecked_type.vlt` (`VLT0804`),
`crates/voltaic-cli/tests/sidecar/refined.vlt` and `sig_json/refined.vlt`.

### 10.14 Design by contract: postconditions, and `@checked` (#155)

The owner's rulings on Industrial/voltaic#155 (2026-12-09 on the spelling, 2026-12-12
accepting all six triage recommendations) are this section's design:

1. **`requires` is not a word.** A precondition *is* the refined parameter of §10.6,
   `get xs (i where i < xs.len) = xs[i]`. The ticket adds only the postcondition and the
   policy for a clause the solver cannot prove. The implied-subject spelling of a
   parameter's predicate, `xs where len > 0` (#321 row 11c), is #134's surface and is
   not built here; a precondition is written as §10.6 already reads it.
2. **A postcondition is a refinement on the result type,** naming the result with a
   contextual `result` that is a word only directly after that `where`:

   ```
   withdraw : u64 -> u64 -> u64 where result <= balance
   withdraw balance amount =
     | amount <= balance = balance - amount
     | _                 = balance
   ```

   The signature line's `where` already carried Rust's own predicates verbatim (plan 84);
   a `where` followed by `result` and anything but `:` is a postcondition instead
   (`ensures_clause`, `crates/voltaic-parser/vlt/where_clause.vlt.md`). It is stored as
   `Signature::ensures`, a `Refinement` like a parameter's, and read into the same
   fragment by the same `read`.
3. **No pre-state.** A postcondition may mention `result` and the function's parameters,
   and apply the pure functions §10.15 admits to them, and nothing else (`VLT0801`). Naming a parameter whose written type is `&mut` is
   refused (`VLT0801`), because with no `old` it would have two meanings. So the values a
   postcondition can see never change, and it never needs an `old`.
4. **An unproved clause is an error unless the function is `@checked`.** With `@checked`
   above it, a clause the solver cannot prove becomes an `assert!`: a precondition at
   entry, a postcondition at each result it was not proved for. The function's row gains
   `panic`. This is the second exception to leaf 5's erasure, ruled with #52's (§10.13,
   `docs/DECLINED.md`).
5. **`voltaic sig --semver`:** strengthening a precondition or weakening a postcondition
   is breaking; the opposite changes are not.
6. #52 is not a dependency: `@checked` emits an assertion of its own.

**Proving a postcondition.** `voltaic_driver::assertion` finds every result of each
clause: the tail of the body, followed through `if`/`else`, `case` arms, ladder rows and
unlabelled blocks, and every `return` value (found with the visitor, skipping lambdas,
`async` blocks and nested items, whose `return` is their own). A tail that diverges
(`panic!`, `unreachable!`, `todo!`, `unimplemented!`) has no result. For each result
the goal is the postcondition with `result` replaced by the result's term (the same
`argument` a call site uses: a path by name, a list literal's length, an integer
expression in the fragment, and otherwise an unknown), and each parameter by the
clause's own name for it. The hypotheses are §10.4's at the result, so the clause's own
refinements, the rows and branches above it and the early exits before it all count, and
one more fact: a parameter whose written type is an unsigned integer is at least `0`.

A parameter named in the postcondition must be one §10.11 keeps across the clause (its
written type cannot change and nothing rebinds it); otherwise its value at the result is
not its value on entry, and that result is reported as unproved. A clause that binds the
position with a pattern rather than a name gives it an unknown, which is the safe side.

| Verdict at a result | Without `@checked` | With `@checked` |
|---|---|---|
| `Proved` | nothing | nothing |
| `Refuted` | `VLT0803` at the result | `assert!` at that result |
| `Unanswered`, `Missing` | `VLT0802` at the result | `assert!` at that result |

A call that does not establish a `@checked` function's precondition is not `VLT0803`
either: the function asserts its refinements at entry instead, once, for every caller.
With `--no-refine` nothing is proved, so a `@checked` function asserts everything: every
precondition at entry and the postcondition at every result.

**The lowering.** An asserted result `e` becomes
`{ let __vlt_result = e; assert!(<postcondition>); __vlt_result }` in place, so a
`return e` keeps returning from the function and a tail stays a tail. The postcondition
is the written expression with `result` renamed and a field `.len` read as the method
`.len ()`, so rustc types it like any other expression. An entry check is an `assert!`
before the clause's body; a guarded clause's rows become a ladder after it.
`tests/refine/checked_contract.vlt.md` shows both, and that a result the solver did prove
gets nothing.

**The sidecar** gains one line kind per conjunct, after the refinement lines:

```
withdraw requires amount <= balance
withdraw ensures result <= balance
```

Its first word has no `.` and the line no ` : `, so an older reader skips it. A
conjunction is split, so that `--semver` compares sets of conjuncts: a precondition
whose new conjuncts are a subset of the old is weakened (not breaking), a postcondition
whose old conjuncts are a subset of the new is strengthened (not breaking), and every
other change to either is breaking. The comparison is syntactic on the linear form, so
it can call a change breaking that the solver would show is not; it never calls a
breaking change safe.

**Not done here.** A postcondition is not yet a hypothesis at its callers: after
`x = withdraw b a`, the caller does not know `x <= b`. That needs the call's arguments
substituted into the postcondition at the binding, which is §10.11's open step for names
with no written type; it is the obvious next leaf. (Done by #555: §10.19.) A method in an `instance` cannot
carry a postcondition, as it cannot carry a refinement (`VLT0801`).

Tests: `tests/refine/withdraw.vlt.md` (proved, erased: `refine.rs`'s identity holds with the
`where result …` cut away), `tests/refine/checked_contract.vlt.md` (asserted at one exit and
at one entry, and run), `crates/voltaic-cli/tests/ui/contract_unproved.vlt.md` (`VLT0803`),
`contract_mutable.vlt` (`VLT0801`), `contract_checked_nothing.vlt` (`VLT0804`, a
`@checked` with no contract), `crates/voltaic-cli/tests/sidecar/contracts.vlt`, and
`crates/voltaic-cli/tests/semver/{requires,ensures}_{strengthened,weakened}.vlt`.

### 10.15 Uninterpreted functions: the first theory beyond QF_LIA (#134)

The owner's ruling of 2026-12-12 on Industrial/voltaic#134 accepted its triage's seven
recommendations: admit uninterpreted functions, then measures, then bit-vectors, one PR
each, each with its own `docs/DECLINED.md` amendment and its own admission evidence;
nonlinear arithmetic stays declined with the venue *a measured decidable sub-case*. This
section is the first of the three.

**What is admitted.** A predicate may name a function by its plain name, applied to all of
its arguments, each argument a term of the fragment:

```
capacity : &[i64] -> usize
capacity xs = xs.len () + 4

fill : &[i64] -> usize -> usize
fill xs (n where n <= capacity xs) = capacity xs - n
```

`fragment::term_of` reads `capacity xs` as an `Application` inside the `Term`, beside its
linear weights, and `fragment::read` reads a call standing alone as a condition (`sorted xs`)
as the application compared with `1`, and `!p` as `p`'s negation. A call through a path
(`Foo::f x`), a method other than `.len` and a function passed as a value stay `VLT0801`.

**The function must have an empty row.** The refinement stage, which has the program, keeps
an application only if the function is a top-level function of the same file whose effect
row, as Lattice solved it, is empty, and only if it is applied to as many arguments as its
equations take parameters. Anything else in a parameter's predicate is `VLT0801`
(`RULE_IMPURE`, `RULE_ARITY`), and a hypothesis that names such a function is dropped
rather than assumed. The reason is that an uninterpreted symbol is a mathematical function:
the solver assumes the same arguments give the same answer, which a function that reads
input or a clock does not promise. A refined `data`'s own predicate may not name a function
in this slice.

**How the solver sees it.** Each function is declared once per query,
`(declare-fun |fn capacity| (Int) Int)`, and an application is that symbol applied to its
arguments' terms. Arguments are integers like every other name: a slice is an integer
standing for the slice, which is sound because the encoding never states anything about
that integer except through `len` and the functions applied to it, and any real
counterexample maps into the integers. The solver is told nothing about the body. It knows
congruence and nothing else: `x == y` and `capacity x > 0` give `capacity y > 0`, and
`capacity ys` with `ys` of length two is still unknown, which
`crates/voltaic-cli/tests/ui/refinement_uninterpreted_unproved.vlt.md` pins as `VLT0803`.

**Termination.** The logic is now `(set-logic QF_UFLIA)`, sent once per Z3 process as
before. QF_UF is decided by congruence closure, QF_LIA by the solver's integer procedure,
and both are decidable, quantifier-free and stably infinite, so their Nelson–Oppen
combination is decidable (Nelson and Oppen 1979; Tinelli and Harandi 1996 for the
stably-infinite condition). No quantifier and no recursive definition reaches the solver,
because a function is never unfolded. The timeout is unchanged and still `VLT0802`, never a
pass. Every cached verdict from before is re-asked once, because the logic line is part of
the hashed script.

**Admission evidence (ruling 6).** Counted on `origin/main` before this change: the
compiler's own `.vlt` has no refined parameter at all, and the twelve refinements in
`tests/refine/` name no function, because a call was refused. The theory is therefore
admitted on the ruling and the ticket's motivating properties rather than on corpus demand,
and the count is recorded so the next slice can be measured against it.

Solve time, measured 2026-12-15 with `cargo run -p voltaic-bench`, debug build, Z3 5.4.1,
over the nine programs `tests/refine/` now holds (fifteen queries, one of them naming
`capacity`), three runs:

| | QF_UFLIA (this change) | doc 88 §4.2 threshold |
|---|---:|---|
| cold solve, empty cache | 11.3–17.5 ms | |
| cold solve / transpile (6.5 ms) | **2–3×** | 10× is a design failure |

The worst case for any single query is unchanged by construction: Z3's `-t` limit plus
the caller's grace, after which the query is `VLT0802`. The machine was shared with four
other builds while this was taken, so the spread is load, not the logic.

Tests: `crates/voltaic-lattice/tests/fragment.rs` (the reading and the refusal of a path
call), `tests/solver.rs` (congruence proved, a different argument refuted, the declaration),
`tests/hypotheses.rs` (a call in a condition is now a hypothesis),
`tests/refine/uninterpreted.vlt.md` (proved, erased, runs), and
`crates/voltaic-cli/tests/ui/refinement_uninterpreted_unproved.vlt.md` (`VLT0803`) and
`refinement_impure_function.vlt` (`VLT0801`).

### 10.16 Measures: structural recursion without a quantifier (#134)

The second slice of #134, on rulings 2 and 3. A **measure** is a function the author marks
`@voltaic::measure`:

```
data Stack
  = Empty
  | Push i64 (Box Stack)

@voltaic::measure
depth : &Stack -> i64
depth Empty = 0
depth (Push _ rest) = 1 + depth rest

below : &Stack -> i64
below (s where depth s > 1) =
  | s is Push _ rest = top rest
  | _                = 0
```

**The admission check is syntactic** (`voltaic_lattice::measures`). The function takes one
parameter whose written type is a `data` of the same file, and returns an integer type or
`bool`. It has exactly one equation per constructor. Each equation is a single expression
with no guard and no `where`, and its pattern names each field or writes `_`. The body is a
term of the fragment over the fields the pattern binds, in which the measure may be applied
only to one of those fields, a direct sub-term. A `bool` measure's equations are `true` or
`false`. The refinement stage then requires the measure's effect row to be empty, as for any
function in a predicate (§10.15). Anything else is `VLT0801` naming the rule, as
`crates/voltaic-cli/tests/ui/refinement_measure_not_structural.vlt.md` shows. The mark is
required rather than inferred from shape (ruling 3). Otherwise editing a function could
silently change what a predicate means, and the surface gains no keyword.

**The encoding is Liquid Haskell's, and no quantifier reaches the solver.** `depth` is an
uninterpreted function, as in §10.15. Constructors become terms as well: `term_of` reads
`Push 1 (Box::new Empty)` as the application `Push 1 Empty`, with `Box::new` transparent
because Rust needs the box and the measure does not care. A nullary constructor is a name.
Constructor terms enter a query in four places:

| Where | What is known |
|---|---|
| a binding `s = Push 1 (Box::new Empty)` | `s == Push 1 Empty` |
| a match `\| s is Push _ rest =`, a `case` arm, a refutable binding | `s == Push s.0 rest`, with each `_` field a fresh name under `s` |
| a skipped arm `Empty -> …` | `s != Empty` |
| an argument `top (&(Push 1 (Box::new Empty)))` | the argument's term |

Before each query, the stage instantiates the measure's equation at every constructor term
the query contains (`Measure::instances`), plus every nullary equation once the query names
the measure. The query for `top rest` inside `below` therefore holds `depth s > 1`,
`s == Push s.0 rest` and `depth (Push s.0 rest) == depth rest + 1`. By congruence that gives
`depth rest > 0`, with no unfolding beyond the terms already present.

**Termination.** Each instance is one ground equation per constructor subterm of a finite
query, and an instance introduces no new constructor term, because its right-hand side
applies the measure only to fields. Instantiation therefore ends after one pass. The query
stays quantifier-free QF_UFLIA, decidable as §10.15 argues. Structural recursion is what
makes the equations true of the Rust function. A recursion on anything but a field could
describe a function that does not terminate, and the check refuses it.

**What it does not do.** A measure is not known to be non-negative: `depth` is never
negative, but proving that needs induction, which is a quantifier. A constructor of `Option`
or `Result` (`Some`, `None`, `Ok`, `Err`) is not given this treatment, because a measure must
be over a `data` of the same file, and those already carry the checking-constructor
hypotheses of §10.13. Distinct constructors are not known to differ, so `s == Empty` and
`s == Push x r` together are not a contradiction. Nothing has needed that yet.

**Admission evidence (ruling 6).** As for §10.15: the compiler's `.vlt` has no refined
parameter, and before this slice nothing in `tests/refine/` could name a measure. The new
program `tests/refine/measured.vlt.md` is the corpus's first.

Solve time, measured 2026-12-15 with `cargo run -p voltaic-bench`, debug build, Z3 5.4.1,
over the ten programs of `tests/refine/` (eighteen queries, three of them with measure
instances), seven runs on a machine whose load average stood between 25 and 32:

| | measures (this change) | doc 88 §4.2 threshold |
|---|---:|---|
| cold solve, empty cache, six of seven runs | 17.7–61.6 ms | |
| cold solve / transpile (7.8–8.1 ms), six of seven runs | **2–8×** | 10× is a design failure |
| the seventh run | 331.7 ms, 41× | |

The seventh run is recorded rather than dropped. It is the same eighteen queries that the
others answered in under 62 ms. Under that load, one Z3 start or one scheduling stall
outweighs every query. It is a reason to repeat the measurement on a quiet machine before
the bit-vector slice adds a second logic. It is not a cost of the instances: each instance
is one ground equation, and the median run is within a few milliseconds of §10.15's.

### 10.17 Bit-vectors: a second logic, one per query (#134)

The third slice of #134, on ruling 4. Over the integers `x + 1 > x` always holds. Over a
`u8` it fails at 255, and Rust's `wrapping_add` and bit operations are defined on the
machine word. A predicate that says something about the word is now solved over the word:

```
bump : u8 -> u8
bump (x where x.wrapping_add 1 > x) = x + 1

next : u8 -> u8
next x =
  | x < 255 = bump x
  | _       = x
```

**What reads as a bit-vector predicate.** `fragment::read` reads a comparison as a
`Predicate::Bitwise` when either side contains `&`, `|`, `^`, `<<`, `>>` or a
`wrapping_add`, `wrapping_sub` or `wrapping_mul` call. `Bits` is the term: a name, a literal
(written in any radix), or one of those operations. When a predicate holds such a
comparison, every comparison in it is read over bit-vectors (`x < 255` beside `(x & 1) == 0`
is `bvult`). Anything that cannot be read that way is `VLT0801` (`RULE_MIXED`), as
`crates/voltaic-cli/tests/ui/refinement_bits_mixed.vlt.md` shows: integer `+`, `.len`, or a
function. Integer `+` is not the same operation as `wrapping_add`, and the solver is slow
and incomplete on a mix through `bv2nat`. That is why the ruling makes a mix a diagnostic
in v1.

**The width is the parameters'.** The refinement stage reads the width and signedness from
the written types of the parameters the predicate mentions: `u8` is 8 bits unsigned, `i32`
is 32 bits signed, and `usize`/`isize` are taken as 64 bits. They must agree, and every
literal must fit, or the predicate is `VLT0801` (`RULE_WIDTH`). A field path has no width the
stage can read, so a bit-vector predicate over one is refused for the same reason. A refined
`data`'s own predicate may not use a bit operation yet.

**One logic per query.** A bit-vector goal is encoded by `solver::query_bits` and sent to a
second Z3 process, opened with `(set-logic QF_BV)` and kept for the build like the first. The
cache key includes the logic line, so the two never share a verdict. The query keeps only
the hypotheses whose names all appear in the goal: they are the goal's own arguments, so Rust
has already made them the same type. Bit-vector hypotheses are kept as they are. An integer
hypothesis is kept only when it is a plain comparison of names and literals that fit, such
as the guard `x < 255`. An integer query, in turn, never sees a bit-vector hypothesis. Each
logic sees only facts it can state exactly, and dropping a fact is always the safe side.

**Termination.** QF_BV is decidable: a fixed-width formula is a finite propositional one,
which Z3 bit-blasts. Wide multiplication can still be expensive, so the timeout stays the
guard. A query that does not answer is `VLT0802`, never a pass.

**What it does not do.** Shifts follow the solver's semantics (`bvshl` and `bvlshr`
saturate to zero). Rust panics in a debug build on a shift at or past the width, and a
predicate is never executed. Signed shift right is `bvashr`. Integer `+`, `-` and `*` are
not read as their wrapping forms, even in a bit-vector predicate. They are refused, because
on overflow they panic rather than wrap.

**Admission evidence (ruling 6).** The compiler's `.vlt` has no refined parameter, and before
this slice nothing in `tests/refine/` could state a bit-level property: the only route was
refused. `tests/refine/bitwise.vlt.md` is the first program that does. It covers two nibbles
packed into a byte, and an increment proved not to wrap. Its refuted twin is
`crates/voltaic-cli/tests/ui/refinement_bits_unproved.vlt.md`.

Solve time, measured 2026-12-15 with `cargo run -p voltaic-bench`, debug build, Z3 5.4.1,
over the eleven programs of `tests/refine/`, five runs with a load average near 20. There
were twenty-one queries, three of them bit-vector queries that start the second process:

| | bit-vectors (this change) | doc 88 §4.2 threshold |
|---|---:|---|
| cold solve, empty cache | 29.5–55.5 ms | |
| cold solve / transpile (8.8–12.0 ms) | **3–6×** | 10× is a design failure |

The second Z3 start is most of the increase over §10.16, and a build with no bit-level
predicate never pays it.

### 10.18 The implied subject: `xs where len > 0` (#554)

The owner's ruling of 2026-12-09 on #321 (row 11c, recorded on #134 and #155) chose this
spelling for a refined parameter: *"inside a parameter's `where`, bare names resolve
against the parameter first."* §10.6's spelling, which names the parameter, keeps parsing.

```
head : &[i64] -> i64
head (xs where len > 0) = xs[0]
```

**The rule is lexical, because the parser has no types.** A name inside the predicate is a
member of the refined parameter when all of these hold:

- it is written bare (`Expr::Ident`), in an operand position: under an operator, a
  parenthesis, an index, a field or method receiver, or as an argument;
- it starts with a lower-case letter and is not `self`, so a constant (`MAX`) and a
  constructor keep their meaning;
- it is not bound by any pattern of the same equation, so the parameter itself (`i` in
  `(i where i < xs.len)`) and every other parameter keep theirs;
- it is not the function of an application, so `capacity xs` and a measure `depth s` are
  still calls.

Such a name `m` becomes the field `subject.m`, with the bare name's span on both nodes.
That is the "first" of the ruling: a name that could be a member is one, ahead of any
top-level binding of the same name. A function the author means to name bare has to be
applied, which a predicate does anyway, since §10.15 admits only full applications.

**Where it happens.** `head_patterns` (`crates/voltaic-parser/vlt/pattern.vlt.md`) rewrites
each refinement once the whole head is read, through `voltaic_ast::imply_subject`
(`crates/voltaic-ast/vlt/subject.vlt.md`). Every later stage (the fragment reader, the
hypotheses, the `@checked` assertion, the sidecar, the Lean model's refusal) sees only the
spelled-out tree, so none of them changed. `crates/voltaic-parser/tests/implied_subject.rs`
asserts that the two spellings parse to the same predicates, spans aside.

**The formatter prints the implied form.** `elide_subject`, the same walk in the other
direction, turns `subject.m` back into `m` under the same four conditions, so the printed
text re-parses to the same tree (`crates/voltaic-fmt/tests/fmt/rewrites/implied_subject.vlt`
and its canonical form). `voltaic migrate` formats what it rewrites, so it moves the old
spelling to the new with no rule of its own, and its gate holds trivially: a refinement is
erased, so the generated Rust cannot change.

**What it does not cover, and why.**

- **A `data`'s refinement** keeps `it.0`. Its one field is unnamed, the only member name
  there is `0`, and a bare `0` is an integer literal: in the issue's `data Port u16 where
  1 <= 0 <= 49151`, the parser cannot tell the field from the number. Implying the subject
  there needs a named field, or a ruling that a bare `0` in that position is the field.
- **A postcondition** keeps `result`. The word opens its clause (`ensures_clause` looks for
  `where result`), which is how a signature's `where` tells a postcondition from Rust's own
  predicates. A bare name inside a postcondition already means a parameter.
- **Lambdas, blocks and other expressions** in a predicate are not entered. They are outside
  the fragment anyway (`VLT0801`), and the refusal names them as written.

Tests: `tests/refine/implied_subject.vlt.md` (both spellings, proved, erased, run),
`crates/voltaic-cli/tests/ui/refinement_implied_unproved.vlt.md` (`VLT0803` for the implied
form, whose message names `len xs`), the parser and formatter tests above, and the
tree-sitter corpus case `tree-sitter-voltaic/test/corpus/refinement.txt`. The grammar had
no rule for a refined parameter at all before this: `tests/refine/` is not part of the
examples sweep, so the `ERROR` node was never reported. `refined_parameter` covers both
spellings, since they differ only inside the predicate.

**The compiler's own `.vlt` does not use the spelling**, and has no refined parameter at all
(§10.15), so no seed refresh is needed.

### 10.19 A caller learns a postcondition (#555)

§10.14 left this open: after `x = withdraw b a`, the caller did not know `x <= b`. It does
now.

```
withdraw : u64 -> u64 -> u64 where result <= balance
...

rest : u64 -> u64 -> u64
rest total cost =
  left = withdraw total cost
  spend total left
```

**Where a postcondition becomes a hypothesis.** §10.4's walk already records what a binding
states (`after_binding`: a list literal's length, a constructor term). A binding
`x = f a₁ … aₙ` whose value is a direct call, with every argument written, to a function
with a postcondition now adds that postcondition, with `result` replaced by `x` and each
parameter it names by that position's argument (`Ensured::at_call`,
`crates/voltaic-lattice/vlt/promise.vlt.md`). `len result` and `len p` follow, so a predicate
about a length carries over too.

**Only what the solver can model is added.** The substitution must be total, or nothing is
added:

- every argument the postcondition names must be a name (a path, with `&` and parentheses
  looked through) or an integer literal. `withdraw (total + 1) cost` teaches nothing
  (`crates/voltaic-cli/tests/ui/contract_caller_unmodelled.vlt.md`);
- every name in the postcondition must be `result`, a parameter or the length of one. A
  field of a parameter (`p.0`) is not substituted, so it is not added;
- the binder may not appear among the arguments: `x = withdraw x a` would turn
  `result <= balance` into `x <= x`, which is about two different values of `x`;
- a call whose argument count differs from the function's arity is not a call to it.

Dropping a fact is always the safe side (§10.4), and each rule above drops one rather than
guessing. The fact then lives like any other hypothesis: a later statement that rebinds or
may change `x` or an argument forgets it, by §10.11's rules. So does passing a local with no
written type to a call, which is §10.11's open step and the reason a chain
`once = withdraw b a`, `again = withdraw once a` does not yet prove `again <= b`.

**Why it is sound.** A postcondition is either proved at every result of its function, or the
function is `@checked` and asserts it at the result (§10.14), or the build fails. In every
build that succeeds the function's results satisfy it, so a caller may assume it. A
recursive call's own postcondition is assumed while proving it, which is partial
correctness: a function that never returns has no result to break the promise.

**The function's own postcondition** is proved with the same hypotheses (`prove_exits` now
takes the program's postconditions), so `capped amount = left` after
`left = withdraw 100 amount` proves `result <= 100` (`tests/refine/caller_learns.vlt.md`).

**Cross-file.** A function in another file publishes its postcondition as
`withdraw ensures result <= balance` lines in its `.vlt.sig` (§10.14). The driver reads the
sidecars an `import` reaches, the same set `upstream_requirements` reads
(`crate::resolve::upstream_ensures`), and keeps a postcondition only for a function the file
imports by name, without an alias, and that no local function shadows. The judgement line's
binder list (`@ balance shared, amount shared`) gives the parameters' positions.
`read_linear` reads each conjunct back from the linear form `Predicate`'s `Display` writes:
sums of `k*name`, `len name` and integers on either side of one comparison. A conjunct in any
other form (an application, a bit-vector comparison) is skipped. A name two sidecars both
publish is dropped. `crates/voltaic-cli/tests/cross_file_contract.rs` builds a caller with
and without the callee's sidecar.

**Erasure is unchanged.** A hypothesis reaches only the solver. `refine.rs`'s identity holds
for `tests/refine/caller_learns.vlt.md`, so the generated Rust is byte-identical with every
refinement and postcondition cut away.

Tests: `crates/voltaic-lattice/tests/ensured.rs` (the positions, the substitution, the
refusal of a compound argument, `read_linear` against `Display`, the sidecar reading),
`tests/refine/caller_learns.vlt.md`, `crates/voltaic-cli/tests/ui/contract_caller_unmodelled.vlt.md`
and `crates/voltaic-cli/tests/cross_file_contract.rs`.

### 10.20 Experimental since 2026-12-21 (#500)

The owner's ruling on Industrial/voltaic#500 marks every refinement feature in this
document experimental in 3.0.0. `docs/134 - The Invisible Solver.md` has the test that led
to it and §6 there says what experimental means.

The fact behind it that belonged here: **the encoding was over unbounded integers.** A
term was a linear combination with no upper bound on any variable, so `i + 1 < xs.len`
proved `i < xs.len` even where `i + 1` wraps. Doc 134 §3.2 lists the three cases and the
rules a sound encoding needs. §10.21 is the correction.

§1.1's claim that a refined `head` *"has no `Option` to unwrap"* stands.

### 10.21 The encoding is sound for Rust's integers (#612)

Industrial/voltaic#612 closed the gap §10.20 records. The solver is still asked in linear
integer arithmetic, and three things were added to what it is told. Doc 134 §7 has the
full account, the measured cost and what is still not covered.

- **A predicate is a statement about integers.** `(xs where i + 1 < xs.len)` means what
  the integers say. A caller proves it as such, and the function's body assumes it as
  such.
- **An expression Rust evaluates means that only where it did not overflow.** A guard, a
  loop bound, a `case` subject, an argument and a result are computed in a fixed-width
  type. Each `+`, `-`, `*` and negation in one is recorded with its type. In a hypothesis
  the record is a premise: `| i + 1 < xs.len () =` gives `i + 1 < xs.len` only where
  `i + 1` fits `usize`. In a goal it is a conjunct: `get xs $ i - 1` must prove that
  `i - 1` fits `usize` as well as that it is below `xs.len`.
- **A typed name is within its type.** A parameter with a written integer type that its
  clause never rebinds is bounded by that type, and a `.len` by `usize::MAX`.
  `usize::MAX` is a symbol, so a proof holds at every pointer width.

The type of an operation comes from a parameter in it, from `.len`, from the callee's
parameter for an argument, or from the function's result type for a result. With none of
those the operation has no range and is never assumed to fit. `VLT0803` then says
*"whose integer type is not written"*.

`@checked` is the one place a predicate is not simply a fact inside its function. A
clause it could not prove is asserted by Rust at run time, so inside a `@checked`
function its own refinement holds only where the refinement's arithmetic fits.

`crates/voltaic-cli/tests/refine_overflow.rs` asserted the three cases were accepted. It
now asserts they are refused, that the same calls under a guard which rules the overflow
out are proved, and the two rules above about `@checked` and unwritten types. Every
program in `tests/refine/` is proved as before.

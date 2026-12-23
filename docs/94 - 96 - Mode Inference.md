# Plan 96 — Mode Inference

Plan ID: `modes`
Depends on: 94, 95
Milestone: 15 — *the solver*
Status: `done` 2026-12-07 — every leaf built or, by owner decision 1 on Industrial/voltaic#29, assigned to row 99 wave 8 (§10.11)
Note (2026-12-09): #289 wave 8 finished the assigned leaf: inferred non-receiver borrows are built (#342, #346) and the `&` operator is kept for signed callees by decision (#344).
Note (2026-12-22): Voltaic 3.0 closes what #289 left pending here. Inferred non-receiver borrows (#342, #346) are shipped and the expression-level `&` stays for signed callees by decision (#344, `docs/DECLINED.md`). Nothing in this plan is pending on #289.

---

## 1. What this plan is

`voltaic-lattice/vlt/mode/`: a three-element chain, use-site constraints, a
least-fixed-point solve, lifetime emission where elision fails, `@` ascription, and
`VLT0601`.

**This is the row that earns the generation.** Doc 86 §1.1's finding is that
generation 1 saves 1.002× of the characters of its own output, and the characters it
cannot delete are types and ownership. Rows 94 and 95 delete the types. This row
deletes the ownership, and ownership is the larger half.

### 1.1 The chain

```
shared  ⊑  unique  ⊑  owned
  &T        &mut T       T
```

Three elements. Each binding gets a mode variable; uses impose lower bounds:

| Use | Lower bound |
|---|---|
| read a field, call a `shared` method, pass to a `shared` parameter | `shared` |
| write a field, call a `unique` method, `+=`, `:=` | `unique` |
| return past the frame, store in a longer-lived structure, move into a closure that escapes | `owned` |

The solve assigns the **least** mode satisfying every bound, which terminates in at
most two iterations per binding because the chain has three elements. That is this
row's clause-5 argument, and like row 95's it is a counting argument.

### 1.2 What is deleted

`&`, `&mut`, every lifetime, `.clone()`, `Box::new`, `Rc::new`, `.as_ref`,
`.to_owned`, `.borrow`. None appears in `.vlt` source. **All** appear in the emitted
`.vrs`, in full (doc 86 §6.6).

Generation 1, from `crates/voltaic-lexer/sdx/cursor.sdx`:

```
peek : &self -> Option<char>
peek self = self.src |> .get (self.pos .. .len self.src) |> .unwrap_or "" |> .chars |> .next
```

Generation 2:

```
pub peek self = self.src.get(self.pos .. self.src.len).unwrap_or("").chars.next
```

Two lines to one, and the `&` in `&self` is gone because the body only reads.

### 1.3 Lattice does not infer lifetimes

Doc 86 §6.3 is the rule and it is a deliberate narrowing of this row's scope.

The emitter writes **elided** lifetimes and lets Rust's own elision rules resolve
them, because those rules are already complete for the shapes the emitter produces: a
function whose parameters and return are all borrows from `self` elides. Where elision
fails — a function returning a borrow from an unrelated parameter — the emitter
introduces `'__vlt_a`, `'__vlt_b`, … in parameter order.

The reason not to infer lifetimes is that rustc's borrow checker is the authority
(doc 86 §2, first corollary) and a second lifetime analysis would be the thing the
charter reversal explicitly did *not* license. Row 92 §1.4: Lattice decides what to
write down; it does not decide whether a program is well-borrowed.

### 1.4 No silent clone, and this is the non-negotiable one

If no mode assignment satisfies every bound, the answer is **`VLT0601`**, naming the
conflicting uses and the modes each demands. It is never a `.clone()`.

Doc 01 §25.1 declines implicit cloning *non-negotiably*, and doc 86 §6.5 keeps it.
The reversal in row 92 is about clause 1 and clause 1 only; a solver that silently
allocated to make a program type-check would be a different and much worse language.

A clone is spelled, because it is a decision about cost:

```
b = a@clone
```

`@clone` is the only allocating mode and the only one an author writes in ordinary
code. `@owned`, `@shared`, `@unique` exist for pinning and are checked like any other
ascription.

### 1.5 The zero-cost gate is the real test of quality

`crates/voltaic-bench/tests/zero_cost.rs` asserts that generated and hand-written Rust
produce **identical optimised LLVM IR**. For every row before this one it is a
regression check. For this row it is the *only* automatic check that the inference is
not merely correct but **good**: a mode solve that picks `owned` where `shared` would
do compiles fine, runs fine, and fails this gate.

That makes `benchmarks/pairs/` — ten programs with hand-written Rust counterparts —
this row's primary corpus, ahead of `tests/solve/`.

---

## 2. Preconditions

- Row 94 `done`: store, driver, provenance.
- Row 95 `done`, because **a discharge creates mode constraints**. `e else x -> body`
  binds the error, and whether that binding is `shared` or `owned` depends on what
  `body` does with it. The row engine must have run before the mode engine can see
  that bound.
- `benchmarks/pairs/*.vlt` renamed by row 93 and still green under generation 1, so a
  failure in this row is attributable.

---

## 3. Concrete proof this plan targets

`crates/voltaic-lexer/vlt/cursor.vlt.md` with every `&self`, `&mut self` and `&'a str`
deleted from the source, generating a `.vrs` whose borrows are **byte-identical** to
generation 1's `cursor.xrs`.

Twelve members, each hand-annotated in generation 1, four of them `&mut self` and
eight `&self`. The file is the answer key, and it is a good one precisely because its
mode choices are not uniform: `bump`, `eat`, `eat_while` and `eat_spaces` mutate;
`peek`, `pos`, `is_eof`, `starts_with`, `rest`, `slice`, `mark` do not; `reset_to`
mutates through `:=`.

---

## 4. Leaves

### Leaf 1 — the chain and the constraint kinds

The three elements, the ⊑ relation, the table in §1.1 as constraint generators, and
the iteration bound asserted in row 94's driver.

### Leaf 2 — the solve

Least fixed point over the crate's call graph. A parameter's mode is a function of
every call site *and* every use in the body, which is what makes this a whole-crate
solve and what forces doc 88 §3's incrementality design.

### Leaf 3 — escape analysis

The `owned` lower bound. A value returned past its frame, stored in a longer-lived
structure, or captured by a closure that outlives the frame. This leaf is where the
row is most likely to be *conservative* — an over-approximation here costs an
unnecessary `owned`, which the zero-cost gate catches rather than the compiler.

### Leaf 4 — lifetime emission

Elision, and `'__vlt_a` where elision fails (§1.3). Includes the case generation 1
documented in `cursor.sdx`: `new : &'a str -> Self` and `rest : &self -> &'a str`,
where the returned borrow comes from a field rather than from `self`.

### Leaf 5 — `@` ascription and `VLT0601`

The four modes as ascriptions, and the conflict diagnostic. `VLT0601` must name both
sides with their provenance, which is row 94 §1.3's chain being used in anger for the
first time.

### Leaf 6 — `mut ρ` in the row

Regions. `mut ρ` names the root binding mutated, so two `mut` effects over distinct
regions are known not to alias (doc 86 §6.4). This is what lets a function mutate two
parameters without the author writing `&mut` twice, and it is the one place the mode
engine writes *into* the effect row rather than reading from it.

### Leaf 7 — corpora

`benchmarks/pairs/` as the primary gate (§1.5), `tests/solve/` mode expectations, and
`VLT06xx` UI fixtures.

---

## 5. Acceptance criteria

1. `cursor.vlt` with no mode annotations generates borrows byte-identical to
   generation 1's `cursor.xrs`. Any difference is recorded in §10 with the reason.
2. `benchmarks/pairs/` — all ten — pass the zero-cost gate with modes inferred.
3. The iteration bound is asserted and holds on the fuzz target.
4. **No `.clone()` is ever emitted that the source did not ask for.** Asserted by
   searching every generated `.vrs` in the corpus for `clone` and requiring a
   corresponding `@clone` in the source. This is the mechanical form of doc 01 §25.1
   and it is the criterion this row would be most tempting to quietly relax.
5. `VLT0601` names both conflicting uses with spans.
6. Elision covers every corpus program; each `'__vlt_` the emitter introduces is
   justified in §10 by the shape that forced it.

---

## 6. Out of scope

- **Lifetime inference.** §1.3.
- **Cross-crate mode inference.** A `pub` definition's modes are published in its
  sidecar (row 100) and a downstream crate reads them, exactly as Rust reads a
  signature. Inferring across a crate boundary would make a crate's API depend on its
  dependents, which is the wrong direction.
- **Interior mutability.** `Cell`, `RefCell`, `Mutex` are ordinary types from `std`
  and the mode engine treats them as it treats any other: their methods are `shared`.
  No special handling, and none needed.
- **Reordering anything.** Lattice does not reorder; `mut ρ` records non-aliasing, it
  does not license a permutation.

---

## 7. Gate

Standing gate, plus the zero-cost gate over `benchmarks/pairs/`, plus §5.4's no-clone
assertion, plus the bound.

---

## 8. Emerald reuse

None. Emerald had no ownership story to reuse — it ran on a garbage collector, which
is the whole reason this project targets Rust instead.

---

## 9. Decision log

| Decision | Why |
|---|---|
| Three-element chain | `&`, `&mut`, by-value are the three Rust forms; a fourth element would not map to anything |
| Least fixed point, not greatest | the least mode is the cheapest that works, which is what a competent Rust author writes |
| Do not infer lifetimes | rustc's borrow checker is the authority; a second analysis is not what row 92 licensed |
| `VLT0601` rather than an inserted clone | doc 01 §25.1 is non-negotiable and the reversal did not touch it |
| `@clone` is spelled | a clone is a cost decision and belongs to the author |
| Zero-cost gate as the quality test | the only automatic check that distinguishes *correct* inference from *good* inference |
| `cursor.vlt` as the proof target | twelve members, non-uniform modes, hand-annotated — a real answer key |
| Depend on row 95 | a discharge creates mode constraints; the dependency is real, not scheduling |

---

## 10. Result

Done 2026-12-07; §10.11 is the closing table. Leaves 1–3 shipped 2026-11-14: the chain, use-site constraints, the
solve, and the call-graph fixed point. 154 tests in the crate. Clippy clean; gate green
at 28 tasks.

### 10.1 Criterion 1 is met: all fourteen receivers agree

§3's proof target is `crates/voltaic-lexer/vlt/cursor.vlt.md` — twelve members plus two
constructors, every receiver hand-annotated, four `&mut self` and eight `&self`. With
every annotation deleted from consideration, inference produces:

```
pos         : self shared     is_eof   : self shared
peek        : self shared     peek_at  : self shared
starts_with : self shared     rest     : self shared
bump        : self unique     eat      : self unique
eat_while   : self unique     eat_spaces : self unique
slice       : self shared     reset_to : self unique
mark        : self shared     new      : src shared
```

**Fourteen of fourteen.** The target was chosen because its annotations are *not
uniform*: a pass returning `shared` everywhere scores eight, and `unique` everywhere
scores four, so neither looks plausible.
`the_answer_key_is_mixed_rather_than_all_one_mode` asserts the mixture, so if
`cursor.vlt` ever becomes uniform the main test stops being evidence and says so.

### 10.2 Getting there took four bugs, and each was a different kind

Worth recording separately because they are not variations of one mistake.

**A receiver's name is not its binder.** The parser calls the parameter `&mut self`;
the body refers to `self`. `mode_of` looked up the parameter's name verbatim, found no
demands, and returned the least mode — so **every** receiver inferred `shared`,
including the four the author wrote `&mut self`. `binder_of` strips the sigil.

**A field read in tail position is not an escape.** The first escape analysis
propagated "this expression's value escapes" through a field access, so
`pos self = self.pos` wanted `owned` for a receiver that is only read. A field read
borrows the root; it does not move it.

**A block's last statement is not a tail position unless the block's value is.** The
walker computed `tail = escaping || index == n`, which marks the final statement of
*every* block — including a loop body, whose value is `()`. It is `&&`, and a clause
body starts with `escaping = true` because a function body's value *is* the return
value. With `||` in place, `eat` inferred `owned`.

**Neither walker recursed into a loop or a `case` body.** `eat`, `eat_spaces` and
`eat_while` all mutate only *inside* a `for` or `while`, by calling `.bump self` —
invisible to a walker whose catch-all arm swallowed `While`, `For`, `Loop`, `Case`,
`Lambda` and `Guard`. This is the one that would have been hardest to find by reading,
and it was found by the corpus disagreeing on exactly the three members that loop.

### 10.3 A receiver's mode needs the call graph, which is doc 88 §3's claim made real

`eat` is `&mut self` **only** because it calls `.bump self`, and `bump` is `&mut
self`. Nothing in `eat`'s own body mutates anything. So a receiver's mode is a fixed
point over the call graph, not a property of one definition — which is exactly why doc
88 §3 says mode inference forces a whole-crate solve and why the per-file driver has a
`raise_receivers` loop.

The loop is bounded at four rounds for the reason doc 86 §6.1 gives: the chain has
three elements, so a mode can rise at most twice, and a fourth round can only confirm.

**That bound was wrong, and §10.6 replaces it.** The lattice's height bounds how often
*one* receiver can rise, not how many rounds the loop needs to carry a rise down a
chain of callers.

### 10.4 The oracle is sharp for receivers and blunt for everything else

Four parameters disagree, and **inference is not wrong about any of them**:
`peek_at`'s `n`, `slice`'s `span`, `reset_to`'s `at` and `eat_while`'s `pred` are
written by value, so the written mode is `owned`, while inference says `shared`
because the body only reads them.

Both are correct. `usize` and `Span` are `Copy`, so the author's choice between `Span`
and `&Span` was *free*, and `shared` is the least mode the uses permit — which is what
doc 86 §6.1 asks the solve to find. Telling "the author had a free choice" from "the
author's choice was forced" needs to know whether a type is `Copy`, which needs a
declaration environment: **the same thing `Member` is waiting on in row 98.**

So the corpus asserts receivers, where the body forces a single right answer, and
`a_by_value_copy_parameter_may_legitimately_infer_shared` fixes the divergence in
place with its direction asserted — inference can only ever be *cheaper* than the
author, never stricter. That direction is the safety property worth having: a mode too
low is caught by rustc's borrow checker, a mode too high is a silent pessimisation.

### 10.5 Leaves outstanding

| Leaf | Status |
|---|---|
| 1 — the chain and the constraint kinds | `done` |
| 2 — the solve | `done`, including the call-graph fixed point of §10.3 |
| 3 — escape analysis | `done`, with §10.2's three corrections |
| 4 — lifetime emission | outstanding — needs the emitter, which is row 99 |
| 5 — `@` ascription and `VLT0601` | outstanding — `@` is generation 2 surface (row 99); the conflict diagnostic is row 101 |
| 6 — `mut ρ` in the row | `done` — `bump` and `reset_to` already carry `! mut self`, shipped with row 95 |
| 7 — corpora | `done` for `tests/modes.rs`; `benchmarks/pairs/` waits on leaf 4, since there is no emitted borrow to compare yet |

Leaves 4 and 5 are blocked on the same thing rows 95 and 94 hit: **the inference is
ahead of the surface.** Nothing can write `@clone` until row 99 admits it, and nothing
can emit an inferred borrow until the emitter consumes the judgement. What exists is
the engine, measured against the answer key while the answer key still exists.

### 10.6 Four rounds was not a fixed point (Industrial/voltaic#162)

Each round of `raise_receivers` walks the call edges in source order and raises a
caller to its callee's receiver mode. Written callees first, one round carries a
rise all the way up a chain. Written **callers first**, it carries it one level,
because each caller is visited before the callee below it has risen. So a chain of
*k* calls needs *k* rounds, and with the cap at four, the fifth call was dropped
without a word.

Measured rather than argued: `crates/voltaic-cli/tests/run/deep_receiver_chain.vlt.md`
has six unsigned members, `first` calling `second` down to `sixth`, and only `sixth`
mutates. At four rounds the emitter wrote `fn first(&self)` over a body calling the
`&mut self` `second`, which rustc rejects as E0596. The mode was under-inferred, so
rustc caught it. Nothing was miscompiled, but a program the compiler should accept
was rejected.

The bound is now **derived from the call graph**: `2 × edges + 1`. Every round but the
last raises at least one (caller, binder) mode by at least one step. There are at most
as many such pairs as edges, and `Mode` has three levels, so each pair can rise at most
twice. The loop therefore reaches its fixed point before the bound, and the bound only
guarantees termination. The fixture is the regression test, and `tests/run/` runs it
through rustc.

Criterion 3 asked for the bound to be "asserted and hold on the fuzz target". It now
holds by construction rather than by assertion: no input can reach the bound before
the fixed point.

Criterion 4 is asserted by `crates/voltaic-cli/tests/no_clone.rs` in the form the
surface allows today: `@clone` does not parse yet (leaf 5), so the test requires the
generated Rust to contain no more `clone` identifiers than its `.vlt`. It runs over
`tests/golden/` (so over `examples/`) and every `benchmarks/pairs/` program, and it
passes: nothing in emit, driver or lattice writes a clone.

### 10.7 Where the row stands, 2026-12-07 (Industrial/voltaic#29)

Re-measured against `origin/main` at `cb14603`. Criteria 3 and 4 are met by §10.6.
Everything else outstanding needed a decision the plan does not make. Each was a
numbered question in #29's triage comment, and the owner accepted every
recommendation on 2026-12-07: (1) inferred parameter borrows land with row 99
wave 8 and borrow non-`Copy` types only; (2) one `'__vlt_a`, on the return and on
every borrowed input the escape walk says reaches it, all borrowed inputs where it
cannot say, struct-field lifetimes out; (3) `@` is a postfix glued to its operand,
the four modes contextual names, a spaced `x @ p` still a binding pattern; (4) a
`06xx` band holding `VLT0601` alone, fired by a written pin below a demand. The
same day settled #32's question 1: refreshing the g2 seed from the g2 tree is
legal, so none of this is held back for generation 3. The table is what was
missing at `cb14603`:

| Leaf / criterion | What is missing | Was blocked on |
|---|---|---|
| 4 — inferred parameter borrows | Only an unsigned member's **receiver** takes its inferred mode (`crates/voltaic-driver/vlt/annotate.vlt.md` `fill`); every other parameter gets its type and drops its mode. Borrowing a parameter needs `Copy` knowledge (§10.4: a `Copy` parameter infers `shared`, and `&usize` fails the zero-cost gate) and a `&` at every call site, and any changed `examples/` output breaks `the_g2_blob_and_the_tree_agree_on_the_examples` with no legal seed refresh | #29 question 1, and with it row 99 wave 8 (#32) |
| 4 — `'__vlt_a` where elision fails | Nothing writes a lifetime: `'__vlt` appears only in docs. Distinct `'__vlt_a`, `'__vlt_b` per parameter (§1.3) needs to know which input the return borrows from, which §6 puts out of scope | #29 question 2 |
| 5 — `@` ascription | `a@clone` does not parse: a bare `@name` is already `Expr::SelfField`, and a spaced `x @ p` is a binding pattern. Adding it is an **additive** surface change, which row 99 wave 9's note shows has no legal seed refresh at generation 2 if the compiler's own `.vlt` ever uses it | #29 question 3 |
| 5 — `VLT0601` | No `06xx` code exists; `crates/voltaic-diag/vlt/code.vlt.md`'s range test admits only 1–39, 40–199 and 1000+, and row 101 leaf 1 (#34) owns the bands. A least fixed point with no upper bound satisfies every program, so the diagnostic only means something once a written pin exists | #29 question 4 (and #34's ranges) |
| 7 — `benchmarks/pairs/` with modes inferred, `VLT06xx` fixtures | All 13 pairs are signed; nothing emits an inferred non-receiver borrow to compare, and no program can raise a `06xx` code | leaves 4 and 5 |
| 1 — `cursor.vlt` with its annotations deleted | Inference agrees 14/14 (§10.1); deleting the compiler's own signatures needs a seed refresh, legal since the owner's decision | the refresh |

Row 99 wave 8 (#32) deletes `&`, `&mut`, lifetimes and `.clone()` from the surface and
is gated on this row.

### 10.8 `VLT0601`: a written pin below a `unique` demand (leaf 5, first half)

`crates/voltaic-lattice/vlt/conflict.vlt.md` compares each written mode with what the
body needs. A written mode is `&self` / `&mut self` on a receiver, or `&T` /
`&mut T` as a parameter's type. When the pin is `shared` and the body needs
`unique`, `crates/voltaic-driver/vlt/annotate.vlt.md` refuses the file with
`VLT0601`. The primary span is the use and the related span is the signature.
The body needs `unique` when it assigns through the binder, or calls a member
whose inferred receiver is `&mut self`. In the second case the call's span is
used, which is why `calls_on` now carries the span of each call.
`tests/ui/mode_pin_write.vlt` and `tests/ui/mode_pin_call.vlt` are the two
shapes. Before this, both emitted Rust that rustc rejected (`E0594`, `E0596`).

**Only a `unique` demand fires it, and that is a measured limit, not caution.**
An `owned` demand comes from leaf 3's escape walk, which treats every name in
tail position as escaping. `f x = x` with `x : &str` returns a borrow and is
correct Rust, yet the walk says `owned`. Firing on `owned` would refuse
programs rustc accepts. Rustc is the authority, so a refusal rustc would not
make is the worse failure. An `owned` pin is never below anything, and a
`unique` pin can only be exceeded by `owned`, so in practice only a `shared`
pin can fire. Every corpus was run to check this. The compiler's fourteen
crates still compile themselves (the `port` gate). `examples/`, `tests/run/`,
`tests/check/`, `tests/lint/` and `tests/explain/` pass unchanged. It fires only
on the two new fixtures.

`VLT0601` opens the `06xx` band in `crates/voltaic-diag/vlt/code.vlt.md`, owner
decision 4 on #29. Row 101 leaf 1 (#34) owns the band layout as a whole.

### 10.9 `@` mode ascription (leaf 5, second half)

`a@clone`, `a@shared`, `a@unique` and `a@owned` parse as `Expr::ModeAscribe`, under
owner decision 3 on #29: the mode name is glued to its operand, the four names are
contextual, and a spaced `x @ p` is still the binding pattern. A bare `@name` is
still `self.name`, so no existing program changes meaning.

| Source | Rust | Lattice |
|---|---|---|
| `a@clone` | `a.clone()` | the type of `a`; a read of `a` |
| `a@shared` | `&a` | `&T` |
| `a@unique` | `&mut a` | `&mut T`; a `unique` demand on `a`'s root binding |
| `a@owned` | `a` | the type of `a`, pinned by value |

`tests/run/mode_ascription.vlt` runs all four through rustc, and `docs/GRAMMAR.md`
§1.4 carries the row that `construct_coverage.rs` witnesses. Criterion 4 now holds
in its intended form: `no_clone.rs` counts `a@clone` as the source's clone, and no
other path writes one. The compiler's own `.vlt` does not use the form, so the g2
seed needed no refresh.

### 10.10 `'__vlt_a` where an inferred signature's elision fails (leaf 4)

Some definitions have no written signature, and `annotate.vlt`'s `fill` writes one
for them. Now it also names `'__vlt_a` when that signature returns a borrow and Rust's
elision cannot supply the borrow's lifetime. Elision fails when there is no `&self` or
`&mut self` and the inputs do not have exactly one lifetime position. That is owner
decision 2 on #29. The name goes on the return and on each borrowed input whose
inferred mode is `owned`, which is the escape walk saying the input reaches the return.
When no input is marked that way, every borrowed input gets it. Three shapes justify
it, all in `tests/run/named_lifetime.vlt`:

- **Two borrowed inputs, both returned.** This is `longer`. Each input carries
  `'__vlt_a`.
- **Two borrowed inputs, one returned.** This is `keep`. `noise` is only read, so it
  keeps its elided lifetime.
- **No borrowed input, and a borrowed return.** This is `answer`. The return is named
  alone. Rustc accepts it because both literals are `'static`.

Before this, each of the three was emitted with no lifetime and refused by rustc as
`E0106`. Criterion 6 asks that each `'__vlt_` be justified by the shape that forced it.
These three shapes are the only ones `fill` names, and no corpus program outside that
fixture produces one. Every existing output is unchanged, because an output that needed
a name was already rejected. Struct-field lifetimes (`Cursor<'a>`) stay out, as decided.

### 10.11 Where the remaining criteria went

Owner decision 1 on #29 assigns **inferred non-receiver parameter borrows** to row 99
wave 8 (#32), borrowing non-`Copy` types only. The surface deletion of `&` is what makes
a call site need an inserted borrow, so the two are one change. Two criteria follow the
deletion, so both move with it:

- **Criterion 2.** `benchmarks/pairs/` cannot run "with modes inferred" while every pair
  writes its `&`. Doc 97 wave 8 already names the pairs and the zero-cost gate as its own
  gate.
- **Criterion 1 in its literal form.** This is `cursor.vlt` with its `&self` annotations
  deleted. Inference already agrees 14 of 14 (§10.1). Deleting them from the compiler's
  source is wave 8's deletion, applied to the compiler, and the owner's answer to #32's question 1 made
  the seed refresh that needs legal.

**Settled 2026-12-09 (#289 wave 8, orchestrator decision, reversible).** Criterion 2 is met:
all 13 pairs are signed and write no parameter or receiver mode, so there is nothing to infer
away. Criterion 1's literal form is **declined**: it contradicts the published-signature rule
(`require_signatures`, #170), a written `self` is by value, and without the signature the
lattice has no Rust spelling for most of `cursor.vlt`'s members. Inference agreeing with every
written mode, 14 of 14 (§10.1), is the substance of the criterion. The expression-level `&`
stays too, because it is the only way to pass a borrow to a signed callee. See
`docs/DECLINED.md`.

With those two moved, every leaf of this row is built or assigned:

| Leaf | Status |
|---|---|
| 1, 2, 3 | `done` 2026-11-14 |
| 4 | `done` 2026-12-07 for lifetimes (#249); parameter borrows moved to row 99 wave 8 |
| 5 | `done` 2026-12-07: `VLT0601` (#239), `@` ascription (#245) |
| 6 | `done` 2026-11-14 |
| 7 | `done` for `tests/modes.rs`, the `VLT0601` UI fixtures and the `@` and `'__vlt_a` run cases; `benchmarks/pairs/` moved to row 99 wave 8 |

### 10.12 A `&mut self` method of `std` called on a field (Industrial/voltaic#647)

`data Stack` with `items (Vec i32)` and a member `push x = items.push x` was given
`&self`, and rustc answered `E0596`. A demand for `unique` came only from an assignment
(`value += 1`) or from a call to another member that already needed it (§10.3). A method
of the standard library was invisible, because Lattice has no declaration for `Vec`
unless `sig --import --std` was run, and that sidecar carries types, not receiver modes.

`crates/voltaic-lattice/vlt/std_receiver.vlt.md` closes it. `raise_std_receivers` runs
before `raise_receivers`, so a member raised here raises its callers by the same fixed
point. It raises a member's receiver to `unique` when all of these hold:

1. the receiver is inferred: the member's signature does not write `&Self`, `&mut Self`
   or `mut Self`, and is not written in full. A written receiver is still a pin;
2. the body calls a method on a path that starts at the receiver and walks **declared
   fields** (`items`, `inner.items`), with `[…]` allowed on a `Vec` or a `VecDeque`. The
   body of a closure counts, since the closure captures the field;
3. the declared type at the end of that path is one of the nine types in `STD_UNIQUE`:
   `Vec`, `String`, `VecDeque`, `HashMap`, `BTreeMap`, `HashSet`, `BTreeSet`,
   `BinaryHeap`, `Option`. The name must be the standard library's: written with a
   `std::`, `alloc::` or `core::` path, imported from one, or one of the three the
   prelude names (`Vec`, `String`, `Option`) with no import of that name. A type the
   program or a dependency sidecar declares under the same name is not it;
4. the method is in that type's row of `STD_UNIQUE`, which lists the methods `std`
   declares with `&mut self` (through `Deref` to a slice, and `Extend` and
   `Clone::clone_from`, included). `len`, `iter`, `get`, `contains_key` are not in it, so
   a member that only reads stays `&Self`;
5. no `instance` in the file, and no class a dependency sidecar says the type implements,
   gives that type a member of the same name, since a trait method taken by value or by
   `&self` is found before the inherent `&mut self` one.

The table is explicit and by type, not by method name: `log.push n` on a field whose type
is the program's own `Log` is not touched, and `crates/voltaic-cli/tests/run/
members_std_receiver.vlt` holds that case beside the nine that are raised.

What it does not see, each of which leaves the receiver as it was and so leaves rustc's
`E0596` as the answer: a method called on a local that borrows a field (`xs = &mut items`),
a field behind `Box`, `&mut` or a tuple, a method reached through a generic parameter, a
type of `std` outside the nine, and a foreign crate's type. One case goes the other way: a
Rust trait from a dependency with no sidecar, implemented for one of the nine types with a
method of a listed name that takes `&self`, is not visible to rule 5, and the member gets
`&mut Self`. Writing `&Self` in the signature pins it.

### 10.13 A caller is raised by its callee's type, not its name (Industrial/voltaic#652)

§10.3's call edges were names: `(callee, caller, binder)`, and both ends were looked up by
name alone. Two types with a member of one name were therefore one member. With
`Stack.push` inferred `&mut Self` and `Log.push` written `&Self`, a `Report.note` calling
`it.log.push ()` was raised to `&mut Self`, and `measure : &Report -> usize` over `r.note ()`
was `VLT0601` against a correct pin. The raise also landed on every definition with the
caller's name, so `Stack.push`, calling `it.items.push`, raised `Log.push` too.

An edge now carries two owners (`call_edges` in `raise.vlt`).

- **The caller** is its name and its owner, the `instance` block it is in. `raise_in` raises
  that one definition.
- **The callee** is looked up by the receiver's type where the type is known
  (`receiver_type`). The path starts at the receiver, whose type is the member's owner, or at
  a parameter whose type is written, and walks declared fields. If it ends at a type this
  file declares, the callee is that type's member of the name, or failing that a definition
  with no owner (a class's default method). A member of another type is never read. Where
  the type is not known (an unwritten parameter, a field behind an index, a type the file
  does not declare) the edge is read by name as before, so nothing that was raised through
  such a path changes.
- **A written `&mut Self` on the callee counts**, where the callee was found by type. It did
  not before: `add = it.stack.push 1` over `push : &mut Self -> u32 -> ()` was emitted
  `&self` and rustc answered `E0596`, because the raise read only inferred modes. A written
  receiver is not read on the by-name path, where the name may be another type's.

`mode_conflicts` reads the same two functions, so `VLT0601` names a call only when the
callee found by type needs `unique`.

What changes for a program that built: a member that was raised only because another type
had a `&mut Self` member of the same name is now `&Self`. Every caller that built still
builds, since `&mut` access gives `&` access; the exception is such a member implementing a
trait method declared `&mut self`, where the signature is written by the trait and was
never inferred. Fixture: `crates/voltaic-cli/tests/run/receiver_by_type.vlt.md`.

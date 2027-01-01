# Plan 95 — Effect Rows

Plan ID: `rows`
Depends on: 94
Milestone: 15 — *the solver*
Status: `planned`
Note (2026-12-08): `done` for 2.0.0. Leaf 3's surface half and leaf 7 moved with plan 99 wave 7 to #289 (Voltaic 3); leaf 4 moved to #45.
Note (2026-12-09): #289 wave 7 finished the moved leaves: `else`, `.must` and `~` are wired, `try`, `catch` and `??` are deleted, implicit propagation is opt-in per file; `?` and `<-` are kept by decision.
Note (2026-12-22): Voltaic 3.0 closes what #289 left pending here. Leaf 3's surface half and leaf 7 (`else`, `.must`, `~`; `try`, `catch` and `??` deleted; implicit propagation opt-in per file) are shipped, and `?` and `<-` stay by decision (`docs/DECLINED.md`). Nothing in this plan is pending on #289.

---

## 1. What this plan is

`voltaic-lattice/vlt/row/`: a seven-effect alphabet, the subset lattice over it,
implicit propagation, four discharge forms, and rank-1 effect variables.

This is the row that deletes the most constructs. Nine of generation 1's constructs
collapse into it, and five generation-1 plans' worth of design go with them.

### 1.1 What it replaces

| Generation 1 | Plan that built it | Generation 2 |
|---|---|---|
| `try` block | 28 | the row |
| `catch` | 28 | `else` |
| `?` postfix | 02 §6.3 | implicit propagation |
| `??` coalesce | 29 | `else` |
| `?.` optional chaining | retired by 57 | implicit propagation |
| `.await` postfix | 20 | implicit |
| `async` block modifier | 31 | the `async` effect |
| `do .and_then` / `do .flat_map` | 86 | the row, for `std` shapes only — §1.4 |
| `.map_err` as the idiomatic conversion | — | `From` via row unification |

Generation 1's `examples/fallible.sdx` is the measurement: 60 code lines and 670
tokens, with a 30-line header comment explaining why the design is right. Its Voltaic
2 port is 29 lines and 235 tokens — **2.85×**, the largest per-program ratio in the
five-program port set, and the reason this row exists.

### 1.2 The alphabet is closed, and that is the design

```
fail E    none    async    io    mut ρ    panic    diverge
```

Seven, and doc 86 §5.1 closes the set.

A closed alphabet is what makes row unification decidable: a row is a subset of a
seven-element set, so the ascending chain condition holds trivially and the fixed
point is reached in at most seven iterations per binding. That is the clause-5
argument, and it is a counting argument rather than a proof obligation.

An open alphabet — user-declared effects — would be the natural generalisation and is
**not** taken. It would make the lattice the powerset of an unbounded set, which is
still a lattice but no longer gives a bound a reviewer can check by counting. Venue:
a later generation, and only with a measured bound.

### 1.3 Propagation up, discharge down

Inference runs **upward**: a definition's row is the join of its body's rows, minus
what the body discharges. Nothing is written at a call site.

```
parse_it s = s.parse : i32 ! fail String
attempt x y = parse_it x + parse_it y      # fail String, propagated
fallback s = parse_it s else 0             # {}, discharged
first_name u = u.profile.name              # none, propagated
```

The fourth line is the one worth looking at twice. `u.profile` is `?Profile`, so the
`none` effect enters the row, and the field access *after* it is ordinary field
access. Optional chaining is not a construct; it is what happens when a row
propagates through a `.`.

Discharge forms, and doc 86 §5.3 closes this set too:

| Form | Discharges | Lowers to |
|---|---|---|
| `e else v` | `fail`, `none` | `unwrap_or` for a literal, a path or a plain name, `unwrap_or_else` for any other fallback, so it is evaluated only when the value is missing, or a `match` where the arity needs one |
| `e else x -> body` | `fail` | `unwrap_or_else`, or a `match` |
| `e.must` | `fail`, `none` | `unwrap`; adds `panic`; lint-flagged |
| `~e` | `fail`, `none` | nothing — **reifies** the row into a `Result`/`Option` value |

### 1.4 `else` is not `catch`, and the difference is the whole reversal

Generation 1's `catch` had to lower to a `match` rather than `unwrap_or_else`, and doc
03 §12.1 gives the decisive reason: *that method's closure arity differs between
`Option` and `Result`, so a method lowering would be type-dependent and Voltaic has no
types.*

`else` has types. It lowers to `unwrap_or`, `unwrap_or_else` or a `match`, whichever
fits the row it is discharging — the choice doc 03 §12.1 could not make. This is the
cleanest single example in the generation of a construct that was *worse* than it
needed to be because of the charter, rather than because of its design.

### 1.5 `~` exists because effects are not values

An effect system makes fallibility a property of an expression, not a thing you can
hold. But a program sometimes needs to hold one: generation 1's
`examples/fallible.sdx` has

```
print_outcome : Result<i32, String> -> ()
```

and without reification that function cannot be written at all. `~e` is the operator
that turns a row back into data.

It is one character, and it is also the escape hatch for doc 86 §5.6's second
regression: nested optionals. `u.profile.nickname` flattens to `?String` because an
effect cannot nest; `~u.profile.nickname` is `?(?String)`. **The terser spelling is
now the lossy one**, which is the wrong way round, and this plan does not fix it — it
records it, here and in `docs/MIGRATION.md` as a `manual` migration class.

### 1.6 Effect polymorphism, in one form

A higher-order parameter may carry an effect variable:

```
map f xs = [f x | x in xs]      # row: ε, where ε is f's row
```

Rank-1, like type variables, for row 94 §1.2's reason. This is the minimum that makes
the surface usable: without it, `map` over a fallible function would have to be a
different function from `map` over a pure one.

---

## 2. Preconditions

- Row 94 `done`: store, driver, provenance, unification.
- `fail`'s parameter is a type, so two `fail`s join by `From`-convertibility, which
  means the row engine asks the type engine a question. That is the dependency doc 88
  §1.2 predicted and it is why these are modules rather than crates.

---

## 3. Concrete proof this plan targets

`examples/fallible.vlt.md`, ported, compiling, and **running with identical output** to
generation 1's `examples/fallible.stdout`. Eleven printed lines, and generation 1's
own file documents what each one catches.

Two of them are the real targets:

- `after_a_failed_try` returns `&'static str`, not a `Result`, and prints `"reached"`
  *after* a failure. A lowering where the failure escaped the discharge would skip the
  print — a case only a run catches, which is why generation 1 wrote it.
- `nickname_of`, which is the nesting case §1.5 regresses. Its port uses `~` and its
  expected output is unchanged.

---

## 4. Leaves

### Leaf 1 — the alphabet and the lattice

The seven effects, join, the ⊑ relation, and the iteration bound asserted in the
driver.

### Leaf 2 — propagation

Upward inference through application, field access, blocks, comprehensions and
`loop`. The `?`-through-`.` behaviour of §1.3 is this leaf's main deliverable and its
main risk: a `.` chain through two optionals must flatten once, not twice.

### Leaf 3 — discharge

The four forms, each with its lowering choice made from the row. `else`'s three
lowerings (§1.4) need a test each, because picking `unwrap_or` where a `match` is
required is a compile error in the output and picking a `match` where `unwrap_or`
would do is a quality regression the zero-cost gate catches.

### Leaf 4 — `From` conversion on join

Two `fail`s with different error types join if a `From` exists. If it does not, the
diagnostic names both types and the two spans. Generation 1 wrote this conversion by
hand with `errors`'s `from … as …` row; this leaf is what deletes that row.

### Leaf 5 — effect variables

§1.6.

### Leaf 6 — `async` without an executor

`async` is inferred and lowered to `async fn` plus `.await`. No executor, no join
construct — doc 86 §5.5, and generation 1's reason, unchanged: every joining form is
runtime-crate-provided and clause 2 forbids implying one.

### Leaf 7 — `tests/solve/` and `tests/ui/` growth

Row expectations in `tests/solve/`; `VLT07xx` fixtures in `tests/ui/`. A diagnostic
range with no fixtures is not shipped (doc 88 §6.1).

---

## 5. Acceptance criteria

1. `examples/fallible.vlt.md` runs with output byte-identical to generation 1's
   `.stdout`, including the `"reached"` case.
2. The iteration bound is asserted and holds on the fuzz target.
3. `else` picks all three lowerings, one test each, and the zero-cost gate passes on
   each.
4. A `From`-less join produces a diagnostic naming both error types and both spans.
5. A `.` chain through two optionals flattens exactly once, and `~` recovers the
   nested shape. Both asserted, because §1.5 is a semantic regression and an
   unasserted regression becomes an accident.
6. `tests/ui/` has at least one fixture per `VLT07xx` code.

---

## 6. Out of scope, and the venue it names

**`with M` — general monadic comprehension over user types — is not in this
generation.** Doc 86 §5.6 states the loss and doc 87 §22.2 marks it a debt rather
than a decision. The sketch, recorded so the venue is real:

> A block modifier `with M` names a **type** rather than a method. Inside it, `<-`
> binds through whichever of `and_then`, `flat_map` or `bind` `M` provides — chosen by
> the solver from `M`, not by the author from a method name, which is strictly more
> information than generation 1's `do .and_then` had. The final row is still written
> out, because fabricating `pure` would be the inference doc 86 §2 clause 1 forbids.

Why not now: shipping an effect row and a user-monad construct in the same generation
would mean two answers to one question on day one, and the row is the one that pays
for itself (§1.1's 2.85×). The venue is a later generation, and the condition is that
the effect row has been in use long enough to know which of the two people reach for.

**Answered 2026-11-30 by plan 105, and not in the form sketched.**
`docs/103 - 105 - Specialised Classes.md` takes the venue with a user-declared
`class Monad m` over a `* -> *` constructor and a plain `do` that resolves to the
author's instance — not a `with M` modifier, because `with` is doc 30 §3.3's callback
bind (doc 86 §5.6 has the correction). The final row still fabricates no `pure`: a
`pure` the instance's author wrote is inlined, which is the author's text and not a
choice the solver makes. It arrives in generation 2's register rather than a later
generation's, with its surface staged in the test corpora rather than `examples/` until
a generation 3 promotes it (doc 103 §1).

The "two answers to one question" objection is answered by giving the two answers
different questions. **The effect row remains the closed answer for the seven built-in
effects**: its alphabet, doc 86 §5.4's termination argument and the counting bound in
the decision log below are untouched, it stays implicit and inferred, and no instance
can add an eighth effect. **A class answers user types**, which the row by
construction cannot name, and only where the author has written an instance and a
`do`. An author *can* write an instance for `Option` or `Result` as well, and then
both routes reach the same type; the row is still the default there, because it needs
nothing written, and the class is the explicit opt-in.

The order of arrival is the one this section asked for. The row came first — the
alphabet, the lattice and propagation shipped as row 95's leaves 1 and 2 on
2026-11-14 — and classes second, as row 105, planned 2026-11-30. The condition above
was **not** measured: nobody has counted which of the two people reach for. It was set
aside because the two are no longer substitutes, which is a different argument from
the one the condition asked for, and is recorded as such.

Also out of scope: user-declared effects (§1.2), resumable handlers (doc 87 §22.2),
and modes — row 96, even though a discharge creates mode constraints.

---

## 7. Gate

Standing gate, plus `examples/fallible.vlt.md`'s run expectation, plus the bound
assertion, plus the zero-cost gate on each `else` lowering.

---

## 8. Emerald reuse

None. Emerald had no effect system; its fallibility story was `Result` by hand.

---

## 9. Decision log

| Decision | Why |
|---|---|
| Seven effects, closed | a counting argument for clause 5 that a reviewer can check |
| No user-declared effects | an unbounded alphabet has no checkable bound |
| `none` as an effect rather than `Option` as a type | it is what deletes optional chaining as a construct |
| Accept that nested optionals flatten | the cost of the row; recorded in doc 86 §5.6, asserted in §5.5, and `~` is the recovery |
| `~` as reification | without it `print_outcome` cannot be written at all (§1.5) |
| `else` chooses its own lowering | doc 03 §12.1's problem, solved by the reversal (§1.4) |
| `async` still ships without an executor | clause 2, unchanged from generation 1 |
| Defer `with M` | two answers to one question on day one is worse than a named debt |
| Take the venue as specialised classes, not `with M` (2026-11-30, row 105) | the row stays the closed answer for the seven effects and a class answers user types, so the two are not one question; `with` was already doc 30 §3.3's bind. Supersedes the row above's form, not its order: the row arrived first (§6) |

---

## 10. Result

In progress. Leaves 1 and 2 shipped 2026-11-14: the closed alphabet, the subset
lattice, and propagation — first upward through expressions, then across the call
graph (§10.6, a correction to what this section first claimed). 183 inline tests
in the crate plus 14 in the row corpus. Clippy clean; gate green at 14 tasks.

### 10.1 The rows are visible, and they are right

`voltaic sig` on this repository's own examples, reading nothing but their code:

```
$ voltaic sig examples/errors.vlt.md
retries : &str -> Result<u32, ConfigError> ! fail ConfigError
describe : &ConfigError -> String
main : () ! io

$ voltaic sig examples/async.vlt.md
double : i32 -> i32 ! async
announce : () ! async + io
main : () ! io
```

`announce` is the case a single-effect model cannot express: **a join**, inferred,
with the two effects printed in the lattice's order rather than the program's.

### 10.6 Leaf 2 was half done, and the sidecar corpus is what said so

This section first recorded leaf 2 as shipped on the strength of §10.1's
transcript. It was propagating **within a body** and not **across calls**, and
the transcript could not show that because each of its three examples happens to
perform its own effects directly.

What showed it was row 100's sidecar corpus, as a blessed and therefore readable
line:

```
announce : () ! io
main : ()
```

`main` calls `announce`. §1 says a caller's row is the join of its own effects and
its callees', so `main : () ! io` — and a function with an empty row that prints
is the exact failure the whole feature exists to prevent. It sat in a green suite
until a corpus wrote it down where a human would read it.

That is the second time in this generation a *blessed text file* caught something
a unit test could not, after row 101 §10.9's `&<Point>`. The shape is the same
both times: a wrong answer that both sides of an assertion agree on is invisible,
and a wrong answer a person reads is not.

### 10.7 The fix threads the table through the one walker

`clause_row_with` / `block_row_with` / `expr_row_with` take `&[(String, Row)]` —
the rows known so far — and the `Expr::Ident` arm joins a mentioned name's row.
`raise_rows` iterates to a fixed point over `walk`'s definitions.

The alternative was a second walker that collected callee names, and it was
rejected for a specific reason: `expr_row` has about twenty-five arms and a
fallback, so a second walker with its own fallback would **silently miss names
inside any arm it forgot** — and `_ -> Vec::new ()` fails without saying so.
Threading the table reuses the one arm list, so a construct either carries rows
through or does not, in one place.

A bare mention is a call here, not just a call expression. `main = announce` has
no `Expr::Call` in it at all, because application is juxtaposition and a nullary
application is the name, so keying on call expressions would have missed the very
case that prompted this.

`raise_rows` is the sibling of `raise_receivers`, which already solved this shape
for modes over the same graph. Its bound is the same counting argument §1 makes:
the alphabet is closed at seven, `join` is a union, so a row can only grow and the
iteration must terminate. (That bounds how often one row rises, not how many rounds
the loop needs; §10.10 corrects the bound.) `mutual_recursion_reaches_a_fixed_point` is the case a
non-fixed-point implementation gets wrong, and it is in the corpus.

### 10.8 Measured on the corpus

`examples/async.vlt.md`, which has a two-step async chain:

```
double : i32 -> i32 ! async @ n shared
quadruple : i32 -> i32 ! async @ n shared
```

`quadruple` has no `async` marker of its own and calls `double`. Before this it
read as pure.

The answer key from row 99 wave 1 is unaffected — 215/215 on the examples and
614/614 on the compiler's own source — because that gate compares *types*, and
this changes rows. Worth stating: a row change cannot move the type agreement, so
the two measurements are independent and neither covers the other.

### 10.2 These are generation 1's markers, and that is the point

The corpus is generation 1 source, so the effects inferred are the ones generation 1
*marks explicitly*: an `async` signature, a `Result` or `Option` return type, a
printing macro, `:=`, `try`, `catch`, `break`.

That makes `infer_row.vlt` two things at once. It is leaf 2's propagation, and it is
**the answer key for row 99's migration** — exactly as generation 1's hand-written
signatures are the answer key for types (plan 94 §1.4). Row 99 deletes the markers
and the row becomes the only statement of the same fact; this corpus is what will
say whether the deletion preserved it.

### 10.3 The bound is a counting argument, and it is asserted

Doc 86 §2 clause 5 wants termination on every input. For rows that is arithmetic
rather than a proof obligation: a row is a subset of a seven-element set, so the
ascending chain condition holds and the fixed point arrives in at most seven steps.
**Corrected by §10.10:** seven steps per row is not seven rounds of the loop, because a
round moves an effect one call hop; the loop's bound is the number of definitions plus one.
`the_alphabet_is_closed_and_bounds_every_row` asserts the alphabet's size, that the
full row is the lattice's top, and that every single-effect row is below it.

An open alphabet — user-declared effects — would still be a lattice but would lose
the bound a reviewer can check by counting. Doc 86 §5.1 closes the set for that
reason and this is where the closure earns its keep.

### 10.4 Two keyword collisions, and a brace that does not survive a round trip

`Row::pure` and `Row::of` both failed to parse: **`pure` and `of` are keywords**, the
fifth and sixth collisions in this generation after `type`, `of`, `guard` and `|`.
They are `Row::empty` and `Row::single`.

The more interesting one: **a brace in a string literal does not survive**. `Row`
first printed as `{io}`, and the test comparing it against the literal `"{io}"`
failed with *left `{io}`, right `{{io}}`* — the emitter escapes `{` to `{{` so that
interpolation works, which is correct inside a `write!` format string and wrong for a
string used as a value. Rows now print `io` and `async + io`, with `pure` for the
empty row, which avoids the problem and reads better in a diagnostic anyway.

Worth recording because it is not a Voltaic defect so much as a shape to avoid: **a
string literal containing a brace means different things in the two positions**, and
the corpus has no other test that would have caught it.

### 10.5 `is_subrow` had its direction backwards, in the name

The first spelling was `is_subrow other self`, which read as *self ⊆ other* and which
every call site read the other way round — three tests failed at once. Renamed to
`is_subrow_of`, where the direction is in the name and `a.is_subrow_of(&b)` can only
mean one thing. A receiver-last surface makes this mistake easy: the receiver is the
*last* argument, so the first-named thing is not the subject.

### 10.6 Leaves outstanding

| Leaf | Status |
|---|---|
| 1 — the alphabet and the lattice | `done` |
| 2 — propagation | `done`, for generation 1's markers (§10.2) |
| 3 — discharge (`else`, `.must`, `~`) | outstanding — needs row 99's surface |
| 4 — `From` conversion on join | moved to Industrial/voltaic#45 by the owner, 2026-12-07 (§10.15) |
| 5 — effect variables | `done` 2026-12-07, analysis-only (§10.15) |
| 6 — `async` without an executor | satisfied by §10.1 already: `async` is inferred and nothing is joined |
| 7 — corpora | `done` for `tests/rows.rs`; `VLT07xx` UI fixtures wait on row 101 |

Leaf 3 is the one that cannot move yet: `else`, `.must` and `~` are generation 2
*surface*, and the surface is row 99. What exists today is the discharge *mechanism*
— `discharge_fallible`, and the `Try`/`catch`/`??` arms of `expr_row` that already
use it — so the row engine is ready for the spelling before the spelling exists.

### 10.9 `io` for std's IO paths, keyed on path text (Industrial/voltaic#19)

Until 2026-12-06 `io` came from the four printing macros alone, so a function
that read a file printed an empty row: `reads = std::fs::read_to_string …` was
`reads : String`. Leaf 2's propagation was right; its *source* of `io` was too
narrow for a row anyone could rely on as a purity fence.

`IO_PATHS` in `crates/voltaic-lattice/vlt/infer_row.vlt.md` is a closed table beside
`IO_MACROS`: `std::fs`, `std::net`, `std::process::{Command, Child}`, the
environment readers and writers in `std::env`, `std::io::{stdin, stdout, stderr}`,
`std::time::{SystemTime, Instant}::now`, `std::thread::sleep`, and the `tokio`
counterparts (`tokio::fs`, `tokio::net`, `tokio::process`, `tokio::io`'s three
handles, `tokio::time::sleep` and `Instant::now`). An entry matches a path equal to
it or extending it at a `::` boundary, so `std::fs` covers `std::fs::File::open`
and `std::env::var` does not cover `std::env::vars_nothing`. It is **path text
only**: no type is consulted, which keeps doc 03 §2 clause 1's "determined by the
source text alone", and makes the table a list of names rather than a library —
the charter's "no standard library" is untouched.

What the walker catches, all through the one walker (§10.7):

- a full path, called or merely mentioned: `std::fs::read_to_string "x"`,
  `std::process::Command::new "true" |> .status`;
- a path through an `import`: `import std::fs::read_to_string` then
  `read_to_string`, `import std::process::Command` then `Command::new`,
  `import std::io` then `io::stdin ()`, a brace list with `as` renames, `self`,
  and a top-level `import tokio::fs as tfs` then `tfs::File::open`. `io_imports`
  turns each such import into an entry of the callee table under a `::`-prefixed
  key, which no definition name can collide with;
- every caller of any of these, by the existing fixed point.

**The blind spots, which a purity fence built on this row must state:**

1. **`rust """ … """` hatches** — Lattice does not read Rust.
2. **Verbatim macro bodies** (`Expr::MacroVerbatim`), including `effect! { … }`
   written verbatim. A macro whose arguments parse as Voltaic is walked like any
   call, so `effect!` over parsed arguments is covered.
3. **Methods on an IO value that arrived from elsewhere.** `.read_line` on a
   `Stdin` passed in as a parameter is a method name, not a path; the row comes
   only from the place the handle was *made*. A function that receives a
   `&mut File` and writes to it is `pure` by this table.
4. **Glob imports** (`import std::fs::*`): the names they bring in are not known
   from the text.
5. **Shadowing.** An imported IO name re-bound locally (`args` after
   `import std::env::args`) still reads as `io` — an over-report, never an
   under-report.
6. **Crates outside the table.** `reqwest`, `nix`, `libc` and every other
   dependency are invisible until #45 imports real signatures; the table is a
   hand-written stand-in for exactly this one question.

On the compiler's own corpus the table moved **16 rows in 10 sidecars**, all of
them functions that touch the filesystem, the clock or a subprocess directly or
through a callee (`voltaic-driver`'s cache, scratch directories and writers, the
CLI's `gen`, `sig` and `watch` commands, `voltaic-mcp`'s `build`, `voltaic-bench`'s
`compiled`). No row lost an effect; only `io` was added.

The **row bound** the same issue asks for — a crate requiring that nothing in it has
`io` — is a separate CLI decision (`voltaic sig --deny` or a declared row checked by
`--verify`) and is tracked on its own ticket, Industrial/voltaic#131.

### 10.10 The round bound counted the wrong thing (Industrial/voltaic#196)

§10.3 and §10.7 bounded `raise_rows` by the alphabet: a row is a subset of seven
effects, so it can grow at most seven times, and `ROW_ROUNDS` was 8. That bounds how
often **one** row can rise. It does not bound how far a rise has to **travel**, and
the loop's shape makes travel the number that matters: each round reads every row
once, at its start (`row_table definitions`), so a round carries an effect exactly one
call hop — in whatever order the functions are written. A chain nine hops deep needed
nine rounds and got eight.

Measured on `origin/main` at `151cf32`, twelve functions each calling the next and the
last calling `std::fs::read_to_string`:

```
level_1 : String
level_2 : String
level_3 : String
level_4 : String ! io
```

This is plan 96 §10.6's finding again, for the sibling loop: `raise_receivers` had a
four-round cap drawn from the mode lattice's height, and Industrial/voltaic#162
replaced it with a bound drawn from the call graph. `raise_rows` kept its constant.

The alphabet argument is also weaker than §10.3 says even for one row: `fail E` and
`mut region` are parameterised, so a row can hold several of each and seven is not its
size bound. Nothing relied on that, but it is not the closure §10.3 describes.

**The bound is now `definitions.len () + 1`.** The argument: a definition's row is its
own effects joined with what each callee's row contributes, passed through
`discharge_fallible` where a `try`, `catch` or `??` intervenes. Join and discharge
both distribute over union, so every effect in a fixed-point row arrived along some
call path from the definition that produces it, and the shortest such path visits no
definition twice — at most `definitions - 1` hops, one round each. One more round
changes nothing and ends the loop. Rows only grow (`join_into` joins), so the loop
cannot oscillate; it still stops at the first unchanged round, so a shallow program
costs what it did. `crates/voltaic-lattice/tests/rows/deep_chain.vlt.md` is the twelve-deep
chain, and `an_io_row_propagates_up_a_chain_deeper_than_eight_calls` asserts `io` on
every level.

### 10.11 The remaining leaves, as the owner decided them (2026-12-07)

Re-measured against `origin/main` at `cb14603` for Industrial/voltaic#28. Leaves 1 and
2 are `done`, with §10.9 and §10.10 on top of them. The triage on #28 asked five
questions and #131 asked three. The owner answered on 2026-12-07: every written
recommendation was accepted, and a refresh of the g2 seed from the g2 tree is legal
when the previous blob builds the tree that builds the new blob and `fixpoint` is green
on a clean clone (#32 Q1 = #36 Q1). That second answer is what puts `else`, `.must` and
`~` in generation 2. Before it, an additive construct had no legal seed refresh (doc 97
wave 9's note).

| Leaf | Decision | Where it lands |
|---|---|---|
| 3 — discharge | in generation 2, delivered with row 99 wave 7 | the row operations for the four forms and the choice of lowering live in `voltaic-lattice` (this row). The spelling, and deleting `try`/`catch`/`?`/`??`, are wave 7's (#32) |
| 4 — `From` on join | with wave 7, because a join diagnostic before `.map_err` is deleted would flag correct code (`crates/voltaic-lexer/vlt/scan.vlt.md.sig`'s `decode : … ! fail LexError + fail String`) | Q3's policy for types the file does not declare had no written recommendation, so it went back to the owner. **Answered 2026-12-07: deferred to #45** (§10.15) |
| 5 — effect variables | analysis-only: Lattice instantiates the variable at each call site, and lowering is left to #152 and #140 | Q4's printed spelling had no written recommendation, so it went back to the owner. **Answered 2026-12-07: `! e`, like a type variable** (§10.15) |
| 6 — `async` without an executor | closed as satisfied by §10.6 and §10.8: `async` is inferred across the call graph, and the emitted Rust names no executor | no implicit await. `examples/async.vlt.md`'s `block_on (double 21)` holds a future as a value, and `~` reifies only `fail` and `none` |
| 7 — corpora | follows leaves 3 and 4 | a `VLT07xx` fixture for each diagnostic those leaves add |

**The row bound (#131)** is `voltaic sig --deny <effect>… <paths>`: a CI gate with no
surface change. Any of the seven effects can be denied. It reports the file, the
definition and its row. It does not name the call that introduced the effect, because
that needs a provenance the walker does not carry. It inherits §10.9's blind spots.

### 10.12 The row bound is a CLI gate: `voltaic sig --deny` (Industrial/voltaic#131)

The owner chose the gate over a declared row (2026-12-07). The gate needs no
surface change and no seed refresh. A declared row would have needed both.

```
$ voltaic sig --deny io crates/voltaic-cli/tests/deny/impure.vlt.md
crates/voltaic-cli/tests/deny/impure.vlt.md:6:1: `hostname` has io, which `--deny` refuses
  row  hostname ! io
crates/voltaic-cli/tests/deny/impure.vlt.md:9:1: `greeting` has io, which `--deny` refuses
  row  greeting ! io
error: 2 definition(s) carry an effect `--deny io` refuses
```

- **Any of the seven effects can be denied**, comma-separated. A `fail` or `mut`
  matches whatever it carries, so `--deny fail` refuses every error type.
- **A path may be a directory**, walked for every `.vlt` below it, so a crate is
  fenced with `voltaic sig --deny io crates/<crate>/vlt`.
- **The report names the definition and its row, not the call.** The walker joins
  rows and keeps no record of where an effect came from. `greeting` above has `io`
  only through `hostname`, and the report does not say so. That is a known gap and
  not a rejected feature: naming the call needs a provenance on the row.

The row is the gate's only input, so the gate inherits every blind spot in
§10.9. Restated, because a fence that hides its holes is worse than none:
**`rust """ … """` hatches**, **verbatim macro bodies**, **methods on an IO value
received from elsewhere**, **glob imports**, and **crates outside the table** all
pass the gate unseen. Shadowing errs the other way, as an over-report.

**One more hole, found and closed on 2026-12-07 (§10.14, #238):** `expr_row_with`
had no arm for `for`, `while`, `loop`, `case` or comprehensions, so `io` performed
only inside a loop body or a `case` arm read as pure, and the fence under-reported.
The fix only added effects, so the gate only got stricter. The measurement below
predates it: after the fix the same command names 47 definitions, not 18.

Measured on
the compiler itself: `voltaic sig --deny io crates/voltaic-cli/vlt
crates/voltaic-lexer/vlt` names 18 definitions, all in `voltaic-cli`, and none in
the lexer.

`crates/voltaic-cli/tests/deny.rs` asserts the refusal's text, the pass on a pure
file, an effect present but not denied, and the directory walk. The impure fixture's
`greeting` is the positive control for propagation: a gate that read only a body's
own effects would let it through.

### 10.13 Leaf 3's row half: `Discharge` and `Lowering` (2026-12-07)

`crates/voltaic-lattice/vlt/discharge.vlt.md` is the engine side of §1.3's table, so row
99 wave 7 can wire the spelling to answers that already exist. It is not reachable
from the surface yet. Nothing in the parser produces an `else`, a `.must` or a `~`,
and the existing `try`/`catch`/`??` arms keep `discharge_fallible`.

`Discharge` is the four forms, named `Fallback` (`e else v`), `Handler`
(`e else x -> body`), `Must` and `Reify`. `else` is a keyword, so it cannot name a
variant. Each form answers two questions:

- **`applied subject`, the row after the form.** `Fallback`, `Must` and `Reify`
  remove `fail` and `none`. `Handler` removes `fail` only: it binds an error, and
  `none` carries none. `Must` adds `panic`.
- **`lowering subject fallback`, the Rust it becomes**, as a `Lowering`.
  `Must` is `Unwrap`, and `Reify` is `Reified`, which emits nothing. For the two
  `else` forms the answer comes from the rows:

| Case | Lowering | Why |
|---|---|---|
| one fallible layer, a pure fallback | `UnwrapOr` | the cheapest correct form. The driver keeps it only where the fallback is a literal, a path or a plain name, and writes `UnwrapOrElse` for every other one (Industrial/voltaic#670): a row says what a fallback does, not what it costs, and a call Lattice reads as pure can still be slow, or count its calls in a `Cell` |
| one layer, a fallback with effects (`else` only) | `UnwrapOrElse` | `unwrap_or` evaluates its argument eagerly, so the fallback's `io` would run on success too |
| a handler on one error type | `UnwrapOrElse` | the closure binds the error |
| two or more fallible layers (`fail` + `none`, or two error types) | `Match` | no single method discharges both. Doc 03 §12.1's arity problem, decided here by the row |
| a fallback that holds `diverge` | `Match` | `break` and `continue` cannot leave a closure |
| nothing the form discharges | `None` | a discharge with nothing to discharge; wave 7 decides whether that is a diagnostic |

One case the row cannot see is a `return` in the fallback. `Expr::Return`
contributes no effect, so a fallback that returns would still pick a closure. Wave
7's caller must join `diverge` into the fallback row when the fallback holds a
`return`. The alternative was to make `return` an effect, which would have changed
every row in the corpus.

`crates/voltaic-lattice/tests/discharge.rs` has 13 tests: one per form for the row,
one per `else` lowering (all three, plus both reasons for `Match`), and the empty
cases. Acceptance criterion 3's zero-cost gate on each lowering needs emitted Rust,
so it moves with the spelling to wave 7.

### 10.14 Leaf 2 still missed half the expression forms (Industrial/voltaic#238)

§4 leaf 2 promised propagation "through application, field access, blocks,
comprehensions and `loop`", and §10.6 recorded it as done. It was not done for
comprehensions or `loop`. `expr_row_with` ended in `_ -> Row::empty ()`, and the
forms that fell through it were these: `for`, `while`, `loop`, `case`, guard
ladders, comprehensions, bindings (`x = e`, and `p = e else …`), tuples, lists,
records, array repeats, string interpolation, unary operators, user-defined
operators, `over`, and a `break` value. The `if` arm walked its branches but not
its condition. This is the failure §10.7 warned about, a fallback that "fails
without saying so", and it was in the one walker. Found while triaging #153.

Every one of those forms now has an arm. Three of the arms needed a decision:

- **A loop catches its own `break` and `continue`.** `for`, `while` and `loop`
  remove `diverge` from their body's row. Before the fix no sidecar held
  `diverge`, and none does after it, so this keeps "rows only grow" true. A
  `break` always targets a loop in the same body, so it never leaves the
  definition.
- **Consuming a `Result` or `Option` as a value discharges it.** A `case`
  scrutinee, the source of a pattern condition (`if x is Some v`), and a binding's
  value lose `fail` and `none`, as `try`, `catch` and `??` already did. Generation 1
  has no implicit propagation, so a fallible value that is matched or bound is
  handled there and not passed on. Without this, the first run of the fix gave
  `fail` to functions that return a tuple (`scan_number_probe : &str ->
  (TokenKind, usize) ! fail LexError`), which Rust cannot express. That is 13
  false `fail`s and 194 false `none`s, and all of them are gone with this rule.
- **A lambda's body is not the enclosing row.** It runs when the lambda is called.
  Its effects belong to whatever calls it, which is §1.6's effect variables
  (leaf 5). `in_lambda` in the fixture asserts `pure`.

**Measured on the compiler's own sidecars:** 81 files changed (plus `infer_row.vlt.sig`, whose own source changed). Every changed line
keeps its name, its type and its modes, and every row grew; none lost an effect.
The added effects: `io` 70, `panic` 55, `none` 95, and `mut` 985. `voltaic sig --deny io`
on `voltaic-cli` and `voltaic-lexer` now names 47 definitions where it named 18.

Two over-reports are now visible, and both were already in the engine:

- **`mut` on a local.** `mut found = …` then `found := …` gives `mut found`.
  The `Assign` arm has always done this, but nearly every accumulator lives in a
  loop, so these used to be hidden. A local's mutation cannot be seen by a
  caller. Whether a row should hold it is a question for row 96's regions, and
  this fix does not answer it.
- **A method on a fallible receiver keeps the receiver's `none`.**
  `(kinded_class block kinded).is_some ()` gives `none`, because the `Dot` arm
  joins the receiver's row, and only the `PANICKING` names change it. Most of the
  95 `none`s are this pattern. The same arm already did it outside a `case`.

`crates/voltaic-lattice/tests/rows/inside_bodies.vlt.md` has one definition per
form. Every one of them read `pure` on `origin/main`. Three tests in `rows.rs`
assert `io` for each, `pure` for a loop that breaks, and `pure` for the lambda.

### 10.15 Leaf 5: effect variables, analysis-only; leaf 4 moves to #45 (2026-12-07)

The owner answered #28's last two questions on 2026-12-07.

- **Q3: leaf 4 (`From` conversion on join) is deferred to Industrial/voltaic#45.**
  #45 imports real signatures from rustdoc. Until then, the question "does a
  `From` exist?" has no answer for any type the file does not declare. Row 95
  closes without leaf 4, and acceptance criterion 4 moves with it.
- **Q4: an effect variable prints as a lowercase name, like a type variable.**
  The owner's example is `map : (a -> b ! e) -> [a] -> [b] ! e`.

**What leaf 5 does.** A parameter whose type resolves to an arrow carries an
effect variable. Lattice instantiates that variable at each call site with the
argument's row. The rest of this section is how.

- **Where a variable comes from.** `effect_parameters` in `raise.vlt` walks each
  definition's judged type after one more solve, and gives each arrow-typed
  parameter an `EffectVariable`. The variable carries its owner (the definition's
  name), the parameter's index, and its printed name. The first is `e`, then `e2`,
  `e3`. A parameter that is a type variable bounded by `Fn` gets no variable. That
  form has no arrow to read, and no fixture uses it.
- **How it reaches the row.** The fixed point puts each higher-order parameter in
  the callee table, ahead of the definitions, with its variable as its row. A body
  that calls or mentions `f` joins `e` through the same walker as every other
  name, as §10.7 requires.
- **How a call instantiates it.** At `map_all shout xs`, a variable that `map_all`
  owns is replaced by the row of the argument at its index. A lambda argument
  gives its body's row, which is the one place a lambda's effects enter a row
  (§10.14 kept them out of the enclosing one). An index with no argument drops
  its variable, and so does a bare mention of the name. A variable that belongs
  to someone else is kept, so `passes_on g xs = map_all g xs` reads `e`: its own
  `g`'s variable. A method call counts the receiver as index 0.
- **How it is printed.** `annotated` in `sidecar.vlt` writes the variable on the
  parameter's arrow, `(u64 -> u64 ! e)`. The row names it after the effects, as
  in `! io + e`. `voltaic sig`, the sidecar, `sig --json` and the language
  server's inlay hint all use that one function. `Judgement::read` now splits
  ` ! ` at the top level, so a sidecar line whose parameter carries a variable
  still reads back as one type and one row.

**Analysis-only, as decided.** Nothing reaches the emitter. Rust has no way to
be generic over "returns a `Result`" or "is `async`". Lowering a row-polymorphic
function therefore means one specialised copy per row, which is #152's mechanism,
and error unions are #140's. `--deny` does not deny a variable: a variable is not
an effect until a call site gives it one.

**On the compiler's own source**, two definitions carry a variable:

```
eat_while : (char -> bool ! e) -> Cursor -> Span ! none + mut self + e @ pred shared, self unique
reply : RequestId -> Result<P, ExtractError<Request>> -> (P -> T ! e) -> Response ! e @ id owned, params shared, handle shared
```

Every caller of `eat_while` passes a pure lambda, so no `e` leaks into the
lexer's other rows. Most of the compiler's closures go to std's iterator methods,
which are outside the file and so outside the table, exactly as for `io` (§10.9,
blind spot 6).

`crates/voltaic-lattice/tests/rows/effect_variables.vlt.md` is the fixture. Four
tests in `rows.rs` cover it:

- `map_all` is `e`, `both` is `e + e2`, and `checked` is `io + e`;
- the call sites give `io` for `shout`, `pure` for `quiet`, `io` through a
  lambda, and `e` for a parameter passed on;
- the printed judgements are `(u64 -> u64 ! e) -> Vec<u64> -> Vec<u64> ! e` and
  `(u64 -> u64 ! e) -> (u64 -> u64 ! e2) -> u64 -> u64 ! e + e2`;
- a sidecar line reads back with its variable intact.

### 10.16 Voltaic 3's effect surface, closed out (Industrial/voltaic#332 PR 3)

`try` is retired (VLT0118, #332 PR 3): a block in which `?` returns from the block is a function that returns the `Option` or `Result`. `voltaic migrate` drops the keyword from a function-tail `try`; a `try` bound to a name becomes a helper function. `?` stays legal: it is the spelling for a call whose fallibility the finder cannot see (foreign-type chains, `?` before `is`/`else`), and deleting it is declined for 3.0. Propagation stays opt-in per file (`#![voltaic::propagate]`), because defaulting it on would change the meaning of unmigrated files. `<-` stays as `do`'s bind. The `try_block` benchmark pair measured only the keyword's closure lowering and is dropped with it. Doc 97 wave 7 records the same decision.

### 10.17 `diverge` means "may not return" (Industrial/voltaic#153, 2026-12-14)

Two statements above are corrected by plan 108 (`docs/106 - 108 - Total Functions.md`).
§10.14's *"a loop catches its own `break` and `continue`"* still holds for what it was for,
but a `loop` now **adds** `diverge` instead of only removing its body's: every `loop`
diverges in v1, a cursor over a collection (`Expr::For`) does not, and recursion that is not
structural on one argument diverges too. `break` and `continue` no longer put `diverge` in a
row at all. §10.13's fallback rule, *a fallback that holds `diverge` lowers to a `match`*, is
kept by asking a separate question: `escape_row_with` answers with the old rules, so a
callee's or a loop's divergence never changes how an `else` is lowered. "Rows only grow" still
holds but for one row: the regenerated sidecars gain `diverge`, and only `docs/canonical/canonical.vlt`'s `blocks` loses it, because its `break 'outer` leaves a labelled block and never diverged.

### 10.18 `else` reads a written type, and names `.unwrap_or` where it cannot read (Industrial/voltaic#647)

§10.13's `else` read the row of the value on its left, and a row comes from a call: a function
declared `-> Option<..>` or `-> Result<..>`, a member, or one of a few method names of the
standard library. A name had no row, so `held : Option u32 = …` followed by `(held else 7)` was
`VLT0701` *nothing to discharge*, although the type was written one line above.

`discharge` now also takes the store and the outcome of the solve. Where the row of the left
side holds nothing fallible, and where a method call has no known shape (`VLT0704`'s case), it
asks what type Lattice solved for that expression: `Option<..>` reads as `none` and
`Result<..>` as `fail`, and the lowering is the one §10.13 gives that row. Nothing that had a
row before is read differently, so no program that compiled changes; the only programs that
change are ones that were refused. A reference to an `Option` is not read as one, since
`.unwrap_or` takes the value.

Lattice still has no signature for the standard library unless `sig --import --std` was run, so
`(std::env::var "HOME" else …)` stays `VLT0701` and `((m.get "a").copied () else 9)` stays
`VLT0704`. Both helps now name the two ways out: `.unwrap_or v` or `.unwrap_or_else (\e -> …)`
on the call, or a binding with a written type and `else` on the name.

A member declared in a sibling file was `VLT0704` for a second reason, which was not about
`else`: the driver looked for a crate's other files only under a directory named `vlt`, this
repository's layout, so under a project's `src/` neither the sibling's sidecar nor its source
was read. `vlt_above` now also accepts a `src` directory with a `Cargo.toml` beside it. That
is what makes `(inv.remove "gear" 3 else 0)` read `remove`'s `Result` from `store.vlt.sig`, and
what makes a bare imported `empty` the call it is in its own file (#20 Q2). With no sidecar the
sibling's source still gives only the arity and fallibility of its top-level functions, so a
member's type needs `voltaic sig --emit`.

### 10.19 `else` inside a string's hole, and a sibling's members with no sidecar (Industrial/voltaic#651)

Two cases §10.18 left refused.

**A string's hole.** `print "{(held else 7)}"` was `VLT0701` although `held : Option u32` was
written one line above. Outside the deep walk, Lattice only *mentions* the names inside a hole
(it binds the reference for the editor's queries) and typed nothing, so `discharge` found no
solved type at the name's span. A mention now also records the type the name is bound to. It
adds no obligation, so nothing the solver decides changes; the two readers of that table are
`discharge` and the type-at-a-position query.

**A member of a sibling file with no `.vlt.sig`.** The source fallback gave the arity and
fallibility of a sibling's top-level functions only, so `(book.at 9 else 0)` on a type declared
in the next file was `VLT0704` until `voltaic sig --emit` had been run. `unpublished_members`
now reads the same sources (the ones with no sidecar), attaches their members the way a build
does, and records each method's written `Result<..>` or `Option<..>` under `Owner::name`: the
same rows the sidecar's `Owner.name method` lines give, so writing the sidecar later changes
nothing. Fixtures: `tests/run/else_in_string_hole.vlt`, and `ledger.vlt` with `reader.vlt` under
`tests/sibling_without_sidecar/`.

### 10.20 The gate crosses the crates.io boundary (Industrial/voltaic#533)

§10.12's gate stopped at the crate: a dependency had no row, so `--deny panic` said nothing
about code the crate called. #533 leaf 1 measured what `voltaic lift` makes of five real
dependencies (doc 144 §6): every file round-trips, and 94% of the code stays Rust. The owner
ruled on 2026-12-31 to continue to leaves 2 and 3 for 4.0.0 regardless, on the reasoning that
a gate which refuses what it cannot read is honest even when it refuses almost everything,
and that widening the lifter (doc 144 §6.4) then shrinks the refusals without changing the
gate.

```
$ voltaic sig --deny panic --closure crates/voltaic-cli/tests/closure/mixed/Cargo.toml \
    --vouch crates/voltaic-cli/tests/closure/vouch.txt crates/voltaic-cli/tests/deny/pure.vlt.md
1 file(s): no definition carries panic
closure: panicky 0.2.0: lifted 1 file(s) into …/certificates/panicky-0.2.0-879c85a3a39e6236
panicky 0.2.0 src/lib.rs: `first` has panic, which `--deny` refuses
panicky 0.2.0 src/lib.rs: `three` has a row Voltaic could not read: it calls the macro `sum!`, whose expansion Voltaic does not read
panicky 0.2.0 src/lib.rs: `macro_rules! sum` has a row Voltaic could not read: it is kept in a `rust` block, which Voltaic does not read
closure: tinydep 0.1.0 (default, fast): lifted 1 file(s) into …/certificates/tinydep-0.1.0-9bcec18655aabfbb
vouched: tinydep 0.1.0 src/lib.rs: `unsafe fn read_raw`: it reads the one pointer its caller hands it, and performs no IO and no panic (…/vouch.txt:3)
closure: 2 package(s) checked
error: 3 item(s) in the dependency closure carry an effect `--deny panic` refuses, or have a row Voltaic could not read
```

**The closure.** `--closure <Cargo.toml>` asks `cargo metadata --offline` for the resolved
graph and walks it from the root along the normal dependencies, the code that runs in the
built crate. Build and dev dependencies and procedural macros run only while building and
are left out. Each package is read with its version and the features cargo enabled for it,
from every `.rs` file under its library's source directory.

**Lifting and inference.** The command line lifts each file with `voltaic_lift::lift`, round
trip included, because `voltaic_lift` links `syn` and `voltaic-driver` must not. The driver's
`certify` (`crates/voltaic-driver/vlt/certificate.vlt.md`) parses the lifted text and runs
Lattice over it as `--deny` does over a crate's own file. Each definition becomes an item
with its row, and the row gains the `panic` of `panic!`, `assert!`, `unreachable!`, `todo!`
and `unimplemented!` and the `io` of `dbg!`, which §10.9's walker does not count.

**Unknown.** An item whose row Voltaic cannot read is *unknown*, and an unknown item fails
every `--deny`, since an unread row could hold any effect. An item is unknown when:

- it is a top-level `rust` block that runs code: a function, an `impl`, a `macro_rules!`, an
  `extern` block (FFI), or a type with a derive outside the nine standard ones. A block of
  comments, attributes, a type, an import, a `mod x;`, a `const` or a `static` runs none;
- its body holds a `rust` block (§10.12's first blind spot, now refused instead of passed);
- it calls a macro outside the standard macro table, whose expansion is not read;
- it calls through a trait object, which shows as `dyn` in its signature, or through a
  function passed to it, which shows as an effect variable in its row;
- its file does not lift, or its lifted form does not build back to the same Rust, in which
  case the whole file is one item, `file src/x.rs`.

**The cache.** A certificate is one text file, `voltaic-certificate 1`, one line per item,
under `<target>/voltaic/certificates/<package>-<version>-<key>/`, with the lifted `.vlt` beside
it so a reviewer can read what was inferred. The key hashes the package, its version, its
features, every source file's path and text (a path dependency edited without a version bump
is lifted again) and the compiler's fingerprint. `--cache <dir>` puts it elsewhere. A
certificate that does not read back is a miss.

**Vouching.** `--vouch <file>` names items a human has reviewed, one per line:
``<package> <version or *> `<item>` <reason>``, with `#` opening a comment line. The item is
written as the refusal names it. A vouch covers an unknown item only: it is a claim about code
Voltaic could not read, never an override of a row it did infer, so `first`'s `panic` above
stays refused. Each vouched item is printed with its reason and the vouch's line, so the
output is the review record. A vouch with no reason is refused, and one that matched nothing
is reported, so a stale file does not go unnoticed.

**What it does not do.** The gate is over the whole closure, not the items the crate
reaches: a kept item nothing calls still fails it, the conservative direction. §10.9's other
blind spots, methods on a value received from elsewhere and crates outside the `io` table,
apply to lifted code as to written code. A module the crate reaches through `#[path]` outside
its source directory is not read. Lattice's own row still does not count `panic!` in a
crate's written code; only the certificate adds it. Fixtures: `crates/voltaic-cli/tests/closure/`
(vendored `tinydep` and `panicky`, read through `app` and `mixed`) with `closure.rs`, and
`crates/voltaic-driver/tests/certificate/` with `certificate.rs`.

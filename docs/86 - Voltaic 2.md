# Voltaic 2 — Specification

Status: normative for the language. Supersedes `docs/01 - Voltaic.md` where the two
disagree; doc 01 stays as the record of generation 1 and is not edited.

**The name does not change.** The language is Voltaic. What changes is its
generation — `Voltaic 1` is the surface plans 01–91 built, `Voltaic 2` is the
surface this document specifies — and the thing inside it that is new.

**Lattice** is that thing: the solver. One crate, `voltaic-lattice`, holding a type
engine, an effect-row engine, a mode engine and a refinement engine. The language is
Voltaic; Lattice is how it knows what it knows. Every deletion in this document is
paid for by Lattice, and §2 is the measurement that bought it.

---

## 1. What generation 2 is

Voltaic 1 was a **re-spelling**: a Haskell-shaped surface whose lowering was
determined by source text alone, because doc 02 §12.4 permanently declined a type
checker and doc 03 §2 clause 1 made type-freedom an admission test. Every construct
it shipped was syntax over Rust's own semantics.

Voltaic 2 reverses exactly one of those four admission tests and keeps the other
three. It does so because the re-spelling has been measured to exhaustion, and the
measurement says there is nothing left to re-spell.

### 1.1 The number that forced this

Measured 2026-11-13 over the whole self-hosted compiler — 13 crates, every `.sdx`
against the `.rs` it generates, comments stripped from both sides so the comparison
is code against code:

| | Voltaic 1 source | Generated Rust | Ratio |
|---|---:|---:|---:|
| lines | 11,668 | 18,013 | **1.544×** |
| tokens | 129,939 | 153,167 | **1.179×** |
| characters | 434,662 | 435,454 | **1.002×** |

The line saving is real. The character saving is **two parts in a thousand**, which
is noise. Repeated over the 43-program example corpus it is 1.290× / 1.197× /
1.045× — same shape, same conclusion.

What that gap says is precise and not a matter of taste. Voltaic 1 deletes
**punctuation and layout** — braces, semicolons, `fn`, `let`, closing-brace lines —
and deletes them well. It deletes almost no **information**, because the information
is types: `&'a str`, `Option<char>`, `impl Fn(char) -> bool`,
`Result<i32, String>`. Those characters are 82% of what is left, and **no
re-spelling removes them. Only knowledge removes them.**

Two further measurements from the same sweep, both of them symptoms of the same
cause:

- **8.7% of all source lines are standalone type-signature lines** — 1,132 of 13,043
  across 122 files. Every definition writes its own name at least twice.
- **74 keywords and 128 graded grammar rows** buy the 1.179×. Doc 03 is 2,283 lines
  of surface design. The exchange rate is poor and it is poor *structurally*, not
  because any individual construct was a mistake.

### 1.2 The register predicted this, in writing

`docs/04 - Voltaic Plan of Plans.md`, under *What this milestone does not claim*,
says it outright:

> It does not reach 10/10 on the axis it is named for, and should not try. A score
> that high requires inference, higher-kinded abstraction or effect tracking, each of
> which needs the checker doc 02 §12.4 forbids — so the honest ceiling under the
> constraint is **8–9**, and the constraint is worth more than the tenth point. Doc
> 02 §12.4 stays.

Generation 2 agrees with every clause of that paragraph except the last sentence, and
agrees with it for the reason the paragraph gives: inference and effect tracking *are*
what the remaining distance costs. The question the paragraph leaves open is whether
the tenth point is worth the constraint, and §1.1 is the answer — the constraint was
worth more than the tenth point when the price was the tenth point. The price is
actually **1.002× in characters**, which is the whole of the terseness claim.

The same document, two paragraphs later, names the re-cut this generation takes and
leaves it to a later row:

> the constraint is stated broadly enough to read as forbidding all static analysis,
> where what it means to forbid is a *type* checker and a *borrow* checker.

Plan 92 is that row. It is the only reversal in this generation, and `docs/90 - 92 -
The Charter Reversal.md` carries the argument in full.

### 1.3 What does not change

Six commitments carry forward unaltered, and they are the reason this is a generation
of Voltaic rather than a different project:

1. **The output is ordinary Rust**, human-facing, with comments preserved as trivia.
2. **rustc is the final authority on codegen, borrows and monomorphisation.** Lattice
   infers; rustc confirms. A program Lattice accepts and rustc rejects is a *Lattice
   bug*, reported as one.
3. **No standard library.** crates.io is the answer to "where is the `Vec`". The one
   addition is the `io` effect's primitives, and §7.4 bounds them.
4. **No implied dependency.** A construct's lowering names nothing outside `core`,
   `alloc` and `std`.
5. **Semantics-preserving, never a silent clone.** Mode inference chooses *which*
   borrow; it never inserts a copy to make a program type-check. §6.5.
6. **Hygiene is reserved.** Generated identifiers carry a reserved prefix and user
   identifiers may not. The prefix changes from `__rdx_` to `__vlt_` — see §9.2.

### 1.4 What this document is not

It is not a tutorial, not a migration guide and not a plan. The migration is
`docs/MIGRATION.md`; the surface rationale, construct by construct, is `docs/87 -
Voltaic 2 Surface Design.md`; the work is `docs/89 - Voltaic 2 Plan of Plans.md`.

---

## 2. The admission test, generation 2

A construct is admitted if and only if it satisfies all four. **Clause 1 is the
reversal; clauses 2–4 are doc 03 §2's, unchanged in wording.**

1. **Solver-determined.** Its lowering is determined by the source text **and the
   judgement Lattice infers for it**. Where two Rust shapes are possible, either the
   user's syntax selects between them or the solver does — and when the solver does,
   it must be able to *print the choice it made* (§8.1). A construct whose lowering
   cannot be explained to the author is not admitted.
2. **No implied dependency.** Its lowering names nothing outside `core`, `alloc` and
   `std`.
3. **Semantics-preserving.** It does not alter Rust's ownership, borrowing,
   mutability or evaluation-order semantics, and never inserts a clone.
4. **Reachability-positive.** It either adds expressiveness or closes a gap in the
   set of Rust constructs a Voltaic program can express.

And one clause that is new, because the reversal creates the failure mode it guards:

5. **Decidable, or diagnosed.** Every inference this surface depends on terminates
   on every input. Where a judgement is not decidable in general, the admitted
   fragment is stated in this document and anything outside it is a **diagnostic, not
   a hang**. §7.3 states the refinement fragment; §5.4 states the row fragment.

The three corollaries of doc 03 §2 are replaced by these:

- **Every check rustc can make, rustc still makes.** Lattice does not re-implement
  borrow checking, exhaustiveness checking or monomorphisation. It infers *what to
  write down* and emits Rust that says it explicitly.
- **Ownership stays explicit — in the output.** The emitted `.vrs` carries every
  `&`, `&mut` and lifetime in full. What the author stops writing, the emitter starts
  writing. §6.6.
- **Inference is never invisible.** `voltaic sig` prints the inferred judgement of
  anything; the formatter maintains a sidecar; the LSP shows it inline. §8.

---

## 3. The judgement

Every expression in Voltaic 2 has a three-part judgement:

```
τ ! ε @ μ
```

- **τ** — the type. Rank-1 Hindley–Milner with row polymorphism over records and
  effects. Inference is complete and decidable; there are no higher-rank types and
  no impredicativity, which is what keeps it so.
- **ε** — the effect row. A finite set drawn from a closed effect alphabet (§5.1).
  The lattice is the subset lattice; join is union.
- **μ** — the mode. One of `shared ⊑ unique ⊑ owned`, a three-element chain (§6.1).

Lattice solves τ by unification, and ε and μ by **least fixed point**: each binding
gets the smallest point in each lattice that all of its uses permit. "Smallest" is
defined by the orderings in §5.2 and §6.1 and is a property of the lattice, not a
heuristic — which is what makes the result stable under edits that do not change
uses.

A judgement is written in source only where it cannot be inferred or where the author
chooses to pin it:

```
parse_it s = s.parse : i32 ! fail String
```

`:` ascribes τ. `!` ascribes ε. `@` ascribes μ. All three are optional and all three
are checked, never trusted.

---

## 4. Types

### 4.1 Inference, and where an annotation is required

No definition carries a signature line. The signature of every definition is
inferred and recorded in a sidecar (§8.2).

An annotation is **required** in exactly three positions, and the list is closed:

| Position | Why |
|---|---|
| A `class` requirement | the requirement *is* the contract; there is nothing to infer it from |
| A numeric literal whose width is unconstrained by any use | HM would default, and a silent default to `i32` is the kind of invisible choice clause 1 forbids |
| An `extern` boundary — `rust` blocks, FFI, and anything `pub` whose inferred type the author wants frozen | §8.3 |

**Amended 2026-12-12 (#314): four positions became three.** The fourth was *a
container whose element type is used but whose container is not determined*
(`[c \| c in xs] : Set`), because `collect`'s target was genuinely ambiguous. A
comprehension's brackets now choose it: `{c | c in xs}` collects into a `BTreeSet`,
`{k: v | …}` into a `BTreeMap` (the owner's ruling of 2026-12-09: ordered iteration
keeps printed output deterministic), and a `[…]` bound to a name with no ascription
into a `Vec`. Unlike the numeric default this is not invisible: the brackets are the
choice, and the emitted Rust writes it down (`Vec<_>`, `BTreeSet<_>`). An ascription
is still legal and overrides the default (`{c | c in xs} : HashSet i32`). A `[…]` in
any other position — an argument, a function's result — still takes its container
from that position, as it always has.

Everywhere else an annotation is legal and is checked. Nowhere else is it required.
`voltaic check --require-signatures` promotes every `pub` definition's inferred type
to a required annotation, for crates that want the stricter discipline; it is off by
default and `docs/98 - 100 - The Signature Sidecar.md` argues why.

### 4.2 Declarations

```
data Point { x f64, y f64 }
data Shape = Circle f64 | Square f64
data Tag String
```

Field and payload types are written by **juxtaposition**: `x f64`, not `x : f64`.
The `:` is freed for ascription, and the token it cost is the one measured in §1.1 as
the largest per-field cost in generation 1.

A `data` with one unnamed field is generation 1's `newtype`: single-field,
`#[repr(transparent)]` inferred, no keyword. A `data` with variants is an `enum`. A
`data` with named fields is a `struct`. One keyword, three Rust shapes, chosen by the
shape of the declaration rather than by a word.

### 4.3 Derives are computed

`deriving (…)` is not written. Lattice computes the derivable set from the fields:
`Debug`, `Clone`, `Copy`, `PartialEq`, `Eq`, `PartialOrd`, `Ord`, `Hash` are derived
for every `data` whose fields all support them, and emitted into the `.vrs` as an
ordinary `#[derive(…)]` list.

Opt out by name, because move semantics are sometimes the contract:

```
data !Copy Token { kind TokenKind, span Span }
```

A name in no derivable set — a user's own trait, a proc-macro derive from a
dependency — is written where it always was, as an attribute:

```
#[derive(serde::Serialize)]
data Config { root String }
```

This is clause 2 holding: Lattice derives only what `core` can derive, and anything a
crate provides stays the crate's business.

### 4.4 Error types are `data`

Generation 1's `errors` declaration — its only construct emitting more than one Rust
item — is deleted as a construct and kept as a *shape*. A `data` whose variants carry
a trailing string literal is an error type:

```
data ConfigError
  = Missing (key String)            "missing key: {key}"
  | Invalid (v String) (line u32)   "invalid value {v} at line {line}"
  | Closed                          "closed"
```

`Display` and `Error` are derived from the strings by the same rule as §4.3, and
`From` conversions are derived from the effect row rather than declared: a `fail
ParseIntError` raised inside a `fail ConfigError` context converts if a `From` exists
and is a diagnostic naming both types if it does not. Generation 1's `from … as …`
row is therefore deleted too.

### 4.5 Optionals

`?T` is `Option<T>`. `?` alone is the absent value:

```
data User { profile ?Profile }
empty = ? : ?User
```

`?T` is not merely sugar — §5.3 makes absence an *effect*, which is what deletes
optional chaining as a construct. §5.6 records what that costs.

---

## 5. Effects

### 5.1 The alphabet is closed

| Effect | Means | Lowers to |
|---|---|---|
| `fail E` | may raise an `E` | `Result<_, E>` and `?` at every call site |
| `none` | may be absent | `Option<_>` and `?` |
| `async` | suspends | `async fn` and `.await` at every call site |
| `io` | performs I/O | nothing — a marker, §7.4 |
| `mut ρ` | mutates the region ρ | `&mut` on the relevant binding |
| `panic` | may panic | nothing — a marker, propagated for lint purposes |
| `diverge` | may not return | `!` where Rust can express it |

**Seven effects, and the set is closed by this document.** A closed alphabet is what
makes row unification decidable and what makes clause 5 satisfiable; it is also the
whole of what §5.6 gives up.

### 5.2 The lattice

The effect lattice is the subset lattice over the alphabet. `{}` is bottom, the full
set is top, join is union, and `ε₁ ⊑ ε₂` iff `ε₁ ⊆ ε₂`. A function's row is the join
of its body's rows minus what its body discharges. `fail` is parameterised by its
error type, and two `fail`s join by `From`-convertibility or diagnose.

Inference runs **upward**: a body that calls something fallible is fallible.
Discharge runs **downward**: `else` removes `fail` and `none` from the row of the
expression it guards.

### 5.3 Propagation is implicit, discharge is explicit

There is no `?`, no `try`, no `catch`, no `await`, no `.map_err` and no `do`.

```
parse_it s = s.parse : i32 ! fail String

attempt x y = parse_it x + parse_it y        # row: fail String — propagated
fallback s  = parse_it s else 0              # row: {} — discharged
reason s    = (parse_it s).show else e -> e  # discharged, error bound
first_name u = u.profile.name                # row: none — optional chaining
```

The fourth line is the clearest statement of what the row buys. `u.profile` is
`?Profile`, so the `none` effect enters the row and the field access after it is
ordinary; the result is `?String`. Generation 1 needs a `try` block, two `&`s, two
`.as_ref`s and two `?`s for that line, and `examples/fallible.sdx` spends 30 lines of
comment explaining why.

Discharge forms, and they are the complete set:

| Form | Discharges | Notes |
|---|---|---|
| `e else v` | `fail`, `none` | `v` is the fallback value |
| `e else x -> body` | `fail` | `x` binds the error |
| `e.must` | `fail`, `none` | panics; adds `panic` to the row; lint-flagged (§8.4) |
| `~e` | all of `fail`, `none` | **reifies** the row into a value — `Result`/`Option` as data |
| a `test` block | `fail` | a failing row fails the test |
| `main` | `fail` | lowers to `fn main() -> Result<_, _>` |

`~` is the operator that makes an effect first-class again, and it exists because a
program sometimes needs to *hold* a failure rather than handle it —
`examples/fallible.sdx`'s `print_outcome` takes a `Result` as an argument, and
without `~` that function cannot be written.

### 5.4 The decidable fragment

Row unification over a closed finite alphabet with `From`-convertibility on `fail`'s
parameter is decidable, and the termination argument is the finiteness of the
alphabet: a row is a subset of a seven-element set, so the ascending chain condition
holds and the fixed point is reached in at most seven iterations per binding.

Effect **polymorphism** is admitted in one form only: a higher-order parameter may
carry an effect variable, so `map` over a fallible function is expressible:

```
map f xs = [f x | x in xs]    # row: ε where ε is f's row
```

Effect variables are rank-1, like type variables, and for the same reason.

### 5.5 `async` has no executor

Unchanged from generation 1, and for generation 1's reason: every joining form is
runtime-crate-provided, so shipping one would violate clause 2. `async` is inferred
and lowered; `tokio::spawn` is the author's dependency and always was.

### 5.6 What the row costs, stated once

Two regressions against generation 1, both real and both documented rather than
argued away:

**General monadic comprehension is lost.** Generation 1's `do .and_then` works over
*any* type with an `and_then`-shaped method, including one defined in the author's
own crate with no relation to `std`. That construct is the single best piece of
design in generation 1 — it was declined for the whole of the project's life as
*"must choose `flat_map` versus `and_then`"*, carrying the only reopening venue in
`docs/DECLINED.md`, and plan 86 lifted it with the argument written down. The effect
row's alphabet is closed, so it cannot subsume it. In Voltaic 2 a user monad is
chained explicitly:

```
doubled = (Tally { value 5 }).and_then (n -> Tally { value (n*2) })
```

For a two-row chain this is terser than the block. **For a five-row chain over a user
type, generation 1 is terser, and this document does not pretend otherwise.** The
venue for reopening is a `with M` block modifier that names the type rather than the
method; `docs/93 - 95 - Effect Rows.md` §6 holds the sketch and the reason it is not
in this generation.

**Corrected 2026-11-30: the venue is specialised classes, not `with M`.**
`docs/103 - 105 - Specialised Classes.md` reopens this loss with a user-declared
`class Monad m` over a `* -> *` constructor, specialised before emission into one
monomorphic `__vlt_` function per constructor, and a plain `do` that resolves to the
author's own instance. Every copy is monomorphic, so §3's rank-1 inference is not
widened. The `with M` sketch above was not taken, for two reasons. `with` is already
spent: `with v = e` is doc 30 §3.3's callback bind (`try_draw` in
`crates/voltaic-parser/vlt/parser.vlt.md`), so `with M` would have been a second meaning
for one keyword, told apart by the token after it. And `with M` had the solver choose
among `and_then`, `flat_map` and `bind`, where an instance lets the author say which —
its `bind` member and its `#[voltaic::lowering(..)]` attribute are the lowering. So
the five-row chain is terse again over any type its author gives an instance, and
`do .method` is unchanged beside it. Of the two regressions this section states, this
one is closed; the next stands.

**Nested optionals flatten.** Doc 01 §13.1 deliberately does not flatten
`Option<Option<T>>`, and generation 1 honours it because `?` does not flatten. An
effect cannot nest — that is what being an effect means — so
`u.profile.nickname` where `nickname` is `?String` yields `?String`, not
`?(?String)`. The nested shape is recovered with `~`:

```
nickname_of u = ~u.profile.nickname          # ?(?String)
```

The terser spelling is now the lossy one, which is the wrong way round and is the
price of the row. It is recorded here, in `docs/DECLINED.md` once plan 104 rewrites
it, and in `docs/MIGRATION.md` as a **manual** migration class.

---

## 6. Modes

### 6.1 The chain

```
shared  ⊑  unique  ⊑  owned
  &T        &mut T       T
```

Every binding carries a mode variable. Uses impose constraints — a read requires at
least `shared`, a write at least `unique`, an escape past the frame requires
`owned` — and Lattice assigns the **least** mode satisfying all of them. Three
elements, so the solve terminates in at most two iterations per binding.

### 6.2 What is deleted

`&`, `&mut`, `'a` and every other lifetime, `.clone()`, `Box::new`, `Rc::new`,
`.as_ref`, `.to_owned`, `.borrow`. None of them is written in Voltaic 2 source. All
of them appear in the emitted `.vrs`, in full.

```
# Voltaic 1
peek : &self -> Option<char>
peek self = self.src |> .get (self.pos .. .len self.src) |> .unwrap_or "" |> .chars |> .next

# Voltaic 2
peek self = self.src.get(self.pos .. self.src.len).unwrap_or("").chars.next
```

### 6.3 Lifetimes

Lattice does not infer lifetimes. It emits **elided** lifetimes and lets Rust's own
elision rules and borrow checker resolve them, because those rules are already
complete for the shapes Lattice emits — a function whose parameters and return are
all borrows from `self` elides, and one that returns a borrow from an unrelated
parameter is exactly the case where elision fails and Lattice must name the
parameter. In that case the emitter introduces `'__vlt_a`, `'__vlt_b`, … in
parameter order. The author never writes one and never reads one unless they open
the `.vrs`.

### 6.4 Regions

`mut ρ` in a row names the *region* mutated, where a region is a root binding. Two
`mut` effects over distinct regions commute and may be reordered by neither Lattice
nor rustc — Lattice does not reorder anything — but they are known not to alias,
which is what lets a function mutate two of its parameters without the author
writing `&mut` twice.

### 6.5 No silent clone, and this is clause 3

If no mode assignment satisfies every use, **Lattice emits a diagnostic naming the
conflicting uses**. It does not insert `.clone()`. A clone is an author's decision
about cost and is spelled:

```
b = a@clone
```

`@` is mode ascription; `@clone` is the only mode that allocates and it is the only
mode an author writes by hand in ordinary code. `@owned`, `@shared` and `@unique`
exist for pinning and are checked like any other ascription.

This is the single most important paragraph in §6. Implicit cloning was
*non-negotiably* declined in doc 01 §25.1 and remains so. The reversal in §2 is about
clause 1 and clause 1 only.

### 6.6 The output carries everything

A `.vrs` is fully annotated: every signature written out, every `&` and `&mut`
present, every lifetime that elision does not supply named. This is deliberate and it
is what keeps rustc the authority — rustc is type-checking a program that states its
own types, not re-deriving Lattice's reasoning. It is also what makes the `.vrs`
reviewable, which doc 02 §10.1 required of generation 1 and this document keeps.

---

## 7. Refinements

### 7.1 The one addition beyond Rust

A parameter may carry a predicate:

```
head (xs [a] where xs.len > 0) = xs.0
get  (xs [a]) (i usize where i < xs.len) = xs.i
```

The predicate is checked at every call site at compile time and **erased** at
runtime. `head []` does not compile. There is no runtime check, no panic branch, and
no `Option` in the return type — which is why this is the only feature in this
document that makes a program smaller by deleting work rather than by deleting
syntax.

### 7.2 Why this and nothing else

Clause 4 asks what a construct adds. Everything else in generation 2 deletes tokens
for behaviour Rust already has; refinements are the only construct that lets a Voltaic
program state something Rust cannot state at all. That is the whole of the
expressiveness case for the generation, and it is deliberately one feature rather
than several: dependent types, higher-kinded abstraction and const-generic arithmetic
are all **declined** for this generation, and `docs/87 - Voltaic 2 Surface Design.md`
§22 records each with a venue.

### 7.3 The fragment, and clause 5

**Refinements are experimental in 3.0.0** (Industrial/voltaic#500, doc 134 §6). They are
checked as this section describes. Until Industrial/voltaic#612 the check reasoned over
unbounded integers; it now accounts for overflow in Rust's fixed-width integers, and doc
134 §7 has the encoding. A refinement is erased, apart from the two run-time checks of doc
95 §10.13 and §10.14, so no generated Rust depends on such a proof.

Refinement predicates are admitted over **quantifier-free linear integer arithmetic
with the theory of arrays** — QF_ALIA — restricted to:

- integer-valued expressions over parameters, their fields, and `.len`
- comparison and the boolean connectives
- `.len` and indexing of built-in sequences and maps

> **Narrowed 2026-12-07 to QF_LIA plus `.len`** (Industrial/voltaic#30, the owner's
> decision on its question 2). Indexing — the "A" — is not admitted in generation 2: no
> proof target of doc 95 §3 needs it, and it goes to #134 with the rest of the wider
> fragment. The third bullet above therefore reads "`.len` of built-in sequences"; an
> indexed subterm is `VLT0801` like any other shape outside the fragment.

Nothing else. No multiplication of two variables, no quantifiers, no user function
calls in a predicate, no recursion. A predicate outside the fragment is **`VLT0801`:
refinement outside the decidable fragment**, naming the offending subterm and the
rule it broke.

This bound is the design's load-bearing honesty. Unrestricted refinement checking is
undecidable, and a compiler that hangs on a predicate is worse than one that refuses
it. The fragment is chosen so that the solver answers in bounded time on every input
this surface can express; `docs/95 - 97 - Refinements.md` §3 has the solver pin, the
timeout policy and what happens when the timeout fires (a diagnostic, never a pass).

### 7.4 The `io` effect's primitives

`io` is the one place a prelude exists, and it is three names: `say`, `ask`, `die`.
They exist because `io` must be *observable* in the row for the row to be worth
having, and because `println! \-> "#{x}"` was measured in §1.1's corpus as the
single most repeated token sequence in generation 1.

Everything else — files, sockets, time, randomness — is crates.io's, unchanged.
Three names is the whole of the prelude and this document closes the set.

---

## 8. Inference is never invisible

The reversal in §2 creates one genuinely new risk, and it is not a technical one: a
language with no written signatures has nowhere to anchor a type error, which is the
known failure mode of every language that inferred everything. Four mechanisms
answer it, and together they are the condition on which clause 1 was reversed.

### 8.1 Every solver choice is printable

```
voltaic sig crates/voltaic-lexer/vlt/cursor.vlt.md
voltaic sig --why peek          # why `shared` and not `unique`
```

`voltaic sig` prints the inferred judgement of every definition in a file. `--why`
prints the constraint set that produced a mode or a row, naming the use that forced
each bound. A solver choice that cannot be explained this way is a bug in Lattice, not
a fact about the program.

### 8.2 The sidecar

The formatter maintains `<file>.vlt.sig` beside every source file: one line per
`pub` definition, carrying its inferred judgement. It is **generated, committed, and
diffed** — which is what turns an inferred API into a reviewable one. A change to a
`pub` definition's inferred type shows up as a one-line diff in review.
`docs/98 - 100 - The Signature Sidecar.md` is the whole design.

### 8.3 The sidecar is the published API

Cross-crate inference does not happen. A crate's `pub` surface is its sidecar, and a
downstream crate type-checks against that file, not against the upstream source. This
is what keeps separate compilation working and it is the reason the sidecar is
committed rather than cached.

A sidecar that disagrees with the source is **`VLT0901`**, with the fix named:
re-run the formatter. A sidecar whose published types *narrow* is a breaking change
and `voltaic sig --semver` says so *(corrected 2026-12-07: written here as
`voltaic check --semver`; the flag shipped on `sig`, beside the sidecar it reads,
and the owner kept it there — Industrial/voltaic#33 Q1, doc 98 §10.15)* — a thing Rust cannot do at all, and the one
place where inferring the API is better than writing it.

### 8.4 Lints survive

`.must` is lint-flagged exactly as generation 1's `unwrap` discouragement flagged
`.unwrap`, by name and without types. `#[voltaic::allow(must)]` is consumed by the
emitter and never reaches rustc.

### 8.5 A tree is generated in one command

```
voltaic gen <src> <out> [--check] [--rustfmt] [--plain]
voltaic gen --workspace [--check] [--rustfmt] [--plain]
```

`voltaic gen` transpiles a whole tree: every `<rel>.vlt` under `<src>` becomes
`<rel>.rs` and `<rel>.rs.map` under `<out>`, subdirectories mirrored, so `module`
declarations resolve through the ordinary `a.rs` + `a/b.rs` layout. `--workspace`,
run from anywhere inside a workspace, maps every `crates/*/vlt` to `crates/*/src`
and every `crates/*/tests/**/*.vlt` to the `.rs` beside it.

It runs in three passes, in this order, because §8.3 makes the order load-bearing:

1. **Sidecars.** Every source's `<file>.vlt.sig` is written first — what
   `voltaic sig --emit` writes — since a downstream crate resolves against its
   upstream's sidecars, not its source.
2. **Builds.** Each file is parsed, linted (warnings are printed, as `build`
   prints them) and emitted. The compile cache is bypassed: its key does not
   include upstream sidecars, so a cache hit could replay a stale resolution, and
   no `.voltaic-cache` is left in the output. *(Corrected 2026-12-18: the key now
   includes them, Industrial/voltaic#39 Q3. The bypass stays because a cache entry
   holds no lint warnings and the store lives in the output; doc 109 §5.3. Corrected again 2026-12-20: both are fixed and `gen` goes through the cache, Industrial/voltaic#570.)* An output whose bytes would not
   change is **not rewritten**, so its mtime is stable and cargo rebuilds nothing
   downstream of it.
3. **Sweep.** A `<rel>.rs.map` whose `<rel>.vlt` is gone is removed with its
   `<rel>.rs`, as is a `.vlt.sig` with no `.vlt`, and any directory that leaves
   empty. **Only an output with a map beside it is ever removed**, so a
   hand-written `.rs` is never touched. For the same reason, an in-place
   `tests/` source whose `.rs` exists without a map is refused rather than
   overwritten.

`--check` writes nothing. It exits 1 and lists every path as `stale:`,
`missing:` or `orphaned:` if any pass would change anything, sidecars included,
and exits 0 otherwise.

`--rustfmt` pipes each output through `rustfmt --edition 2024`, run from the
output's directory so the nearest `rustfmt.toml` applies, and **re-aligns the
map** rather than leaving it pointing at the unformatted text: non-whitespace
characters are matched between the two texts, resyncing across the commas and
parentheses rustfmt inserts or removes, and each formatted line takes the origin
of the first original character on it. The re-alignment is per line, like the map
itself; a formatted line with no matched character is recorded as synthetic, so it
declines to resolve rather than resolving wrongly.

### 8.6 cargo's errors are reported against the `.vlt`

```
voltaic cargo-check [--plain] [cargo check arguments…]
```

`voltaic check` compiles one file with bare rustc; a tree written by `gen` is
compiled by cargo, whose errors would otherwise point at generated `.rs`.
`cargo-check` runs `cargo check --message-format=json <arguments…>` in the
current directory, keeps each `compiler-message` at level `error` or `warning`,
and remaps its **primary span** through the `<file>.rs.map` beside the generated
file, rendering the result with the same renderer as every other command.
`--plain` is the only argument it keeps; everything else is forwarded in order.
cargo has no `--plain`, so the two cannot collide.

Paths are resolved in two steps. cargo's `file_name` is relative to the
workspace root, so it is joined to the **nearest ancestor of the message's
`manifest_path`** under which it exists, falling back to the current directory.
The map header's source path is whatever `gen` recorded — workspace-relative
under `--workspace` — so it is joined to the **nearest ancestor of the generated
file** under which it exists, then tried against the current directory. A file
with no map, or a map whose source cannot be found, is reported against the Rust
file, unremapped; a line the map records as synthetic is reported against the
Rust file with a note saying so. A span inside a `rust` hatch lands on the
hatch's first line, because every line of a hatch maps there. The column is
clamped to the line.

The exit code is **cargo's own** — 101 for a compile error — not a flat 1. cargo's
own stderr lines (`error: could not compile …`) follow the diagnostics, its
indented progress lines dropped; when there was no compiler message at all, its
stderr is forwarded whole, so a manifest error reads exactly as cargo wrote it.

### 8.7 A model is emitted for an outside checker

**Removed at 3.0.0 (Industrial/voltaic#500).** `voltaic lean` emitted a Lean 4 model of
the pure fragment of one file (Industrial/voltaic#65). The model was generated, but
every theorem about it was stated and proved by hand, and the owner's rule for proof
tooling is that it costs the author nothing. The command, the `voltaic-lean` crate, its
proofs and the `:lean-check` gate are gone; `docs/DECLINED.md` has the row. The section
number is kept so that §8.8 onwards do not move.

### 8.8 A generation is crossed in one command

```
voltaic migrate [--dry-run] [--simplify] <file-or-dir>…
```

`migrate` rewrites generation-1 source as generation 2 in place, and proves each
rewrite before it writes it (plan 103, `docs/101 - 103 - The Generation
Migrator.md`; Industrial/voltaic#35). Every `.vlt` and `.sdx` under the paths is
classified `auto`, `review` or `manual` by construct, with string literals
blanked so a construct a string only *names* is not counted. Each finding that is
not `auto` is printed with its line.

- A **`manual`** file is refused and left untouched. The count of outstanding
  `manual` files is the number doc 89's milestone 17 asks to reach zero.
- Otherwise the file is parsed, rewritten (one transform per deletion of row 99,
  then the canonical form `voltaic fmt` prints) and **gated before it is
  written**: the rewrite must be a formatter fixpoint, and its generated Rust must
  be byte-identical to the original's. The original's Rust comes from the tree's
  compiler when it can read the original, and otherwise from the `.xrs` or `.vrs`
  recorded beside it; with neither, the file is refused.
- A file whose Rust is identical but whose inferred signature changes is written
  and reported for review: one of the two spellings' inference is wrong, and that
  is a Lattice bug a reviewer has to see (plan 103 §10.15). A committed
  `.vlt.sig` beside it is regenerated.
- A `.sdx` is written as the `.vlt` beside it and then removed.

`--dry-run` classifies and writes nothing, and exits 0. Otherwise the exit is 1
when any file was refused. `--simplify` is pass 2 (plan 103 leaf 7): it tries each
signature line on its own and keeps it deleted only when the file's generated Rust
is byte-identical and a formatter fixpoint without it, moving an `export` to the
first equation, and it reports how many were load-bearing. `--review <file>` writes
a checklist of every non-`auto` finding, one `- [ ]` line each.

Until the release that removes it, `build` and `check` print a deprecation note
for a `.sdx` input naming `voltaic migrate` and that release, **2.1.0**.

### 8.9 A project starts in one command

```
voltaic new <dir>
```

`new` writes a Cargo project whose sources are `.vlt` into `<dir>`, which must be
missing or empty (Industrial/voltaic#37). The project is named after the
directory's last component, and that name must be a Cargo package name. Doc 01
§27 declined `new` because `cargo new` makes a crate; this one exists because
`cargo new` cannot make a crate that compiles `.vlt`. Cargo owns everything after
it, and `init` stays declined.

The template is `crates/voltaic-cli/template/`, kept as files and embedded in the
binary one by one: `Cargo.toml` (from `Cargo.toml.in`), `build.rs`, `src/main.rs`
and `src/app.vlt`, a handler with its tests. It has two placeholders, `{{name}}`
and `{{voltaic_version}}`; the second pins `voltaic-driver` and `voltaic-diag` to
the compiler's own version, exactly. `crates/voltaic-cli/tests/new_project.rs`
creates the project and runs `cargo test` and `cargo run` in it on every CI run,
with both crates patched to the tree, so the template cannot rot.

A template is a project the user owns, so "no implied dependency" does not bind
its `Cargo.toml`: that rule governs what a *lowering* names. The id_effect
handler, capability and Layer template is Industrial/voltaic#614, after 3.0: the
owner's ruling of 2026-12-21 moved it out of #37, which closed with the plain
template, its CI test and the book chapter. `do` over `Effect`
(Industrial/voltaic#78), which it waited for, has landed.

The book's chapter is `www/src/tour/new-project.md`. Its first `bash` block is the
list of commands `new_project.rs` runs, read out of the page, so the chapter
cannot name a command that fails; its sample is the template's own `src/app.vlt`,
which `site.rs` accepts as a second gated corpus beside `examples/`. Generators
in id_effect that write `.vlt` are Industrial/id_effect#279.

### 8.10 An expression is answered by compiling it

```
voltaic eval [--load <defs.vlt>]… [--session <dir>] [--project <dir> | --no-project] <expr | ->
voltaic repl [--load <defs.vlt>]… [--session <dir>] [--project <dir> | --no-project]
```

`eval` prints one expression's judgement and value; `repl` reads inputs from
stdin and keeps earlier definitions in scope (Industrial/voltaic#40). Neither is
an interpreter, which `docs/DECLINED.md` declines: every input is compiled by
the normal pipeline and then by rustc, and the binary is run. An answer is what
the compiled program printed.

**One growing session.** A session is one `.vlt` file. Definitions (an equation,
a signature, `data`, `class`, `import`, an inline-Rust item) are appended at
module scope. A prompt value, `x = …`, is a local binding in the session's
`main`. The newest expression is bound last, and the binary reports only that
binding, so a `--load`ed file must not define `main` itself. A compile error is
reported against the session's source, where the newest expression appears as
`voltaic_value = …` (renamed `__vlt_value` before emission). Earlier prompt
values are **recomputed** on every input, not kept: a
value is a definition, and an effect in one (a `println!`) happens again each
time. Dynamic libraries per input were rejected: Rust has no stable ABI and no
unloading, and a value that cannot be serialised cannot cross a process anyway.

**What it prints.** The judgement in `sig`'s form, then `{:?}` when the type
implements `Debug`, otherwise the judgement alone. An expression has no name, so
it is printed as `-`; a prompt value is printed under its own name, and a
definition prints `sig`'s line for each function it defines. The type in an
expression's judgement is rustc's (`std::any::type_name`, paths shortened),
because Lattice leaves most expression types open; the row (`! io`) is
Lattice's. `Debug` is detected by rustc through a `__vlt_` helper trait with a
fallback, the "autoref" dispatch.

**Inside a Cargo project.** The nearest `Cargo.toml` above the working
directory (or `--project`) makes the session a cargo package that depends on
the project by path and copies its normal dependencies, so the session sees the
project's `pub` items and its dependencies. A private item is not reachable, and
neither is anything in a package with no library target: the session is a
second crate, and this is Rust's privacy, not a limit worth working around. A
virtual workspace manifest names no package, so the session starts outside it
and says so. `--no-project` opts out.

**Latency.** Stable rustc only, `-C opt-level=0`, incremental, with a session
directory that persists for the session (`--session` keeps it across `eval`
calls). No nightly and no Cranelift. `benchmarks/REPORT.md` has the figures.

**No new dependency reaches a user's `.vrs`.** The session crate and its
`crates/voltaic-cli/scaffold/eval.rs` are REPL scaffolding: they exist only
inside the session directory.

### 8.11 A definition has a content hash

```
voltaic hash [--emit | --check | --json | --normalised] <file-or-dir>...
```

`hash` prints one line per top-level definition, its name and `vh1:` with 64
hexadecimal characters of BLAKE3 (Industrial/voltaic#55). The hash is taken over
the normalised `.vlt` tree: spans, comments and layout are gone, local binders
including the implicit `it` are positions, `$` is plain application and an
imported name is the path it names. It covers, Merkle-style, the hashes of the
same-crate definitions the definition names. So renaming a local, a `voltaic fmt`
run or `voltaic migrate --imports` leaves it alone, and changing a literal moves it
and every definition that reaches it. A name from outside the crate enters by its
path text; nothing about the compiler enters at all.

`--emit` writes the lines to a `<file>.vlt.hash` sidecar beside each file and
`--check` fails naming each sidecar that is stale or missing. A hash is stable for
its tag and only for it: a change to the normalisation bumps `vh1` to `vh2`. Doc
114 is the full statement of the rules, and `crates/voltaic-cli/tests/hash/` the
fixture pairs that hold them.

### 8.12 A function has a skeleton

Industrial/voltaic#50. `voltaic build` writes `<file>.skel.json` beside the generated
Rust: for every function, the tree of binds, calls, branches, loops, closures and the
parts the compiler cannot see through, each with a `.vlt` span, taken after
specialisation. `voltaic explain <fn>` prints one, and `--json` prints it as data. It is
the sixteenth command because it answers a question neither `sig` (the type) nor `hash`
(the identity) answers: what a function does, in what order, through which callees. The
skeleton is never committed. Doc 120 is the schema and the corpus measurement.

### 8.13 Rust is lifted into Voltaic

Industrial/voltaic#57. `voltaic lift <file.rs>` writes Voltaic for a Rust file: to
standard output, or to `--out <file.vlt>`. It is the seventeenth command because it runs
the other way from every other one. It reads Rust with `syn` in a crate of its own,
`voltaic-lift`, so `voltaic-driver` and the seed never link a Rust parser. It lifts
literally, and doc 129–131 lists the fragment. Whatever it cannot write is kept verbatim
in a `rust` block and reported with its line and column as `VLT0197`. The lifted file is
then built in process, and each item's generated Rust is compared with the input's as
`syn` tokens. An item that differs is put back into a `rust` block, and the comparison
runs again until every item agrees. `VLT0198` reports a file whose round trip still does
not hold, and `--check` makes that an error. `VLT0199` is input that is not Rust.

---

## 9. Surface inventory

### 9.1 Keywords

```
data  class  where  pub  mut  test  loop  break  rust  else
```

**Ten.** Generation 1 has 74.

> **`self` left the list at #320, 2026-12-12.** A member's receiver is implicit: its
> fields are in scope by name, the whole receiver is `it`, and a signature writes the
> receiver as its type (`Self`, `&Self`, `&mut Self`, `mut Self`). `self` is `VLT0118`
> everywhere but an `import` and a `self::` path, and `voltaic migrate` respells it
> (`docs/MIGRATION.md` §3.11). The list read eleven, with `self`, until then. The
> lexer's own count is larger (38, `keyword_usage.rs`) for the reasons
> `docs/DECLINED.md` records under the keyword cull.

> **Correction, recorded rather than quietly fixed.** The design dossier that argued
> for this generation claimed ten and listed ten, omitting `break`. `break` is not
> optional — `loop` without it is a non-terminating construct, and the lexer's
> `eat_while` needs both. The count is eleven. This correction is kept here because
> `docs/04 - Voltaic Plan of Plans.md` rule 2 applies to specifications as much as to
> registers: correct stale labels in place, with the evidence.

Effect names (`fail`, `none`, `async`, `io`, `mut`, `panic`, `diverge`) are
**contextual**: they are only effect names after `!` in a row position, and `fail` is
a legal identifier everywhere else. `mut` is the exception and is a keyword in both
positions.

What each deleted keyword became is `docs/MIGRATION.md`'s table. The summary: control
flow collapses into the guard ladder and pattern rows; iteration into comprehensions,
iterator methods and `loop`/`break`; fallibility and asynchrony into the row; modules
into the manifest; `instance`/`newtype`/`deriving`/`errors`/`const`/`static` into
`data` and `class`.

### 9.2 Reserved spellings

| Spelling | Reserved for |
|---|---|
| `__vlt_` prefix on identifiers | generated identifiers. User identifiers may not use it. |
| `'__vlt_` prefix on lifetimes | emitted lifetimes where elision fails (§6.3) |
| `VLT####` | diagnostic codes |

The prefix changes from generation 1's `__rdx_`, and the lifetime and diagnostic
prefixes change with it. `rdx` is a fossil: it is the project's pre-rename
identity, and generation 1 carries it in every generated binder, every diagnostic
code and the string `RDX0101` in 61 UI fixtures. A generation that renames the file
extensions and nothing else would leave the fossil in the one place users read it.
`docs/91 - 93 - Extensions and Nomenclature.md` is the rename.

### 9.3 File extensions

| | Generation 1 | Generation 2 |
|---|---|---|
| source | `.sdx` | **`.vlt`** |
| generated Rust | `.xrs` | **`.vrs`** |
| source map | `.xrs.map` | **`.vrs.map`** |
| signature sidecar | — | **`.vlt.sig`** |
| content-hash sidecar | — | **`.vlt.hash`** |
| per-crate source directory | `crates/<c>/sdx/` | `crates/<c>/vlt/` |

`sdx` and `xrs` are fossils of the same rename as `__rdx_`: `.xrs` is `.rs` with a
letter in front and `.sdx` means nothing at all in a project called Voltaic. `.vlt`
and `.vrs` name the language and the language's Rust. Every touchpoint — 2,644
occurrences across the tree, 1,158 of them outside `docs/` — is enumerated in
`docs/91 - 93 - Extensions and Nomenclature.md` §3.

---

## 10. What is still unreachable

Generation 1 grades 8 Rust constructs `UNREACHABLE` in `docs/GRAMMAR.md`, each with a
fixture asserted to keep failing. Generation 2's effect on that list, predicted here
and gated by plan 104:

> **Corrected 2026-11-14, during plan 94 leaf 1, and the correction removes a row
> from this table.** The first row below claimed or-patterns become *reachable* in
> generation 2. **They are already reachable in generation 1, spelled `or`**:
> `crates/voltaic-ast/vlt/expr.vlt.md` line 85 is a single `case` arm whose body serves
> forty-odd patterns joined by `or`, and it lowers to Rust's `|` or-pattern with one
> body. What generation 1 cannot do is spell it `|`, because `|` is the guard token in
> that position.
>
> So the gap is **cosmetic, not expressive**, and `tests/unreachable/or_pattern.vlt`'s
> own comment — *"What has no spelling is Rust's binding case, where one arm body
> serves several patterns"* — is false. The fixture still fails, correctly, because it
> tests the `|` spelling; only the prose around it was wrong.
>
> This is precisely the failure plan 46 measured — **eleven of sixteen apparent gaps
> were the probe's own bug** — and precisely what `docs/102 - 104 - The Reference Docs
> Rewrite.md` §1.2 says to expect of this table. Two of the three closures below
> survive, not three. Row 104 regrades against fixtures rather than against this.

| Construct | Generation 2 |
|---|---|
| `\|` or-patterns | **already reachable in generation 1** as `or` — see the correction above. Generation 2 adds the `\|` *spelling*, which is a convenience and not a closure |
| `as` casts | **reachable** — `x : u8` is an ascription and the solver knows whether it is a coercion or a cast |
| `ref` / `ref mut` patterns | **reachable** — a pattern binding's mode is inferred like any other |
| Macro definitions | still unreachable; venue: a `macro` construct is declined for this generation |
| Macro invocation with a non-expression argument | still unreachable |
| `extern "C" fn` export | still unreachable; the `rust` block is the answer |
| `unsafe impl` / `unsafe trait` | still unreachable; the `rust` block is the answer |

**Two** of eight close as a *consequence* of the solver rather than as features —
`as` casts and `ref` patterns — which is clause 4 being satisfied by the reversal
itself. The third row was a miscount and the correction above has it. The remaining
five are unchanged and four of them have the same answer they always had: `rust`.

**This table is a prediction until plan 104 regrades `docs/GRAMMAR.md` against real
fixtures.** Generation 1's plan 46 measured that of sixteen apparent gaps in a
careless first pass, **eleven were the probe's own bug** — so a predicted grade here
carries exactly the weight of a prediction, and `docs/GRAMMAR.md` remains the
authority.

### 10.1 Corrected 2026-11-14, row 104 leaf 6: **zero** of eight close as a consequence of the solver

Appended rather than rewritten, per leaf 6. The table above says *"**Two** of eight
close as a consequence of the solver rather than as features — `as` casts and `ref`
patterns"*. Both rows are wrong, in **opposite directions**, and both were measured
rather than re-reasoned.

#### `as` casts do not close, and the predicted mechanism is false

The table says *"reachable — `x : u8` is an ascription and the solver knows whether it
is a coercion or a cast"*. That spelling is `E0308`:

```
narrow_by_ascription n = n : u8
  × mismatched types: expected `u8`, found `i32`
  help: pinned by an ascription. Run `voltaic sig --why …` for the constraint chain
```

An ascription **pins** a type; it does not insert a conversion. Lattice's own help
text says so.

**And that is right, not a defect to fix.** A truncating `as` conjured out of an
ascription would be a *silent lossy conversion* — the sibling of the implicit clone
doc 01 §25.1 declines, where the rule is that when no reading satisfies every use the
answer is a diagnostic, never a quiet repair. So this row stays `UNREACHABLE`, and
`tests/unreachable/as_cast.vlt` now carries **both** spellings so the correction is
gated rather than only written here.

#### `ref` / `ref mut` was already reachable, by match ergonomics — not by the solver

The table says *"reachable — a pattern binding's mode is inferred like any other"*.
The **capability** is indeed reachable, and measured:

```
bump : &mut (u32, u32) -> ()
bump p = case p of
  (a, _) ->
    *a += 1
    ()
```

compiles, and emits `match p { (a, _) => { *a += 1; } }` — rustc's match ergonomics
bind `a` as `&mut u32`. But **generation 1 had that too**: `examples/destructuring.vlt.md`
is built on it and says so at line 54, *"Rust's match ergonomics, unchanged here"*.
The solver adds nothing to this row.

What remains unreachable is the `ref` **spelling**, and for a lexical reason the
solver cannot touch: `ref` is not a reserved word, so `ref a` lexes as two
identifiers. Reserving it is not free — doc 18 §7 keeps the reserved set small, and
`ref` is a plausible identifier in a compiler.

#### So the correction is the same one this table already made once

The or-pattern row was corrected earlier on exactly this ground: **the gap was
cosmetic, not expressive**. `ref` is the same shape — the capability exists, the
punctuation does not — and `as` is the opposite shape, a predicted closure that does
not happen at all.

Which means the count is **zero**, not two, and clause 4 is not satisfied by these
rows. Five of eight remain unreachable with the answers they always had, two are
cosmetic-spelling gaps, and `as` is a genuine expressive gap that generation 2 does
not close.

**The pattern worth keeping:** the *fixtures* were right and the *prediction* was
wrong. `tests/unreachable/ref_pattern.vlt` already said the nearest working thing was
match ergonomics, and `as_cast.vlt` already said `try_from` is not a cast. Both are
gated; this table was not. That is doc 102 §1.2's thesis — an evidence-carrying
document beats a predicted one — landing on the document that predicted it.

---

## 11. Citations

- `docs/01 - Voltaic.md` — generation 1's specification. Superseded, not edited.
- `docs/02 - Voltaic Update Blueprint.md` §12.4 — the declined type checker, reversed
  by plan 92.
- `docs/03 - Voltaic Surface Design.md` §2 — the four admission tests; clause 1
  reversed, 2–4 carried forward verbatim in §2 above.
- `docs/04 - Voltaic Plan of Plans.md`, *What this milestone does not claim* — the
  paragraph that predicted this generation.
- `docs/87 - Voltaic 2 Surface Design.md` — construct by construct, with §22 holding
  the declines.
- `docs/88 - Voltaic 2 Blueprint.md` — architecture, crates, and what the reversal
  costs the pipeline.
- `docs/89 - Voltaic 2 Plan of Plans.md` — plans 92–104.
- `docs/MIGRATION.md` — generation 1 to generation 2, construct by construct.

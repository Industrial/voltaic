# Declined

What Voltaic will not have, and why. Doc 03 §22 is the source; this restates it for a reader who
has not read a 2,000-line surface document, and
`crates/voltaic-cli/tests/declined.rs` asserts every §22 construct appears here so the two
cannot drift.

**A decline is not a gap.** A gap is a Rust construct a Voltaic program cannot express —
`docs/GRAMMAR.md` grades those `UNREACHABLE` and `tests/unreachable/` holds them failing. A
decline is a construct Voltaic has decided **not to offer**, usually one no other language's
version would survive doc 03 §2's admission test. Conflating the two makes both useless, which
is why they are separate documents.

Each entry is permanent unless a venue is named.

**The gap and decline tables are final for Voltaic 3.0 (2026-12-22).** No row cites #289 as pending: its waves are shipped, or recorded below as declined for 3.0 with the decision that declined them.

---

## Declined because it would imply a dependency

Doc 03 §2's second admission test: a construct's lowering may name nothing outside `core`,
`alloc` and `std`. A construct that needs a crate makes every Voltaic program depend on that
crate's author.

| Construct | From | Reason |
|---|---|---|
| Regex literals, extensible sigils | Ruby, Elixir | would imply an undeclared crate (doc 03 §11.3) |
| Property-test and benchmark blocks | Emerald | the same — a property block is `proptest`, a benchmark block is `criterion` (doc 03 §15) |
| Concurrent-await construct | — | every joining form is runtime-crate-provided, and doc 03 §14.3 ships `async` without an executor for that reason |

## Declined because it needs type information

Doc 03 §2's first admission test: the lowering must be determined by the **source text alone**.
A construct that needs to know a type needs a type checker, and doc 02 §12.4 calls the absence
of one the project's load-bearing constraint.

| Construct | From | Reason |
|---|---|---|
| UFCS | Nim | requires type knowledge to choose a shape (doc 03 §2) |
| A Voltaic type checker | — | the project's load-bearing constraint (doc 02 §12.4) |

> *Corrected 2026-11-30: "the only decline … ever lifted" stopped being true at plan 90, and is
> further from true since plan 105 lifted the higher-kinded and comprehension rows (the "Lifted
> 2026-11-30" note below; doc 103). The paragraph stays as the record of the first lift.*
>
> **One row has left this table, and it is the only decline in the document ever
> lifted.** *General monadic comprehension* (Scala) was declined because it
> *"must choose `flat_map` versus `and_then`"*, with the sole reopening venue
> here: **"revisit only if a type-free discrimination is found."**
>
> Plan 86 found one, and it was not new machinery. Plan 60 had already made `<-`
> monadic bind **read by the enclosing block modifier** — `try` reads it as `?`,
> `async` as `.await` — so a discrimination existed and the set it ranged over
> was merely closed. `do .and_then` and `do .flat_map` open it, and doc 03 §2
> clause 1 is satisfied in that clause's own words: *"the user's own syntax
> selects between them — never an inference."*
>
> Voltaic chooses nothing. It transcribes the method the author named, and
> fabricates nothing else either — the final row of the block is emitted as
> written, because choosing between `Ok`, `Some` and `iter::once` would be the
> inference the clause forbids.
>
> `examples/bind.vlt.md` is the witness, `docs/GRAMMAR.md` grades it, and the
> *Reopenable* table below is down to one entry.

> **Lifted 2026-11-11 by plan 90: custom operator declaration.** The row read
> *"no Rust lowering target exists (doc 03 §14.4)"*, and that **conflates two
> different things**. Rust has no custom-operator *mechanism*, which is true. It
> does not follow that there is no lowering *target*, and the surface already
> proves it: `|>`, `>>>`, `<<<`, `$`, `??` and `is` have no Rust counterpart at
> all, and every one of them lowers to an ordinary expression form. A declared
> `<+>` lowering to `merge(a, b)` has exactly the target `a |> f` has.
>
> What ships is **fixity plus alias**, not a definition: `infixl 6 <+> = merge`
> gives a spelling and a binding power to a function that already exists and
> emits no item. The Haskell form — where `(<+>)` *is* the name — stays out of
> reach, and for a reason this section's heading does cover: no Rust function can
> be named `<+>`, so the emitter would have to invent one, which is the
> fabricated API doc 03 §8.7 refuses for default arguments.
>
> `examples/operator.vlt.md` was the witness (`tests/unreachable/operator.vlt.md` since #536 removed the construct, below), and plan
> 90 §1.1 has the correction in full. This is the third row in this document
> whose *reason* was replaced rather than whose verdict was reversed on new
> evidence — plan 47 §1.4 restated two that cited a deleted section, and the
> turbofish row records a decline *"on a compiled measurement"*.

> **Added 2026-11-11 by plan 87: view patterns.** `case xs of (len -> 0) -> …`
> was leaf 3 of a shipped row, and it is refused rather than deferred — plan 87
> §10.6 has the measurement and this is where a reader will look for it.
>
> Rust's `match` **cannot call a function in pattern position**, so the only
> lowering is an `if let` / `else if let` chain — and **an `if let` chain is not
> exhaustiveness-checked, where the `match` it replaces is.** A `case` holding
> one view pattern would lose rustc's *"non-exhaustive patterns"* for *all* of
> its arms, not just the viewed one. That makes the compiler check **less** in
> exchange for a convenience, which `AGENTS.md`'s *"every check rustc can make,
> rustc makes"* forbids and which is the only place in the register that trade
> has been proposed.
>
> §1.3's proposed resolution — a mandatory trailing `_` arm, counted
> syntactically — is admissible and still a worse language, for the same reason.
>
> Two narrowings were considered and both are already expressible. A view
> applied to the **scrutinee** rather than per-arm keeps the `match`:
> `case (len xs) of 0 -> … ; n -> …` — and that is an ordinary `case` on an
> application, which Voltaic has had since plan 03. A view that returns a
> **bool** is a guard, which doc 18 §2.3 has. So there is nothing left to build
> that is not either a loss of checking or a spelling of something that works.
>
> What plan 87 did ship is pattern **synonyms**, which lower by textual
> substitution and so leave the `match` intact — `docs/GRAMMAR.md` grades them
> and `examples/synonym.vlt.md` was the witness, until #536 removed them (below).

## Declined because Rust has no target for it

A lowering needs something to lower *to*. These have no Rust form, so a Voltaic spelling would be
a feature of the compiler rather than of the language.

| Construct | From | Reason |
|---|---|---|
| Symbol literals and `%i[...]` | Ruby | Rust has no symbol type (doc 03 §10.4) |
| Two-binder `and` patterns | C# | no Rust pattern form binds from both sides (doc 03 §6.2) |
| Transpile-time evaluation (`comptime`) | Zig, Emerald | requires an interpreter in the compiler (doc 03 §13.3) |
| Type-provider hooks | F# | a user-written provider is user code run inside the compiler, which is the `comptime` row again. Type providers are admitted as a **closed table of built-in formats** instead, `@voltaic::provide` (#149, doc 124) — ruled 2026-12-12 |
| An interpreter | GHCi, OCaml's toplevel | a second implementation of the language's meaning. `voltaic eval` and `voltaic repl` compile every input through rustc instead, so an answer is what compiled code printed (doc 86 §8.10, Industrial/voltaic#40) |
| Laziness by default | Haskell | every value would become a shared, mutable thunk: a runtime (doc 03 §2 clause 2), shared ownership without copies (clause 3), and output unlike any Rust a person writes. Laziness the author asks for is admitted instead, as `@lazy` on a binding lowered to `std::cell::LazyCell` or `std::sync::LazyLock` (#137, doc 116) — ruled 2026-12-12 |
| An executor | — | generation 2 would need a runtime; doc 86 §7.4 and doc 87 §22.3 |
| A standard library beyond `say` / `ask` / `die` | — | doc 86 §7.4 closes the set at three, for the reason `AGENTS.md` records as Emerald's 112 plans |

> **The last two are generation 2's, and they are the same refusal doc 01 §2 made
> about a runtime, restated now that effect rows make `async` inferable.** A row
> that says `async` is not a promise to run it: the row *tracks* the effect and
> the executor stays the program's choice, which is `tokio` or `smol` or
> `futures::executor` as it is in Rust. Doc 87 §22.3's table and doc 93 §6 are
> the full statement.
>
> **Not an executor: `par`, ruled 2026-12-12 (Industrial/voltaic#154, owner's ruling).**
> `par [f x | x in xs]` lowers to `std::thread::scope`, which is `std`, blocks until every
> worker has joined, and needs no runtime crate and no `async`, so it falls under neither
> this row nor *Concurrent-await construct* above. **The limit is part of the ruling:** OS
> threads only, and no `async` in the body; a body whose row holds `async` is `VLT0154`, as
> is one with `io`, `mut`, `fail`, `none` or `diverge`. An executor, a thread pool and any
> joining form over futures stay declined (`docs/108 - 110 - Safe Data Parallelism.md`).

> **The `comptime` row stands, and lowering to a `const` falls outside it** (owner's
> ruling on #150, 2026-12-12). The row declines an interpreter *in Voltaic*, and
> Voltaic still has none: a comprehension or fold in a `const`'s value is written
> as index loops in a block, and **rustc's** const evaluator runs them. There is no
> `comptime` word, because `NAME : T = e` already is the construct (written
> `const NAME : T = e` until #521). What the evaluator cannot run is `VLT0150`
> before rustc starts (`VLT0145` until the owner's ruling of 2027-01-02): `io`, `async` or `fail`
> in a callee's row, `mut` on anything but the const's own locals, a heap type, a
> trait method or a closure. The limits are v1's: comprehensions over integer
> ranges and arrays filling an array of a primitive type, folds whose step is a
> lambda written in place, `case` and ladders, and calls to `const fn`
> (`examples/const_eval.vlt.md`).

## Declined because it duplicates something Voltaic already has

| Construct | From | Reason |
|---|---|---|
| Cascades | Dart, Smalltalk | method-chaining sugar with no Rust lowering of its own (doc 03 §7.5) |
| Scope functions (`apply`, `tap`, `doto`) | Kotlin, Ruby, Clojure | the same (doc 03 §7.5) |
| Call-site parentheses, `f(x, y)` | C, Rust, Python, most languages | owner ruling of 2026-12-09 on proposal 12 of #321. Application is juxtaposition: `f x y`, and `f (x, y)` applies `f` to a **tuple**. Juxtaposition, sections and currying are the language's identity, and #315 (interpolation in every string), #316 (short lambdas and `_`) and #320 (implicit receiver) make nested calls rare enough that it stays the more beautiful choice. One spelling per meaning: a second call form would give every call two readings. `voltaic fmt` rewrites `f(x)` to `f x` (doc 33 §3) |

> **Both reasons were restated by plan 47 §1.4.** Doc 03 §22 gave them as *"duplicates
> `with`"*, and doc 18 §7 **deleted** doc 03 §7.5's `with` blocks — reusing the keyword for doc
> 30 §3.3's callback bind. So the stated reason cited a construct that no longer existed.
>
> The verdict is unchanged, because it was never about the keyword: both forms are
> method-chaining sugar, and neither has a Rust lowering of its own.

## Declined because it contradicts a published rule or has nothing to infer from

Recorded for row 99 wave 8 (Industrial/voltaic#289), by the orchestrator decisions
(owner-delegated, reversible).

| Construct | From | Reason |
|---|---|---|
| Deleting `cursor.vlt`'s written `&self` | — | `require_signatures` (#170) refuses an unsigned published compiler definition, and a written `self` is by value. Inference already agrees with every written mode, 14 of 14 (doc 94 §10.11) |
| ~~Deleting the expression-level `&x` / `&mut x` operator~~ | — | **Lifted 2026-12-23 (owner, #503 ruling 11; #514).** A borrow is inferred at a call from the callee's parameter type wherever Lattice knows it: the same file, a sibling's sidecar, a dependency's imported signatures (#45) and `std` (#623). **Limits:** a generic, `impl Trait` or unknown parameter gets the argument as written, and rustc's error names `&x`; an explicit `&x` stays legal; `&` stays in types; `&mut` has no call-site mark, only an inlay hint; no clone is ever inserted. |

> The `&` operator stays for signed callees. One wart is recorded, not fixed: a borrowed
> parameter passed on to another inferred-borrow function is emitted `f(&s)` on an `&String`,
> which rustc accepts by deref coercion.

## Declined because it needs more than a decidable fragment

Generation 2 added a refinement solver, and with it a boundary that generation 1 did not
have to draw. Doc 86 §7.3 fixes the fragment at **QF_ALIA** — quantifier-free arrays,
linear integer arithmetic — and doc 90's clause 5 makes staying inside it a condition of
admitting a construct at all, not a quality to aim for.

| Construct | From | Reason |
|---|---|---|
| Dependent types | Idris, F* | the fragment is QF_ALIA (since #134, QF_UFLIA with measures, or QF_BV for a bit-level predicate) and clause 5 makes the bound a condition of admission |
| Quantified refinements (`forall i. …`) | Liquid Haskell | outside the fragment. **Venue: a later generation, if and only if a bounded instantiation strategy is measured** |
| User function calls in a predicate | Liquid Haskell | **amended 2026-12-12 (Industrial/voltaic#134)**: a function is admitted as an *uninterpreted* symbol, and a structurally recursive `@voltaic::measure` with its constructor equations, below. Inlining an arbitrary call, which needs a termination proof, stays declined, and so does naming a function whose effect row is not empty |
| Nonlinear arithmetic in a predicate (`i * j < n`) | Liquid Haskell, SMT-LIB's `QF_NIA` | nonlinear integer arithmetic is undecidable, and nothing in `tests/refine/` needs it. Multiplication by a literal is already linear and admitted. **Venue: a measured decidable sub-case** (ruled 2026-12-12, #134) |
| Const-generic arithmetic | Rust, Zig | rustc owns it, and a Voltaic surface would be a second solver over the same facts |

> **The fragment is not checked, it is *represented*.** `crates/voltaic-lattice`'s
> predicate term is a map from variable to coefficient plus a constant, so a variable
> *product* has nowhere to go — the undecidable case cannot be built rather than being
> built and rejected. Doc 95 §10.1 is the account; it is the strongest form this
> boundary could take.

> **The fragment widened by uninterpreted functions, ruled 2026-12-12 (Industrial/voltaic#134).**
> A predicate may name a function of the same file, applied to all its arguments, as in
> `fill xs (n where n <= capacity xs)`. The solver sees it as an uninterpreted symbol: it
> knows that the same function of equal arguments is equal, and never reads the body. The
> function must be a top-level function whose effect row is empty, or the predicate is
> `VLT0801`, because a function with an effect need not answer the same twice. The logic is
> `QF_UFLIA`, the Nelson–Oppen combination of two decidable, stably infinite theories, so it
> is still decidable and no quantifier reaches the solver; a timeout is still `VLT0802`. This
> amends the row above rather than reversing it. A refined `data`'s own predicate may not
> name a function. Doc 95 §10.15 is the account; measures and bit-vectors are #134's later
> slices.

> **Measures, ruled 2026-12-12 (Industrial/voltaic#134), the row's second amendment.** A
> function marked `@voltaic::measure` may be named in a predicate when a syntactic check
> admits it: one equation per constructor of a `data` in the same file, recursion only on a
> field the equation binds, an empty effect row, and an integer or `bool` result. It is
> marked rather than inferred from its shape, so a predicate's meaning never changes when
> someone edits a function. The solver sees it as an uninterpreted function plus its
> equation at each constructor term of the query, Liquid Haskell's encoding, so no
> quantifier reaches the solver and nothing is unfolded beyond the terms already present.
> Inlining an arbitrary function stays declined. Doc 95 §10.16 is the account.

> **Bit-vectors, ruled 2026-12-12 (Industrial/voltaic#134), as a separate logic for each
> query.** A predicate that uses `&`, `|`, `^`, `<<`, `>>` or `wrapping_add`,
> `wrapping_sub` or `wrapping_mul` is solved in `QF_BV` at the width of its parameters' one
> integer type, so `u8` wrap-around is exact. A predicate that also uses integer arithmetic,
> `.len` or a function is `VLT0801` in v1. That mix goes through `bv2nat`, where the solver
> becomes slow and incomplete. An integer hypothesis reaches a bit-vector query only when it
> is a plain comparison of the query's own names and literals that fit the width. `QF_BV` is
> decidable by bit-blasting, so no new undecidable case is admitted and a timeout is still
> `VLT0802`. Doc 95 §10.17 is the account.

> **One exception to erasure, ruled 2026-12-12 (Industrial/voltaic#52).** Plan 97 leaf 5
> erases every refinement: the generated Rust carries no check derived from a predicate.
> That stays the default. The exception is a refined `data` whose author names a
> **checking constructor**, `@voltaic::refine check = Port.parse` above
> `data Port u16 where it.0 >= 1 and it.0 <= 49151` (4.0 spelling). The runtime check is the author's own
> function, called by the author's own code at the boundary the author marks, so the
> compiler still inserts nothing: the solver proves that the function builds a `Port`
> only where the predicate holds, and assumes the predicate on the `Some` / `Ok` branch of
> a call to it. Inferring the boundary from the `io` row, and generating the check, both
> remain declined; #156's generated `new` for a ranged `data` is ruled under this same
> exception. The fragment is unchanged. Doc 95 §10.13 is the account.

> **A second exception, ruled together with the first on 2026-12-12 (Industrial/voltaic#155).**
> A contract clause the solver cannot prove is an error by default. A function marked
> `@checked` asks for the opposite: each precondition the solver cannot prove at some
> call becomes an `assert!` at the function's entry, each result its postcondition
> (`: u64 where result <= balance`) cannot be proved for gets an `assert!` at that exit,
> and the function's row gains `panic`. A clause that is proved still emits nothing, and a
> program with no `@checked` keeps leaf 5's identity, which `refine.rs` asserts. The
> generated check is the author's own predicate, written once and asked for by name; the
> compiler never decides on its own that a predicate should reach run time. Pre-state
> (`old x`) in a postcondition remains declined. Doc 95 §10.14 is the account.

> **A third, as an output mode, ruled 2026-12-12 (Industrial/voltaic#58).** `voltaic build
> --kani` writes each `pub` function's refined parameters as `kani::requires` and its
> `where result` as `kani::ensures`, with a `#[kani::proof_for_contract]` harness per
> function. Every addition is behind `#[cfg_attr(kani, …)]` or `#[cfg(kani)]`, which only
> the Kani verifier sets, so an ordinary build of the output names nothing outside
> `core`, `alloc` and `std`, and without the flag the output is byte-identical. Kani
> rather than Verus, Creusot or Prusti, because it checks the stable Rust Voltaic already
> emits with no ghost syntax in the body. A verifier dialect, and a `requires` surface
> keyword, remain declined. Doc 123 is the account.

## Declined because it would need a higher-rank or higher-kinded system

| Construct | From | Reason |
|---|---|---|
| Higher-rank polymorphism (a quantifier inside an argument type) | Haskell | rank-1 HM is what makes doc 86 §3's inference complete; rank-N breaks it, and clause 1's printability with it. Voltaic has no `forall` to spell it, and its one reachable shape — a class-polymorphic template named outside call position — is `VLT0130` (doc 103 §2) |
| Kinds beyond `* -> *`, `* -> * -> *` and `(* -> *) -> *` | Haskell | doc 103 §2 admits `* -> *` and doc 115 admits two more, the two-argument constructor variable (`Bifunctor`) and higher-kinded data, a one-constructor record whose fields apply its parameter (`data User` with `name (f String)`, one struct per wrapper, doc 115 §9); all three are removed by specialisation before emission. `VLT0129` refuses the rest, an enum over a constructor among them — a variable applied to three arguments, a constructor taking a constructor, a kind nothing settles — because each would need a copy Voltaic cannot name or a unification that is no longer first-order |
| Effect handlers (resumable), multi-shot | Koka, Eff | resuming a continuation twice copies the suspended frame, which is an implicit clone (doc 01 §25.1), and a frame holding a `&mut` borrow or a handle has no copy at all |

> **Partly lifted 2026-12-12 by the owner's ruling on #135, for the admitted fragment.**
> `docs/114 - 116 - User-Declared Effects.md` is the design. Until this date the row read
> *Effect handlers (resumable)*, Koka and Eff, *"the row is for tracking, not delimited
> control; resumption needs a runtime representation, which clause 2 forbids"*. Its three
> kinds of handler are now three answers:
>
> - **Tail-resumptive: lifted, and shipped by #135.** A handler that answers at once and lets
>   the computation continue needs no runtime representation at all, so the old reason never
>   applied to it: the continuation is the rest of the caller's own function. An effect is a
>   `class`, a handler is an `instance`, `with h` scopes it (`do h` since #526 retired `with`), and the capability is a generic
>   parameter, `&impl Log`. It is not a member of the effect row, whose alphabet stays closed
>   at seven (doc 86 §5.1).
> - **One-shot: lifted, and shipped by #549** (2026-12-20; until then *"lifted in principle,
>   built only after #54"*). An operation called in a row of a resumable `do` suspends, the
>   suspended frame is a variant of #54's state `enum`, and `resume frame answer` moves it
>   back in, once (`docs/125 - 127 - Resumable Do.md` §9). Resuming one frame twice is
>   `VLT0189`, which names this row, and a borrow in a frame is `VLT0134`.
> - **Multi-shot: still declined**, for the reason in the row above.

> **Noted 2026-12-20 by the owner's ruling on #54 (resumable `do`), which leaves the row
> above as it is.** `@voltaic::lowering resumable` emits a `do` as a plain state `enum` and a
> `step` method (`docs/125 - 127 - Resumable Do.md`). That is not a resumable effect handler
> and does not touch this row: there is no handler syntax and no captured continuation, and
> each state is resumed **at most once**, by moving it into `step`, which consumes it. A
> second resumption would need a copy of the state, and taking one is the author's own
> `clone` of an ordinary value, never the compiler's. The distinction is exactly the one
> this row draws: a frame stored once and moved on is data, and a frame resumed twice is an
> implicit clone.

> **Amended 2026-12-12 by plan 117 (Industrial/voltaic#136), on the owner's ruling.** The
> row above read *"Kinds beyond `* -> *` — doc 103 §2 admits exactly one kind of
> constructor variable and `VLT0129` refuses the rest; arity one is what keeps
> specialisation first-order and complete"*. Arity one was not what kept it first-order:
> `unify_applied` binds a variable applied to two arguments to a constructor and its
> remaining arguments exactly as it does one applied to one, and the copy is still made at
> a ground constructor, so rustc still sees no variable of higher kind and rank 1 holds.
> `docs/115 - 117 - Kinds Beyond One Argument.md` is the design. `* -> * -> *` shipped
> with it (`class Bifunctor p`, each instance's members copied per constructor);
> `(* -> *) -> *` is ruled admitted and ships in that plan's second slice, and until it
> does a constructor variable in a `data` field is still `VLT0129`. No kind is annotated:
> each is read from use. Higher rank is untouched, and stays the first row above.

> **Lifted 2026-11-30 by plan 105: two rows, for the admitted fragment.**
> `docs/103 - 105 - Specialised Classes.md` is the design. Until this date the table
> opened with:
>
> - *Higher-kinded abstraction (`Monad m`)*, Haskell — *"rank-1 HM is what makes doc
>   86 §3's inference complete; rank-N breaks it, and clause 1's printability with it"*;
> - *General monadic comprehension over user types*, Haskell and generation 1's own
>   `do` — *"the effect alphabet is closed at seven (doc 86 §5.1). **Venue: a `with M`
>   block modifier naming the type**, sketched in doc 93 §6"*.
>
> The first row's reason was about **rank**, and its construct was about **kind**.
> Those are different axes, and the same conflation plan 90 found in the
> custom-operator row. A `class Monad m` whose `m` is a `* -> *` constructor is
> rank-1: every use is instantiated at a ground constructor and **specialised before
> emission** into one monomorphic `__vlt_` function per constructor
> (`__vlt_both_option`, `__vlt_both_result`). Neither Lattice's printed signatures nor
> rustc ever see a variable of higher kind, so rank-1 is preserved because every copy
> is monomorphic, and clause 1's printability with it. The reason was true of rank-N
> and stays — it is now the first row above — and kinds wider than `* -> *` stay out
> with it.
>
> The second row's venue was taken in a different form. `with` was already spent on
> doc 30 §3.3's `with v = e` callback bind, and `with M` had the solver choose among
> `and_then`, `flat_map` and `bind`. What ships instead is a plain `do` resolved to
> **the author's own instance**, whose `bind` and
> `#[voltaic::lowering(statement | closure)]` say how it lowers — the author's own
> syntax selects, as it did for plan 86's lift above. `do .method` is unchanged beside
> it. Doc 86 §5.6 carries the same correction.
>
> Four things stay declined, and the lift does not touch them: **higher-rank** and
> **kinds beyond `* -> *`** (the rows above); **implicit cloning** (below — a copy that
> would need one is a diagnostic, and in milestone 1 that diagnostic is rustc's: a copy is
> emitted with no clone in it, and a value its rows use after a move is `E0382` against the
> generated Rust, not a Voltaic code); and **compiler-shipped instances or a prelude**
> (below, and doc 86 §7.4) — every instance is written by the author, and a `pure` is
> inlined only when the author wrote it. Milestone 1's surface is staged in
> `crates/voltaic-cli/tests/run/` and `tests/ui/` rather than `examples/` (doc 103 §1),
> so the witness is there. **Since #77 (2026-12-07)** one case of the clone diagnostic is
> Voltaic's: under `#[voltaic::lowering(closure, repeated)]` a row whose source is a name
> bound outside the closure that runs it is `VLT0134` (doc 103 §6.4); element captures stay
> rustc's.

> **Closed 2026-11-30.** This note read, while the comprehension row was still second
> in the table above:
>
> > *"The second row is a regression, not a refusal. It is the only entry in this
> > document that takes away something generation 1 had — `do` over a user type — and
> > doc 86 §5.6 states it in those words. Read it as a debt."*
>
> Plan 105 pays the debt: `do` over a user type is back, through the author's instance
> rather than a method name.

## Declined because it would fabricate names or API

| Construct | From | Reason |
|---|---|---|
| `RecordWildCards` | Haskell | introduces names absent from the source (doc 03 §9.2) |
| A **functional** optic setter — `set`, `over` returning a new value | Haskell's `lens` | **inserts a clone**, which doc 03 §2 clause 3 forbids in as many words — *"never inserts a clone (doc 01 §25.1)"*. Plan 88 measured the alternatives and there are only three: clone the value and mutate the clone (clause 3); clone only when `T: Clone` and otherwise move, which is a choice made from a *type* (clause 1); or `..base` struct-update syntax, which reaches one level and is already doc 03 §9.1's spread. So this is an **admission failure rather than a scope decision**, and no later row can take it without relaxing a clause. What plan 88 shipped instead is the composed *getter*, `(.a.b.c)`, which inserts nothing, and — **since 2026-11-11** — the *mutating* `over`, which is the same ergonomics with none of the cost: `over (.addr.zip.code) doubled target` says the path once and lowers to an assignment through the place, so nothing is moved and nothing is cloned. The distinction this row turns on is therefore **functional versus mutating**, not *optic versus no optic*: `set`/`over`-returning-a-new-value stays refused on clause 3, and the in-place form is `docs/GRAMMAR.md`'s *Functional update through a path*. Plan 54's `:=` is still the general assignment, reaching a name, a field, an index and a deref target |
| Default arguments | C#, Ruby, Python | fabricates API surface (doc 03 §8.7); and breaks trait impls, rustdoc and go-to-definition (doc 87 §22.4) |
| Implicit cloning | — | non-negotiable: doc 01 §25.1 and doc 86 §6.5. Mode inference chooses `&`, `&mut` or by-value and **never** inserts a `.clone()` to make a program compile |
| Inheritance / `extends` | Java | Rust has no inheritance, so there is nothing to lower to; classes plus composition are the answer (doc 87 §22.4) |
| Declaration reflection (`Fields`, `FieldNames` beyond a derive template) | — | a construct that enumerates a declaration's shape is a macro system with no `macro` keyword. **Venue: the `macro` construct, which is `UNREACHABLE` rather than declined** — the `rust` block reaches it, and a Voltaic surface for macro definition is a generation of its own (doc 87 §22.4, row 98 §6) |
| Deriving templates — one `instance` stamped onto every declaration naming it (`Forward`, `Zeroed`), and `Fields` / `FieldNames` | plan 89 (Voltaic's own) | **deleted 2026-12-07 by plan 98** (Industrial/voltaic#31, owner decision Q9). Structural classes subsume the template's *blanket* use: `describe (s impl Display) = …` is one `impl<S: Display> Describe for S` over every type satisfying the constraint (doc 96 §10.12). What nothing replaces is the *per-declaration* use: an impl written once and specialised to each type's own fields, such as `Forward` (`Display` through `Field0`) or `Zeroed` (`Target $ Default::default ()`). That is substitution over a declaration's shape, the same reflection the row above declines, and Rust's venue for it is a derive macro in its own crate. The loss is accepted rather than redesigned: the nearest form is the impl written per type with receiver equations, `fmt (m Meters) f = Display.fmt (&m.0) f`. `tests/unreachable/template.vlt.md` asserts the old example still fails. **Limited lift, 2026-12-12** (Industrial/voltaic#151, owner's ruling): delegation through **one** named wrapper type, on a single-field `data` only, as `@derive Ord via Reverse` (`examples/deriving_via.vlt.md`). It needs only `Field0`, never a declaration's shape, and the class's methods must take `&self`/`&Self` and return no `Self`. `Fields` / `FieldNames` reflection and every other per-declaration template stay declined |

> **`Implicit cloning` survived the charter reversal, and that is worth saying
> plainly.** Generation 2 infers modes — it decides `&`, `&mut` or by-value from
> the use sites — so it is the first generation with the *machinery* to insert a
> clone and make a borrow error disappear. It does not. Doc 86 §6.5 keeps the
> refusal and doc 90's clause 3 is the clause: a lowering never inserts a clone.
> The thing inference buys is that the mode is *printed*, not that the compiler
> gets to choose a copy on the programmer's behalf.

> **Second reason added 2026-11-11, and it is independent of the first.** Default arguments were
> re-proposed with the condition *"only if that works with currying"*. **They do not**, and the
> reason is structural rather than an implementation difficulty.
>
> Plan 56 reads arity off the signature's arrow spine, and partial application is therefore a
> **positional prefix** of that spine. A defaulted parameter has no position in it: `f a b` with a
> third parameter defaulted is either a saturated call or a one-of-three partial application, and
> nothing in the source text distinguishes them. Choosing is an inference, which doc 03 §2 clause
> 1 forbids — and the choice is not academic, because one reading produces a value and the other a
> closure.
>
> The only resolutions are worse than the decline. Making a defaulted parameter unreachable by
> currying means the arrow spine no longer states the arity, which is the property plan 56 §1.2
> calls its *"load-bearing precondition"*. Making it reachable means a defaulted call and an
> under-applied one are spelled the same.
>
> **Labelled arguments are the answer to the readability motivation**, and they compose with
> currying precisely because they are erased positionally rather than filled in.
>
> *Corrected 2026-12-12 (#148).* This sentence used to cite doc 03 §8.2 as if its labels still
> existed, when doc 18 §7 had deleted them; it was stale until #148 reinstated them. A label is
> now checked against the callee's parameter names, kept in declared order and erased, so a
> labelled partial application is still a positional prefix of the spine (`docs/GRAMMAR.md`,
> *Argument labels*). The default-argument decline above is unchanged.
>
> The same §8.7 reason is also what plan 85 §9 decision 1 cites against lowering a curried
> function into a *chain* of functions — `fn add(x) -> impl Fn(u64) -> u64` fabricates the same
> API surface, and worse, because the emitted `fn` no longer matches the signature the author
> wrote. One reason, two constructs, and the venue stays closed for both.

## Declined because of scope

| Construct | From | Reason |
|---|---|---|
| Bracket type arguments | Emerald | requires translating every type expression, where doc 03 §14.1 carries a type verbatim |
| A Voltaic standard library or prelude | — | doc 02 §1.1. Voltaic has crates.io; Emerald spent 112 of its 203 plans building a standard library, and that is the cost this refusal avoids |
| `voltaic lean`, the `voltaic-lean` crate and the hand-written Lean proofs | Voltaic 2 (#65, #67) | removed at 3.0.0 (#500). The Lean 4 model was generated, but someone had to state and prove each theorem by hand, and that cannot be automated. The owner's rule is that a proof costs the author nothing or the proof tooling goes. `scripts/lean-check.sh`, the `:lean-check` gate and `crates/voltaic-diag/proofs/` went with it |

---

## Reopenable

**One** entry carries a venue rather than a permanent decline. There were two
until plan 86 lifted the second, which is what a venue is for:

| Construct | Venue |
|---|---|
| `with` as a functional-update *expression* | doc 03 §9.1's spread entry covers the ground; revisit if it proves insufficient |

| Lifted | By | On |
|---|---|---|
| General monadic comprehension | plan 86, `do .method` | the block modifier, which plan 60 had already made a type-free discrimination |
| General monadic comprehension over user types | plan 105, plain `do` (doc 103) | the author's own instance, resolved per `do` and specialised before emission — 2026-11-30 |
| Higher-kinded abstraction (`Monad m`) | plan 105, specialised classes (doc 103) | `* -> *` only, one monomorphic copy per constructor, so rank-1 holds — 2026-11-30 |
| Effect handlers, tail-resumptive | #135, user-declared effects (doc 114) | a capability threaded as a generic parameter, never `&dyn`; one-shot shipped as #549 on #54's state enum (doc 125 §9, 2026-12-20), and multi-shot stays declined — 2026-12-12 |
| Kinds `* -> * -> *` and `(* -> *) -> *` | plan 117 (doc 115) | `Bifunctor` and higher-kinded data, inferred from use and specialised like `Monad m`; `* -> * -> *` shipped 2026-12-15, higher-kinded data in the plan's second slice — ruled 2026-12-12 |

> **The first row and the second are the same construct, lifted twice, and that is
> recorded rather than merged.** Plan 86 lifted the **method-named** form, `do .method`,
> and it still ships. Generation 2's §22 then declined comprehension *over user types*
> as the cost of a closed effect alphabet — the decline the higher-kinded section above
> called a debt — and plan 105 lifted that in the **instance-resolved** form, plain
> `do`, on 2026-11-30. Neither lift replaces the other.

---

## Not declined — merely absent

A decline is a decision with a reason. An absence is a gap nobody has closed yet, and
conflating the two is how a project loses track of what it chose. `docs/GRAMMAR.md` grades
reachability; this section names the constructs a reader would otherwise look for *here* and
not find.

| Construct | Status | Where it stands |
|---|---|---|
| `macro` definitions | `UNREACHABLE` | **Not declined.** Doc 87 §22.4 lists it in the §22 table and then says so in as many words: the `rust` block already reaches macro *use*, and a Voltaic surface for macro *definition* is a generation of its own. It is the named venue for declaration reflection, so declining it would close that venue by implication |

## Declined on a compiled measurement

One entry, and it is the only decline in this document whose reason is a thing that was built
and run rather than a thing that was argued.

### Turbofish — `name::<T> (args)`

Plan 62 (`docs/56 - 62 - Ascription Completion.md`) §1.4. Plan 52 made `::<T>` *spellable* by
giving `::` a single meaning, and this row declined to spell it, because the case that motivated
wanting it turns out not to need it.

The hard case was reading an `id_effect` capability, where the type appears nowhere in the
expression:

```
limits : Effect<Arc<Thresholds>, Never, GateEnv>
limits = need () |> .effect
```

`need::<Thresholds> ()` is `VLT0103`, so the working spelling was a lambda parameter annotation.
Verified by compiling the hand-written Rust against `id_effect 0.13.0`: **inference reaches it
from the signature alone.** `need().effect()` resolves `T = Thresholds` from the declared return
type, and so do `need().map(|t: Arc<Thresholds>| …)` and a fully unannotated variant. All three
compiled and ran.

So the declared type is sufficient wherever it is written down, and plan 62's job was to make it
writable everywhere rather than to add a second mechanism. **One way to pin a type is better
than two**, and the one that composes with the signature line is the one the language already
has.

**#637 asked again for the method form, `(…).collect::<Vec<_>> ()`, and the decline stands.** The
juxtaposed type arguments of #313 give `::<T>` no new room: a type juxtaposed after a method name
is already that method's first argument. What changed is the diagnostic. `::<` after a method, a
leading-dot method or a path segment used to be `VLT0101` *"expected a line break after the
statement"* (`VLT0103` in a path); it is now `VLT0118`, and its help spells the ascription:
`xs : Vec u8 = (…).collect!` for a binding, `((…).collect!) : Vec u8` for an expression, and a
`rust` block for the one case no ascription reaches, a call such as `size_of::<T>()` whose type
appears in no value (`crates/voltaic-cli/tests/ui/turbofish.vlt.md`).

**Venue if it is ever wanted:** a position where neither a signature nor an ascription can
reach. Plan 62 §6 disclosed that such a position would overturn this, and none had been found
when the row shipped. One candidate has since been named — a builder method whose only argument
is a type, such as a schema-typed tool registration — and it is a candidate rather than a
counterexample until someone measures whether an ascription on the builder reaches it.

---

Worth stating, because the difference is the whole point of this document being separate from
`docs/GRAMMAR.md`:

- **Macro invocation** was `UNREACHABLE`, not declined. Doc 18 §7 retired `!` as a suffix and
  nothing replaced it as a spelling until plan 64; it is `SUGARED` in
  `docs/GRAMMAR.md` (`examples/macros.vlt.md`), and since #510 a macro is called like a
  function, `name a b` (plan 64's `\->` arguments are retired, `VLT0118`). *Corrected 2026-12-07 (#36): this bullet
  still called it unreachable, and cited `tests/unreachable/macro_call.vlt`, a fixture no
  commit in this repository's history has ever contained.*
- **Macro definition** is `UNREACHABLE`, **not declined**, agreeing with the `macro`
  definitions row above. Doc 03 §23 item 3 once declined it (*"accept permanently that
  Voltaic macros require inline Rust"*) and plan 45 §6 took that; doc 87 §22.4 postdates both
  and says the `rust` block reaches macro *use* while a surface for *definition* is a
  generation of its own. **Ruling, 2026-12-12 (#47, owner):** it stays `UNREACHABLE`, the
  `rust` block is the route, and the ticket is closed. Reasons: zero `macro_rules`
  definitions in the compiler's own `.vlt` (the one textual hit is an error message in
  `voltaic-parser/vlt/signature.vlt`), and #156's ruling that the keyword budget is a
  ceiling, so no `macro` keyword can be reserved. *Corrected 2026-12-18: this bullet said
  macro definition was both declined and unreachable.*
- **Formerly gaps, now reachable:** `as` casts (#133, `n as u8`) and raw borrows (#284, `&raw const n`) closed at Voltaic 2.x. `unsafe trait`, `unsafe impl` and the FFI export direction sat on this line with them until
  issue #44 made them reachable as `unsafe class`, `unsafe instance` and an `extern "C"`
  signature marker. Since #524 the first two are `HATCHED`, written in a `rust` block, and the
  marker stays.
- **Crate-visibility deletion** (doc 87 §8.2: `export(crate)` and `export(in ...)` become "no marker") is declined for 3.0 (#349). The unmarked default is `pub(super)`-shaped, so 891 corpus items would change generated visibility and cross-directory users would stop compiling. `pub(crate)` stays spelled. See doc 97 §10.56.
- **Deleting `import` and `module`** (doc 87, #350 PR 3b) is declined for 3.0 (orchestrator decision, owner-delegated, reversible). About 340 import lines and 141 `module` lines cannot go: 177 import lines name only lowercase items (functions, modules, constants), which the resolver does not index; 104 are `pub import` re-exports, which are API; 9 are glob, `as` or `self` forms; the rest name a capitalised item the resolver cannot prove; names spelled only in a `rust """` hatch or a macro argument are invisible to the resolver (`voltaic migrate --imports` keeps them, pinned by `imports_keeps_names_spelled_only_in_a_hatch_or_a_macro_argument`); and `generate.vlt` and `parser.vlt` keep theirs because the resolver emits a `use` per name and their generated Rust would pass the 1,500-line cap. Shipped instead: the import-free resolver (#352), `VLT0501` on ambiguity, and `voltaic migrate --imports` (#353, #354). See doc 97 §10.56.
- **Deleting `?`, defaulting propagation on, and deleting `<-`** are declined for 3.0 (#332 PR 3, orchestrator decision, owner-delegated, reversible). Only `try` goes. About 40 corpus lines (foreign-type chains, `?` before `is`/`else`) name calls no finder can resolve, so explicit `?` stays; `#![voltaic::propagate]` stays per file; `<-` stays as `do`'s bind. *Superseded for 4.0 by #503's ruling 10 (#513): errors propagate by default, and `@!voltaic::propagate` and a written `?` the compiler supplies are `VLT0118`; `?` stays legal elsewhere, and `<-` stays.*
- Keyword cull (#289 wave 4): the count is 38, not doc 97 section 1.4's eleven (39 until #320 deleted `self` on 2026-12-12; it is `VLT0118` and `voltaic migrate` respells it). Measured 2026-12-09: all 40 lexer keywords were read by the parser, and none shielded only the output. `try` was the one that existed only to refuse a retired spelling (VLT0118), so it is now an identifier, and the parser refuses `try` followed by an indented body (`voltaic migrate` respells it as before). A user may now name a binding `try`; it emits as `r#try`. Kept, and the decision that keeps each:
  - `import`, `module` (#350, declined deletion); `pub` (#348 and #350, the export marker stays); `else` (#332, `else`-infix); `is` (pattern test, kept with `else`); `or` and `as` (waves 9 and #133 still spell or-patterns and casts); `Self`, `true`, `false` (the reserved list in owner Q4 on #32, counted separately from the eleven).
  - `data`, `newtype`, `deriving`, `errors`, `union`, `type`, `class`, `instance`, `given`, `where`, `impl`, `dyn`, `fn`, `const`, `static`, `mut`, `move`, `async`, `unsafe`, `extern`, `loop`, `do`, `break`, `continue`, `return`, `with`, `test`, `rust`: each spells a construct in the corpus today (the lowest counts: `union` 2, `errors` 3, `extern` 3, `with` 4, `fn` 5, `static` 5), and no ruling has chosen the replacement spelling that would let it go contextual. Reopen as a keyword-by-keyword decision for 3.0; `keyword_usage.rs` asserts 38 so each cull changes the number on purpose.
- **Voltaic 4 closes the cull at twenty (#524–#527, owner's rulings of 2026-12-15 and 2026-12-28).** The keywords are `data class type where pub import module test rust do loop break else is or and not Self true false`, doc 141 §9's list. The lexer reserves eighteen of them; `and` and `not` are read by the parser from their operands and still lexed as names, so that `voltaic migrate` reads a 3.x binding called `not` (doc 139 §3.3). The twenty words that left the list (`mut const static impl instance newtype deriving errors with continue return given as dyn fn move async unsafe extern union`, including `return`, which the owner culled on 2026-12-28 against doc 141 §7.2's recommendation, and `instance`, which an instance in any file no longer needs, #530) are **contextual**: names wherever a name is meant (`union = 1`, emitted `r#union` where Rust reserves the word), and their 3.x construct only where their neighbours say so (`voltaic_parser.contextual_keywords`). The retired ones are refused there as `VLT0118`, `return` since 2027-01-01; `mut`, `const`, `async`, `given` and `instance` are not refused yet, for the reasons `crates/voltaic-driver/vlt/retired.vlt.md` gives. `keyword_usage.rs` asserts both lists, and the contextual words beside them (`from`, `pattern`, `infix`, `infixl`, `infixr`, `over`, `in`, `ref`, `unit`, `par`, `raw`, `via`).

## Type arguments in angle brackets (#313)

Type arguments in <…> (#313): refused as VLT0118 wherever a juxtaposed spelling exists (write Vec i32, Map K V). Kept, because they have none: lifetime arguments (Parser<'a>, for<'a>), const arguments (Foo<3>, Foo<{N}>), associated-type bindings (impl Iterator<Item = X>), and given <…> signatures. voltaic migrate respells Vec<i32> through fmt (uppercase heads only).

## A plain string literal is not converted to `String` (#15)

`Err "fixed text"` in a function returning `Result _ String` emits `Err("fixed text")`, and rustc rejects it: `&str` is not `String`. Voltaic does not insert `String::from` where Lattice knows the expected type is `String`. Doc 86 §10.1 rules that an ascription pins a type and inserts no conversion, and doc 01 §25.1 declines implicit clones; a conversion that allocates is the same kind of thing. Write `Err "fixed text".to_string!`, or an interpolated literal (`Err "fixed {name}"`), which emits `format!` and is already a `String`. The owner ruled this on #15 Q4; rustc's message stays the diagnostic.

## Voltaic 4: rulings of the design session (#503, #517)

Recorded for Industrial/voltaic#517 from the owner's design session behind #503 (2026-12-15)
and the two rulings of 2026-12-23 that accepted every recommendation in `docs/138 - Voltaic 4
Plan of Plans.md` §6 and the open-question sections of docs 139–141. A row here changes only
by a later owner ruling.

| Construct | From | Reason |
|---|---|---|
| `@field` for receiver fields | — | **Declined 2026-12-15 (owner, #503 ruling 13).** Fields stay bare names and `@` stays the attribute sigil, so a sigil never means two things. What replaces it is the shadowing rule (#516): a local or parameter in a member may not reuse a field's name, so a bare name is never ambiguous between a field and a local |
| Implicit `par` | — | **Declined 2026-12-15 (owner, #503, implicit rulings).** The compiler can prove a comprehension is pure and safe to run in parallel, not that it is faster, and a thread spawn can cost more than the work. `par` stays a word the author writes; the compiler offers a hint and an editor code action instead (#528, doc 141 §8): eligibility is a fact Lattice already has, nothing inserts `par`, and a hint is withheld wherever rustc would refuse the result |
| Always-`move` closures | — | **Declined 2026-12-23 (owner, doc 140 Q16).** It changes which captures the caller may still use, which the implicitness principle forbids. A closure is never written `move`; the emitter writes it only where the closure must own what it captures, and `x@owned` on a capture is the escape hatch (#519) |
| `const fn` on a published function, and `#[must_use]` | — | **Declined 2026-12-23 (owner, doc 140 Q15).** `const` is inferred only for private items, because a published `const fn` is an API promise. `#[must_use]` is not emitted: it adds warnings to every program that ignores a pure result, and the compiler's own lint gate is `-D warnings` (#521) |
| Field punning in record construction | — | **Declined for 4.0 2026-12-23 (owner, doc 141 §13 Q3).** `Point x: x` is written out and the emitter writes Rust's shorthand; the compiler's own source is mostly puns in *patterns*, where the braces already mark the binders, so a pun mark would be needed on nearly every field. It can be added later, as `Point x: y:`, without breaking a program |
| Fallibility read from a call's type (doc 140 §7.2, change 1) | — | **Deferred to 4.x 2027-01-01 (owner, #513 Q3).** Propagation still decides a call can fail by name: the file's and its sidecars' signatures and the finder's `std` tables. A call whose `Result` or `Option` only Lattice's types show, a method on a `std` or foreign type outside the tables (`split_first!`, `.as_ref!`, `rsplit_once`), is not propagated, and a written `?` stays legal on it: 93 of the compiler's 371 written `?` at the 2027-01-01 census. Reading it from the type needs the "fresh binding later used as the payload" rule as a use analysis, and would put `~` across the corpora; #842 tracks it |

### Recorded exceptions

An exception is not a decline: the construct ships, against a stated principle, and this is
where the principle is told so.

| Construct | Principle | Ruling |
|---|---|---|
| `<<<` reads right to left | #321 principle 1 (code reads left to right) | **Kept 2026-12-15 (owner, #503 ruling 8; recorded here under #517).** All four wiring operators stay, `\|>`, `$`, `>>>` and `<<<`. `<<<` is `Control.Category`'s spelling (doc 18, plan 66) and composes right to left; `>>>` and `\|>` read left to right and are what an author writes who wants that. This is the one place the surface reads against principle 1, and it is an exception, not a precedent |
| A written `?` where the compiler does not propagate | #513's sharp ask (`?` is refused) | **Kept 2027-01-01 (owner, #513 Q1, Q2, Q3, Q4).** A written `?` stays legal on a statement whose value is discarded, on the scrutinee of `is` or a condition, on a bare name or field, and on a call the compiler cannot see is fallible, because no 4.0 spelling gives the same Rust there. Only a `?` the compiler supplies is refused (`VLT0118`), and #513's criterion reads *no `?` the compiler supplies remains*. Doc 140 §7.8 has the census |

The research question on #517 (does this belong here or beside the principle?) is answered
here: principle 1 lives in the body of #321, which is an issue and not a file, so the only
document a reader of the repository will open is this one.

### Lifted by the same rulings

| Lifted | By | On |
|---|---|---|
| Deleting the expression-level `&x` / `&mut x` operator (the row under *Declined because it contradicts a published rule*) | owner, 2026-12-23, #503 ruling 11 | **Edited above by #514**, with doc 140 §6's wording, once the borrow fallback shipped: struck through, with its limits. Recorded here so the row's edit is read as a ruling and not a drift |

## Voltaic 4: removed by the construct census (#536)

#536 counted every reachable construct of `docs/GRAMMAR.md` across the compiler's own source,
the examples and the nixos-dotfiles Voltaic tools (`docs/CONSTRUCT_CENSUS.md`). #503 named four
first candidates for deletion. Each witness was checked by hand (doc 144 §2.2's limit 2): each
construct is used in **no** file of the compiler or of the dotfiles corpus, all 253 dotfiles
sources included and not only the 81 that lex, so each existed for its own example. The owner
ruled on 2026-12-28 that the removals the documents propose land without further sign-off,
listed for veto at review. Each still parses, so `voltaic migrate` can read a 3.x file, and is
`VLT0118` anywhere else. `crates/voltaic-cli/tests/concept_budget.rs` holds the surviving count,
so a construct added later needs one deleted.

| Construct | From | Reason |
|---|---|---|
| Operator declaration, `infixl 6 <+> = merge`, `infixr`, `infix` | plan 90 (Voltaic's own) | **Removed 2026-12-28 (#536).** 0 compiler files, 0 dotfiles files. It gave an existing function a second spelling and emitted no item, so the call it lowered to says the same with nothing to learn: a fixity table, three words and a precedence interleave go with it. The entry *added by plan 90* above records why it was admitted; this records why it leaves. `voltaic migrate`'s `operator` rewrite writes every use as the call and deletes the declaration; `tests/unreachable/operator.vlt.md` is the old example, failing |
| Pattern synonyms, `pattern Both a b = (Some a, Some b)` | plan 87 (Voltaic's own) | **Removed 2026-12-28 (#536).** 0 compiler files and 0 dotfiles files by hand: the census's 6 and 1 were its witness, `pattern` then a name then `=`, matching bindings named `pattern`. A use was the pattern substituted at emit time, so the written-out pattern is the same program; view patterns stay declined above for the reason they were. `voltaic migrate`'s `synonym` rewrite substitutes every use and deletes the declaration; `tests/unreachable/synonym.vlt.md` fails |
| `over`, functional update through a path | plan 88 leaf 3 (Voltaic's own) | **Removed 2026-12-28 (#536).** 0 compiler files, 0 dotfiles files. It saved writing a path twice in an assignment, `p.addr.code = doubled p.addr.code`, which is the program it lowered to. The composed selector `(.a.b.c)` stays: it generalises `(.name)` rather than adding a concept, and #503 named only `over`. `voltaic migrate`'s `over` rewrite writes the assignment; `tests/unreachable/over.vlt.md` fails |
| Broadcasting `.+ .- .* ./` | #146 (doc 03 §10.2, reinstated) | **Removed 2026-12-28 (#536).** 0 compiler files, 0 dotfiles files. Four tokens, a Lattice shape analysis and a driver pass for element-wise arithmetic that an iterator chain writes. **No migration rewrite**: Lattice chose among three lowerings (a zip after a length assertion, `array::from_fn`, a scalar map) from the operands' types, which the source does not name, so a textual rewrite cannot know which to write. The refusal's help names the iteration; `tests/unreachable/broadcast.vlt.md` fails |

Not removed, though named beside these: the **composed selector** (above); **ranged
integers** (0 / 1 / 0, but #536 asks only that they be *weighed* with refined `data` and
contracts as one `where` form, a merge rather than a removal, which no document proposes
yet); and the **refinement rows**, whose 0 / 0 / 0 is a witness that does not match the 3.x
surface (doc 144 §2.2's limit 2), not an absence of users.

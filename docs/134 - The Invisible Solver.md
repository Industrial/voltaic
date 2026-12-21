# 134 — The invisible solver

Industrial/voltaic#500. The owner's request of 2026-12-15: a proof costs the author
nothing, or the proof tooling goes. This document records what was built, the answers to
the ticket's research questions, and the measured test that decides whether automatic
obligations stay.

## 1. The owner's ruling (2026-12-21)

| | Ruling | Where it lands |
|---|---|---|
| 1 | **Thresholds.** Keep the solver if at most 10% of the lexer's obligations need a written predicate, there are zero unfixable false alarms, and warm solve time is within doc 88 §4.2's 10× limit | §5 |
| 2 | **What remove means.** Drop automatic obligations only. The annotation-driven refinements that already shipped stay, marked experimental | §6 |
| 3 | **`voltaic lean`** is removed now, unconditionally, with a `docs/DECLINED.md` row | doc 86 §8.7 |
| 4 | **Cut from 3.0.0.** Inferred preconditions (ticket §2) and counterexamples (ticket §3) move to a follow-up | §4 |

## 2. What was built

`voltaic sig --deny panic` asks the solver about every operation that can panic, with no
`where` and no attribute in the source:

| Operation | Obligation |
|---|---|
| `xs[i]` | `0 <= i` and `i < xs.len` |
| `xs[a..b]`, `xs[a..=b]` | `0 <= a`, `a <= b`, and `b <= xs.len` (`b < xs.len` when inclusive) |
| `n / d`, `n % d` | `d != 0`, and for a signed type `d != -1` |
| `a + b`, `a - b`, `a * k`, `-a`, and their compound assignments | the result is in the range of the operands' integer type |
| `unwrap`, `expect`, `unwrap_err`, `expect_err`, `must` | none can be stated: outside the fragment |
| `panic!`, `unreachable!`, `todo!`, `unimplemented!`, `assert!`, `assert_eq!`, `assert_ne!` | none: the program's own panic |

The hypotheses are the ones #248 already collects at a call site: the branch conditions
on the path, loop ranges, the refinements of the enclosing definition and its immutable
parameters. A hand-written loop gets no invariant.

A definition whose obligations are all proved passes the gate. One left open is refused,
with the site, the goal and what the solver could not rule out. Without `--deny panic`
nothing is asked and nothing is printed. Rows, sidecars and the generated Rust do not
change in either case.

The engine was `crates/voltaic-driver/vlt/obligation.vlt`, and its tests were
`crates/voltaic-cli/tests/obligations.rs`.

## 3. The research questions

### 3.1 What `VLT0803` prints, and whether the model is kept (question 1)

It prints the negated goal: *"what is known here does not rule out `i >= xs.len`"*. No
concrete values. The session sends `(check-sat)` and reads one word, and `Verdict` is
`Proved`, `Refuted`, `Unanswered` or `Missing`, so the solver's model is never requested
and Lattice keeps none. Counterexamples (ticket §3) need a `(get-model)` exchange and a
place in `Verdict` to carry it. That is the follow-up's work.

### 3.2 Integer semantics (question 2)

**Corrected by Industrial/voltaic#612.** This section is the finding as it was made, and
it described the encoding that shipped at the time. The refinement stage now follows the
rules below, and §7 says how, what it cost and what is still open.

**The shipped encoding reasoned over unbounded mathematical integers, and that is unsound
for Rust's integers.** A term is a linear combination with `i64` weights, `i + 1` is the
integer after `i`, and no variable has an upper bound. Only `.len` is constrained, to
`>= 0`. Three programs show the gap. Each is accepted by a proof over mathematical
integers, and each panics in Rust:

| Case | Program | Over the integers | In Rust |
|---|---|---|---|
| `i + 1` at `usize::MAX` | `\| i + 1 < xs.len () = xs[i]` | `i < i + 1 < xs.len`, so the index is proved | with overflow checks on, `i + 1` panics; with them off it wraps to 0, the guard passes and `xs[usize::MAX]` panics |
| subtraction below zero | `\| i < xs.len () = xs[i - 1]` | `i - 1 < i < xs.len`, so the upper bound is proved | at `i = 0`, `i - 1` panics, or wraps to `usize::MAX` and the index panics |
| signed overflow | `\| n > 0 = n + 1`, and `\| d != 0 = n / d` | `n + 1 > 0`; a non-zero divisor is enough | `i32::MAX + 1` panics or wraps negative; `i32::MIN / -1` panics in every build |

**The answer for an automatic obligation, which is what may remove `panic`:**

1. **Arithmetic is itself an obligation.** Every integer `+`, `-`, `*` and negation must be
   proved to stay in the range of its type. Rust panics on overflow when overflow checks
   are on, so an operation that can overflow can panic.
2. **A goal needs a written type.** The range comes from a parameter's signature, a field's
   declaration, an ascribed local or `.len`. With no written type there is no range, and
   the obligation is reported as outside the fragment. It is never assumed to fit.
3. **Every typed name is bounded** by its type's range, and every `.len` by `isize::MAX`.
4. **`usize::MAX` and `isize::MAX` are symbols, not 64-bit constants**: `isize::MAX` is at
   least 32767 and at most `i64::MAX`, and `usize::MAX = 2 * isize::MAX + 1`. A proof
   therefore holds on every target Rust supports.
5. **One open arithmetic obligation makes every other proof in the definition
   conditional.** The hypotheses were read from guards over unbounded integers. A guard
   holding `i + 1` means what the integers say only if `i + 1` did not wrap. Until that is
   proved, a proof that used the guard is reported as *holds only if the arithmetic in
   this definition does not overflow*, and the definition keeps `panic`.
6. **Signed division needs `d != -1` as well as `d != 0`.** This is stronger than needed
   (only `MIN / -1` overflows) and is the sound side.
7. **An index is an obligation only on a name whose written type is a slice, an array or a
   `Vec`.** A user `Index` impl or a map lookup can panic for reasons `.len` does not
   describe.

The fixtures were `crates/voltaic-cli/tests/obligations/overflow_add.vlt`,
`overflow_sub.vlt` and `overflow_signed.vlt`, and the tests beside them asserted that the
gate refused each and proved none of their obligations. They left the tree with the
engine (§6), and are in the history at the commit that added this section.

**The annotation-driven refinements that shipped did not follow these rules until #612.**
The same three shapes, written against a refined function, were accepted:

```voltaic
get : &[u8] -> usize -> u8
get (xs where i < xs.len) i = xs[i]

next xs i =
  | i + 1 < xs.len () = get xs i
  | _                 = 0
```

`voltaic build` proved `i < xs.len` at the call from `i + 1 < xs.len`, and at
`i = usize::MAX` in a build without overflow checks the refinement is false when `get`
runs. A shipped refinement is erased and removes nothing from a row, so no Rust changed
because of this. It was a false proof all the same, and it was one of the reasons §6
marked the feature experimental. `voltaic build` now refuses that call with `VLT0803`
(§7).

### 3.3 What Lattice puts in a row, and what it misses (question 3)

In the row today: `unwrap`, `expect`, `unwrap_err` and `must` (by method name), a parallel
comprehension, the length assert of a broadcasting operator (#146), and a contract checked
at run time (`@checked`, #155).

Not in any row: indexing, slice ranges, integer division and remainder, arithmetic
overflow, `expect_err`, and every panicking macro (`panic!`, `unreachable!`, `todo!`,
`unimplemented!`, `assert!` and its relatives). The ticket's first section assumed the
first four were already there. They were not, so *"a proof removes `panic` from the row"*
meant in practice that the gate counted `panic` for a definition only when one of its
obligations was open, and the row printed by plain `voltaic sig` never changed.

### 3.4 Does indexing need the array theory? (question 4)

No. An index obligation speaks only of the index and `.len`, which is linear integer
arithmetic. The array theory #134 defers would be needed to reason about an element's
value, and no panic obligation does that. The lexer did not test this: it holds no index
and no slice expression at all (§5).

### 3.5 Inferred preconditions across files (question 5)

Not answered. Ticket §2 is cut from 3.0.0 by ruling 4.

## 4. Cut from 3.0.0

- **Inferred preconditions** (ticket §2): a private, unsigned function gaining the
  precondition its body needs, checked at its call sites and printed by `voltaic sig`.
- **Counterexamples** (ticket §3): the solver's model under a failed obligation. §3.1 has
  what it needs.

Both move to a follow-up ticket, and both depend on §6.

## 5. The keep-or-remove test

Run on 2026-12-21 against `crates/voltaic-lexer/vlt` at the commit that added the engine:
9 files, 2,134 lines, no source change.

```
VOLTAIC_SOLVER=z3 voltaic sig --deny panic crates/voltaic-lexer/vlt
obligations: 79 generated, 0 proved, 2 proved only if earlier arithmetic does not
overflow, 35 unproved, 42 outside the fragment
error: 36 definition(s) carry an effect `--deny panic` refuses
```

### 5.1 What was generated

| Operation | Obligations |
|---|---:|
| index | 0 |
| slice range | 0 |
| division, remainder | 0 |
| arithmetic | 61 |
| `expect` | 18 |
| **total** | **79** |

**The lexer holds none of the four operations the ticket's first section names.** It
reads through `.get (..)` with `.unwrap_or`, so every obligation is either arithmetic
(§3.2 rule 1) or an `expect`.

### 5.2 How each one stands

| Standing | Count | What they are |
|---|---:|---|
| proved, no change | **0** | |
| proved, but conditional (§3.2 rule 5) | 2 | `i + 1` and `i - 1` in `split_format_spec`, beside open obligations on the same counter |
| unproved by the solver | 35 | a counter stepped in a hand-written loop (`i += 1` after `toks.get i`, `depth += 1`, `width += 1`); `start + 1` on a parameter; `text.len () - 1` |
| outside the fragment: no written type | 15 | a tuple field of a span (`span.0 + base`), a lambda's parameter |
| outside the fragment: an operand is a method call | 9 | `cur.pos () - 2`, `l.len () - l.trim_start ().len ()` |
| outside the fragment: `expect` | 18 | `indents.last ().expect "indent stack is never empty"`, `cur.bump ().expect "not at eof"` |

### 5.3 What each would need

The lexer was not rewritten. Each shape was instead reproduced in a scratch file and the
smallest change that discharges it was found there, so the column below is what a rewrite
would cost, measured per shape and not per site.

| Needs | Count | Share | Evidence |
|---|---:|---:|---|
| nothing | 0 | 0% | |
| an ordinary guard | 37 | 47% | `\| i < toks.len () = i += 1`, `\| text.len () >= 1 = text.len () - 1` and `\| depth < 2147483647 = depth += 1` each prove. The guard restates what `toks.get i` already established, or bounds a nesting counter by `i32::MAX` |
| a written predicate, or more | 24 | **30%** | The 15 untyped operands have no range until a type is written, and then need a fact about the caller's value (`span.1 + base` fits). The 9 method-call operands need a typed rebinding first. A refinement cannot be written on a method at all (`RULE_METHOD`), and no predicate can name `usize::MAX` |
| cannot be fixed by a guard | 18 | 23% | every `expect`. Each is correct by an invariant of a mutable `Vec` or of the cursor, held across a hand-written loop, which the ticket declares out of reach. Removing one means rewriting it to an `else` arm with an invented fallback, which is deleting the operation, not proving it |

Leaving the 18 `expect` sites out, on the reading that they are not obligations the
ticket's first section lists: 61 obligations, 0 proved, 37 need a guard (61%), 24 need a
written predicate or more (39%).

### 5.4 Solve time

Wall time of the whole `voltaic` process, release build, median of 7 runs, on a 32-core
machine that two other builds were using:

| Run | Time | Solver queries |
|---|---:|---|
| `sig --deny io` (parse and analyse, no solver) | 24 ms | 0 |
| `sig --deny panic`, empty cache | 45 ms | 29 asked, 38 repeats remembered within the run |
| `sig --deny panic`, warm cache | 27 ms | 0 asked, 67 remembered |

So the solve costs about 21 ms cold and about 3 ms warm, against 24 ms to parse and
analyse the same nine files: **0.9× cold and 0.1× warm**. Transpiling also emits, so the
ratio against a full transpile is lower still. Doc 88 §4.2's limit is 10×.

### 5.5 Against the thresholds

| Threshold | Measured | Result |
|---|---|---|
| at most 10% of obligations need a written predicate | 30% (39% without the `expect` sites) | **fails** |
| zero unfixable false alarms | 18 | **fails** |
| warm solve within 10× of transpile | 0.1× | passes |

**The test says remove.** Time was never the problem. The lexer is correct code whose
safety rests on loop invariants and on `Option`, and the fragment can state neither.

## 6. What was done with the result

**Automatic obligations are removed.** The commit after the test deletes
`crates/voltaic-driver/vlt/obligation.vlt`, its place in `voltaic sig --deny panic`, and
`crates/voltaic-cli/tests/obligations.rs` with its fixtures. `--deny panic` is again a
bound on the row and nothing more. The engine and its tests are in the history, three
commits back from the removal, for whoever takes the question up again.

**The annotation-driven refinements stay, marked experimental**, by ruling 2: refined
parameters, refined `data` (#52), contracts (#155), ranged integers (#156) and the wider
fragment (#134). Experimental meant three things when this was written, and means two
since #612:

- ~~A proof does not account for overflow.~~ **It does since #612** (§7).
  `crates/voltaic-cli/tests/refine_overflow/` holds the three cases of §3.2 written
  against a refined function. `crates/voltaic-cli/tests/refine_overflow.rs` asserted the
  solver still accepted them, and now asserts each is refused.
- **The compiler's own crates use none of it** (`benchmarks/REPORT.md`, Refinements), and
  the one crate it was tried on proved nothing automatically.
- **Whether they stay is a separate ticket**, as the ruling says. The surface may change
  or go in a later release without the notice a stable feature gets.

Nothing a 3.0.0 program emits depends on a refinement proof. A refinement is erased, the
two run-time checks (#52's boundary check and `@checked`) run whatever the solver said,
and the generated Rust of every example and every crate is unchanged by this ticket.

**What would change the verdict.** The lexer's failures have two causes, and neither is
solve time:

1. **No loop invariants.** 35 of the 79 obligations are a counter stepped in a
   hand-written loop. The ticket puts invariant inference out of scope, and that one
   decision accounts for most of the count.
2. **`Option` is outside the fragment.** 18 are an `expect` on a value the code knows is
   there. A fragment that related `xs.last ()` to `xs.len > 0` and `xs.get i` to
   `i < xs.len` would remove some of these and several of the guards in §5.3.

A crate that indexes would be a fairer subject for the four operations the ticket names,
because the lexer has none of them. That is a caveat about the test, not about its
result: the owner chose the lexer, and the lexer is how this compiler is actually written.

## 7. The sound encoding (Industrial/voltaic#612)

§3.2 found that the shipped refinements proved over unbounded integers. This section is
the fix. It changes what the solver is told and nothing about the surface: no new syntax,
no new diagnostic code, and no change to any generated Rust.

### 7.1 Side conditions, not bit-vectors

The ticket allowed either. The encoding stays in linear integer arithmetic (`QF_UFLIA`)
and gains range and no-overflow side conditions. Bit-vectors were not used for the
arithmetic fragment, for three reasons:

- **A bit-vector needs a width for every name**, so a query with one untyped local could
  not be built at all. With side conditions a name needs a type only where arithmetic is
  done on it, and a comparison of two untyped names still proves what it proved before.
- **`usize` has no one width.** Rule 4 wants a proof that holds on every target. In the
  integers that is one symbol with two bounds. In bit-vectors it is a query per width.
- **The fragment is linear.** Normalising `(i - 1) + 1` to `i` is what the term
  representation does, and it is valid over the integers as long as each step is known to
  fit, which is exactly what a side condition records.

The bit-vector route of #134, for predicates with a bit operation or a `wrapping_`
method, is unchanged.

### 7.2 What the solver is now told

**A predicate is a statement about integers.** `(xs where i + 1 < xs.len)` means what the
integers say. A caller proves it as written and the function's body assumes it as written,
so the two always agree.

**An expression Rust evaluates means that only where it did not overflow.** A guard, a
loop range, a `case` subject, a constructor's arguments, an argument to a refined function
and a result are all computed in a fixed-width type. Reading one into a term records a
*fit* for every `+`, `-`, `*` and negation in it: the value at that step, and the integer
type it is computed in. `(i + 1) - 1` records both `i + 1` and `i`.

| Where the expression stands | What its fits become | Why |
|---|---|---|
| a hypothesis: a guard, a negated guard, a loop range, a matched literal | a premise, `fits => fact` | where the arithmetic wrapped, or would have panicked, the guard says nothing about the integers |
| a goal: an argument or a result substituted into a predicate | a conjunct, `fits and fact` | the callee receives the value Rust computed, so the proof must show it is the value the integers give |

A premise is per hypothesis. That is rule 5 made exact: one guard whose arithmetic may
overflow does not make the other hypotheses of the definition conditional, only itself.
A negated guard keeps the same premise, because `!(i + 1 < n)` is as much in doubt as
`i + 1 < n` when `i + 1` wrapped.

**The type of a fit** is the first of these that applies (rule 2):

1. the written integer type of a parameter in the term, if the clause never rebinds that
   name;
2. `usize`, if the term holds a `.len`;
3. the same, taken from the other side of the comparison, since Rust compares two values
   of one type;
4. for an argument, the callee's written parameter type; for a result, the function's
   written result type; for a measure's equation, the measure's result type.

With none of those the fit has no type, and **it is never assumed to hold**: as a premise
it makes its hypothesis say nothing, and as a conjunct it makes its goal unprovable.

**Ranges** (rules 3 and 4):

- a parameter with a written integer type that its clause never rebinds is within its
  type's range;
- every `.len` is at least 0 and at most `usize::MAX`;
- a `.len` of a parameter written as a slice, an array, a `Vec` of a scalar, a `str` or a
  `String` is at most `isize::MAX`. **This narrows rule 3**, which said every `.len`:
  a `Vec<()>` may hold `usize::MAX` elements, so the bound is given only where the element
  is known to have a size;
- an application of a measure is within the measure's result type;
- `isize::MAX` is a symbol, at least 32767 and at most `i64::MAX`, and
  `usize::MAX = 2 * isize::MAX + 1`. The fixed-width types are constants.

**`@checked`** is the one place a predicate is weaker inside its function than it is
written. A clause the solver could not prove is asserted by Rust at run time, and that
assertion wraps like any other expression. So inside a `@checked` function its own
refinement is a hypothesis with a premise, as a guard is, and so is its postcondition at a
caller. In a function without `@checked` every caller proved the predicate over the
integers, and it is assumed as written.

### 7.3 The seven rules of §3.2

| Rule | Standing |
|---|---|
| 1. arithmetic is itself an obligation | done, as the conjunct on a goal |
| 2. a goal needs a written type | done; the type sources are listed above |
| 3. every typed name is bounded | done, with the `.len` correction above |
| 4. `usize::MAX` and `isize::MAX` are symbols | done |
| 5. an open arithmetic obligation makes other proofs conditional | done more precisely: each hypothesis is conditional on its own arithmetic |
| 6. signed division needs `d != -1` | does not arise: division and remainder are outside the fragment (`RULE_DIVISION`), as before |
| 7. an index is an obligation only on a slice, an array or a `Vec` | does not arise: the shipped refinements generate no index obligation. The `isize::MAX` bound on a `.len` follows the same written-type test |

### 7.4 What is refused, and what is still proved

`crates/voltaic-cli/tests/refine_overflow/`, checked by `refine_overflow.rs`:

| Fixture | Program | Verdict |
|---|---|---|
| `add.vlt` | `\| i + 1 < xs.len () = get xs i` | refused: `i + 1` in `usize` |
| `sub.vlt` | `\| i < xs.len () = get xs $ i - 1` | refused: `i + -1` in `usize`, as the term prints |
| `signed.vlt` | `\| n > 0 = positive $ n + 1` | refused: `n + 1` in `i32` |
| `add_guarded.vlt` | `\| i < xs.len () && i + 1 < xs.len () = get xs $ i + 1` | proved |
| `sub_guarded.vlt` | `\| i > 0 && i < xs.len () = get xs $ i - 1` | proved |
| `signed_guarded.vlt` | `\| n > 0 && n < 1000 = positive $ n + 1` | proved |
| `proved_own.vlt` | `after xs (i where i + 1 < xs.len) = get xs i` | proved: the refinement is a fact |
| `checked_own.vlt` | the same function under `@checked` | refused: the assertion may have wrapped |
| `untyped.vlt` | `\| at + 1 < 100 = limit at`, `at` a local with no written type | refused: no type, so no range |

A refusal is `VLT0803`, the code an unproved refinement already had. When the goal would
follow over the unbounded integers the message says so and names the arithmetic:

```
this call does not establish `i < len xs`, which `get` requires: it would follow if this
arithmetic could not overflow, and nothing known here rules that out: `i + 1` in `usize`
```

That sentence costs one more query, asked only after a refusal.

**Every program in `tests/refine/` is proved as before**: all 17 behave as their
expectation says, and none relied on unbounded arithmetic. The `VLT08xx` cases in
`crates/voltaic-cli/tests/ui/` print what they printed.

### 7.5 Solve time

Wall time of `voltaic build` over the 17 programs of `tests/refine/`, one process per
program, release build, on a 32-core machine at a load average above 30. Each figure is
the median of 21 sweeps, taken in three interleaved rounds of seven.

| | Before | After |
|---|---:|---:|
| distinct queries in the corpus | 44 | 45 |
| cold cache, whole sweep | 190 ms | 198 ms |
| warm cache, whole sweep | 31 ms | 32 ms |
| cold, range over the 21 sweeps | 138–345 ms | 138–290 ms |

**The difference is inside the noise.** The medians of the three rounds were 196, 202 and
145 ms before and 186, 187 and 204 ms after, so a round varies more than the two columns
differ. A cold sweep is dominated by starting Z3 once per program: cold less warm is about
9 ms a program, and `docs/COMPILER.md` §6 has the startup cost. The added assertions are
linear facts over a handful of names. Doc 88 §4.2's limit is 10× transpile, and nothing
here moves toward it.

### 7.6 What is still open

- **A local has no type here.** Lattice infers one, and this stage does not ask it, so
  arithmetic on a local with no parameter or `.len` beside it has no range. A guard such
  as `| at + 1 < 100` on such a local proves nothing. The fix is to pass the inferred
  types in; it is not a soundness question.
- **`.len` is taken to be a length.** A field or a method named `len` on a user's own type
  is read as a `usize` that is not negative. That was true before this ticket and still
  is.
- **A bit-vector predicate uses 64 bits for `usize` and `isize`** (`integer_width`). Rule 4
  is met for integer arithmetic and not for the bit-vector route of #134.
- **A postcondition with arithmetic is not learned across files.** A sidecar records a
  postcondition's text and not whether it was proved or is asserted under `@checked`, so
  `ensured_published` now drops one whose side is a sum. Within a file it is learned as
  before.
- **An equation that cancels a function keeps no type for its arguments.** In
  `f (i + 1) - f (i + 1)` the application disappears from the term, and the `i + 1`
  inside it is kept as a fit that never holds.

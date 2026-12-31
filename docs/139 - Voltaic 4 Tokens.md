# Voltaic 4 — Tokens: `and` `or` `not`, bare lambdas, no unit tail, `!` calls, macros as functions

Status: `designed`, awaiting the owner at gate G0 (doc 138 §3.2)
Programme: Industrial/voltaic#503, batch 0 agent A of `docs/138 - Voltaic 4 Plan of Plans.md`
Tickets: #506, #507, #508, #509, #510
Written 2026-12-23 against `plan/v4` at `3b8ae0ca` (3.1.0 plus doc 138).

This is the wave-1 design document each of the five tickets asks for, written as one
because the five share two tokens (`!` and `->`), one rewrite order and one both-spellings
window. It decides nothing doc 138 §6 already decided: the owner accepted every §6
recommendation as a ruling on 2026-12-23 (#503), and this document builds on Q4, Q6, Q7,
Q8, Q9 and Q10 as given. Where the design meets a question §6 did not ask, §12 states it
with a recommendation, and the body says *provisional (§12 OQn)* where it relies on one.

Examples marked **4.0** are written as they will look after the whole release, so they use
dotted paths (#512) and no `?` (#513); neither is this document's to design. Examples
marked **3.x** are today's spelling.

---

## 1. What was read, measured and run

Read: doc 138 in full where it touches these tickets (§1, §2, §3.1–3.4, §4, §6.1–6.2,
§6.6); #503 and its ruling comment; #506–#510; `AGENTS.md`; `docs/GRAMMAR.md` §1.1, §1.4,
§1.6; `docs/MIGRATION.md` §3.11; doc 55 §1.6; doc 64 (macro invocation); doc 86 §7.4;
the lexer (`scan`, `lex`, `token`), the parser's `operand` (lambda, `macro_call`,
`unit_tail`), `expr` (`unary_op`, `starts_argument`), `signature`, the emitter's macro and
`print` paths, `voltaic-diag`'s code catalogue, and `tree-sitter-voltaic/grammar.js`'s
`lambda`, `macro_call`, `condition`, `is_test` and `operator`.

### 1.1 Counts

Counted over the ```` ```voltaic ```` blocks of `.vlt.md` files with string literals and
`--` comments blanked, so these are close to lexer counts but still regex counts (the
script is `.tmp/v4/tokens-census.py`, not committed). "compiler" is
`crates/*/vlt/**`, 269 files; "examples" 100; "tests" `crates/*/tests/**` and `tests/**`,
875.

| Spelling | compiler | examples | tests | Ticket |
|---|---|---|---|---|
| `&&` | 2,549 | 13 | 110 | #506 |
| `\|\|` | 1,275 | 2 | 14 | #506 |
| prefix `!` (includes `@!` attributes and `data !Copy`) | 2,002 | 7 | 39 | #506 |
| a test `… is P … \|\|` on one line, unparenthesised or not | 17 | 1 | 5 | #506 |
| bindings named `and` or `not` | 0 | 0 | 1 | #506 |
| `\x ->` lambda (not `\->`) | 2,592 | 30 | 100 | #507 |
| genuine nullary lambda `(\->`, `$ \->`, `= \->` | 57 | 0 | 4 | #507 |
| typed lambda parameter `\x : T` | 7 | 0 | 4 | #507 |
| lambda as a bare juxtaposed argument | 0 | 0 | 0 | #507 |
| `\() ->`, `\(a, b) ->` | 0 | 0 | 4 | #507 |
| a line holding only `()` | 632 | 114 | 462 | #508 |
| a whole signature `name : ()` | 2 | 101 | 463 | #508 |
| a result `-> ()` in an arrow signature | 521 | 17 | 53 | #508 |
| `name! \->` macro call | 4,361 | 522 | 780 | #510 |
| of which `format`/`print`/`println`/`eprintln`/`write`/`panic` | 2,168 | 511 | 740 | #510 |
| of which the `assert` family | 1,632 | 8 | 11 | #510 |
| of which `vec` | 519 | 0 | 24 | #510 |
| verbatim body glued, `name![…]` | 1 | 11 | 8 | #510 |
| verbatim body spaced, `name! {…}` | 8 | 2 | 7 | #510 |
| indented verbatim body | 0 | 1 | 2 | #510 |
| bare nullary macro `unreachable!` | 1 | 1 | 0 | #509/#510 |
| `x.f ()[i]` (a no-argument call indexed) | 6 | 0 | 0 | #509 |
| `!=` glued to a name, `a!=b` | 0 | 0 | 0 | #509 |

Macro names seen across all three corpora (with prose): `format` 2,011, `println` 1,293,
`assert_eq` 1,067, `vec` 583, `assert` 579, `write` 63, `eprintln` 43, `writeln` 18,
`include_str` 17, `unreachable` 12, `matches` 12, `print` 10, `thread_local` 9, `env` 8,
`eprint` 7, `rsx` 6, `panic` 6, `assert_ne` 6, `compile_error` 4, `debug_assert` 3, and
single digits of `stringify`, `concat`, `effect`, `cfg` and five `macro_rules!` defined in
`rust` blocks (`loud`, `width`, `pair`, `caps`, `m`). Every one is a std macro, a crate
macro reached through a verbatim body (`rsx`, `effect`), or a `macro_rules!` in the same
file. That is what makes §7.1's recognition rule complete for this repository.

### 1.2 Five findings the tickets do not state

1. **VLT0113 detects nothing, by its own plan's measurement.** Doc 55 §1.6, corrected
   after building it: the unit-tail rule *"fires on 93 of 93 correct `()`-returning
   functions … and on 0 incorrect ones, and no program could be constructed that it
   rejects and that is wrong"*. #508 deletes a rule whose own author recorded that it
   catches nothing; the case against it is already written.
2. **A body ending in a statement has no type at 3.1.0.** `main =` with no signature, its
   last line a binding, is `VLT0128` *"cannot infer a signature for `main`"*: Lattice
   reaches `?7` and stops (probe run on the 3.1.0 binary, `.tmp/v4/probe/probe4.vlt`). No
   corpus file has a signature-free `main`; every one of the 101 example `main`s writes
   `main : ()`. So #508 is a **Lattice** change, not only a parser deletion: a statement
   tail must give the block type `()`.
3. **`()` as the empty argument list is position-dependent today, and `!` fixes it.**
   `pair v.len () 3` emits `pair(v.len, (), 3)` at 3.1.0: in argument position, with more
   arguments after it, the `()` is a unit argument and `v.len` a field read (probe 2). The
   no-argument reading holds only when nothing follows. `pair v.len! 3` has one reading.
   This is also the migrator's trap: #509's rewrite must work on `Expr::Call` nodes with
   no arguments, never on the text ` ()`.
4. **Parentheses around a pattern test vanish from the Rust, and around `!` they do not.**
   The emitter unwraps `Paren(Is …)` (`emit/expr.vlt.md:300`), so `(head is None) || s > 2`
   and `head is None || s > 2` emit the same bytes; `(!v.is_empty ()) == false` keeps its
   parentheses (probe 5). That pair decides two things below: the `or`-after-`is`
   disambiguation can be added by the migrator at no cost to the identity gate, and `not`
   must bind exactly as Rust's `!` does or the gate fails on every rewritten negation that
   sits under a comparison.
5. **The tree-sitter grammar already merges a call statement into the next binding.** At
   3.1.0, `assert_eq a b` on one line and `w = 1` on the next parse as **one** binding whose
   pattern is `assert_eq a b w`, with no `ERROR` node; so does `print "x"` before a binding
   (`.tmp/v4/ts-tokens/cases/call_line.vlt`, run on the unmodified grammar). Today it hides
   behind `name! \-> …`, which `macro_call` parses. #510 turns 6,000 macro calls into
   exactly this shape, so the grammar fix is a precondition of #510's tree-sitter wave, not
   a nicety (§10 R4).

### 1.3 The tree-sitter probe

`AGENTS.md` requires running inputs rather than reading rules. A copy of the grammar was
patched in `.tmp/v4/ts-tokens/` (`patch2.py`, `conflict.py`, `iterate.sh`): the lambda
takes an optional backslash, the bare form's parameters are names, `_`, parenthesised
patterns and **parenthesised** typed parameters; `and`, `or`, `not` join the flat
expression run; a ladder condition splits on `and` as well as `&&`. `tree-sitter generate`
then needed seven declared conflicts, each a GLR fork settled by the `->`:

```
[_expression_part, lambda]  [wildcard, lambda]  [equation, _pattern, _expression_part, lambda]
[_pattern, lambda]  [_pattern, _expression_part, lambda]  [_expression_part, typed_parameter]
[_expression_part, lambda, else_clause]
```

An **unparenthesised** typed parameter could not be made to generate at all — `unit =
identifier • ':'` is a real conflict between a parameter and an ascription — which is the
evidence for §4.1's rule that a typed parameter is bracketed. The cases in
`.tmp/v4/ts-tokens/cases/{lambda,lambda_edge,words,bang}.vlt` parse with no `ERROR`; what
each produced is in the ambiguity table, §4.1, and in §3.1 and §6.1.

---

## 2. What the five share

### 2.1 The window is internal

Q4 ruled *no 3.2.0 from the window*; `main` becomes `4.0.0-dev`. So the both-spellings
phase is never seen by a user. Users meet 3.1.0 and then 4.0.0, through `voltaic migrate`
(Q5: the 4.0 migrator reads 3.x). The window's additivity therefore has to hold over **this
repository's** corpora and compiler — which is exactly what doc 138 §3.1's additive
invariant checks — and not over every conceivable 3.x program. Two rules below lean on this
(§3.3 for `and`/`not` as names, §7.3 for glob imports), and each says so.

### 2.2 Order

The plan's commutation table (doc 138 §3.2, batch 1 A) names three pairs from these
tickets; the design confirms them and adds two:

| Must run first | Before | Why |
|---|---|---|
| #510 macro rewrite | #509 call rewrite | `name! \->` means a macro call until the macro rewrite removes it; only then can a bare glued `name!` mean one thing |
| #510 macro rewrite | #507 lambda rewrite | the macro arguments are spelled `\->`; dropping backslashes first would leave `name! -> a`, which nothing reads |
| #506 word rewrite | #509 call rewrite | not a parse conflict (§6.1: prefix and postfix `!` are told apart by adjacency) but a review one: one `!` meaning per diff |
| #506's `or` bracketing | #506's `\|\|` → `or` | the same rewrite page, in that order: `x is A \|\| y` must become `(x is A) or y`, never `x is A or y` |
| #508 | (commutes with all four) | it touches `()` lines and `: ()` signatures only; #509's rewrite reads `Call` nodes and never a lone `()` line |

### 2.3 Doc 138 §4.4: the split is not needed

Doc 138 fact 4 and §4.4 make batch 3 A two PRs with a crossing between them *if* a bare
glued `name!` cannot be read both ways. It can, under §7.1's recognition rule, for this
reason:

- for a name §7.1 recognises as a macro, the 3.x macro reading and the 4.0
  no-argument-call reading emit the same `name!()`. `unreachable!` is spelled identically
  in both and means the same;
- for a name §7.1 knows is **not** a macro (a Voltaic function, local or parameter, a
  method `x.f!`, an associated function `T.f!`), the 3.x reading is a macro call of a
  non-macro, which rustc rejects — so no compiling file in the corpus contains one, and the
  4.0 reading is purely additive;
- for a name it knows neither way, the window keeps the 3.x reading (a macro call). The
  fallback flips to *function* at refusal (batch 10), where a wrong guess is loud
  (`E0425`/`E0423`), never silent. *Flipped 2026-12-31, after batch 10:*
  `macro_names.vlt.md`'s `names_a_function` answers rule 5 for a bare `name!`, so a name
  known neither way is a function, and `retired.vlt.md` refuses a bare `f ()` with the rest.
  The corpora carried one such call that the flip changes, `counter ()` in
  `tests/check/mut_unknown_receiver.vlt.md`, and every corpus and the hermetic bootstrap
  were byte-identical across it.

`name! \->` and a verbatim body keep their 3.x readings throughout the window. So batch 3 A
stays one PR, #510 then #509, and §10 R3 (doc 138's) can be closed at G0 if the owner
accepts §7.1.

### 2.4 Diagnostics

Every retired spelling is `VLT0118` (`RetiredSpelling`) with a help naming the 4.0
spelling, as 3.0 did (`MIGRATION.md` §3.11). New refusals take parser-band numbers; this
document proposes **VLT0170–VLT0174**, unused today (the band has 169–179 free). The
catalogue is shared with the other two batch-0 designs, so the integrator assigns the final
numbers; the names below are what matter. `VLT0113` (`UnitTail`) is deleted and its number
is never reused (`code.vlt.md`'s rule). *Allocated 2026-12-23 by doc 138 §3.8: these five
numbers stand unchanged.*

| Code | Name | Ticket | Fires on |
|---|---|---|---|
| `VLT0170` | `OrAfterIs` | #506 | an `or` that continued a pattern after `is` and left a token no pattern can be followed by |
| `VLT0171` | `LambdaShape` | #507 | a bare lambda in argument position; an unbracketed typed parameter; a constructor pattern as a parameter |
| `VLT0172` | `ApplyAfterCall` | #509 | a juxtaposed operand after a `!` call at the head of an application, `f! x` |
| `VLT0173` | `GluedNotEqual` | #509 | `name!=` with no space before the `!` |
| `VLT0174` | `MacroAmbiguous` | #510 | a called name that is both a Voltaic definition and a `macro_rules!` in the same file |

---

## 3. #506 — `and`, `or`, `not`

### 3.1 The 4.0 spelling and the grammar

```voltaic
-- 4.0
ready  = loaded and not stale or forced
either = (head is None) or shapes[2] is Shape.Dot
tight  = head is None or Some 0
bits   = (not mask) & flags

bucket o =
  | o is Some n and n > 5   = 1
  | o is Some 0 and (a or b) = 2
  | _                       = 0
```

**Precedence is Rust's, with the words in the symbols' places.** Nothing moves:

| Binds (tightest first) | 3.x | 4.0 |
|---|---|---|
| prefix | `-x` `!x` `*x` `&x` `~x` | `-x` **`not x`** `*x` `&x` `~x` |
| … `as`, arithmetic, shifts, `&`, `^`, `\|` | unchanged | unchanged |
| comparison, `is` | `==` `!=` `<` … `is` | unchanged |
| conjunction | `&&` | **`and`** |
| disjunction | `\|\|` | **`or`** |

**`not` binds as Rust's `!` does — a prefix operator, tighter than every binary operator.**
*Provisional (§12 OQ1)*: doc 138 asked this design to settle `not` against `is`, and §6
did not. The reasons, in order of weight:

- the identity gate (§1.2 finding 4): `not` with Python's precedence makes every `!e`
  under a comparison need brackets, and brackets around a negation survive into the Rust,
  so the migrator could not produce byte-identical output for those sites;
- Q9 rules that `not x` is also bitwise not; Python's precedence would make
  `not mask & flags` mean `!(mask & flags)`, a silent change of value against every Rust
  reader's expectation;
- Haskell, which Voltaic's application already follows, has `not` as a function, so
  `not x == y` is `(not x) == y` there too.

Its cost is the case doc 138 named: `not x is Some _` is `(not x) is Some _`, which rustc
rejects (`E0600`, `!` on an `Option`). The negated test is written `not (x is Some _)`,
which the emitter writes `!matches!(x, Some(_))` — the brackets vanish (finding 4). For a
`bool` operand, `(not a) == b` and `not (a == b)` agree, so the reading can only surprise on
`<`/`>` between booleans, which neither corpus contains.

**`or` after `is` continues the pattern** (Q8, ruled). The pattern run after `is` takes
`or P` for every following `P` that parses as a pattern, as it does today, and ends at the
first token that cannot continue a pattern. `head is None or Some 0` is one test with two
alternatives. A disjunction whose left operand is a test brackets the test.
`x is A or y > 0` reads `A or y` as the pattern and then meets `>`: **`VLT0170`**, whose
help writes `(x is A) or y > 0`. A run that ends cleanly but binds a name in a value
position — `x is A or b` — is already `VLT0140` (`PatternTestBinds`); its help gains the
same sentence when the binder came after an `or`. In a ladder row, where a test may bind,
`| x is A or b =` reaches rustc as `A | b`, which is `E0408` (*variable not bound in all
patterns*); that is rustc's check and stays rustc's, with a `check/` fixture (§3.6).

**Ladder conditions split on `and`** where they split on `&&`: `| o is Some n and n > 5 =`
is the binding test, then a guard, exactly as `&&` is today
(`tree-sitter-voltaic`'s `condition`, and the parser's `ConditionOperand` list).

**Bitwise:** `&`, `|`, `^` stay symbols; `not` is the only spelling of `!`; `and`/`or` are
the short-circuit pair and nothing else (Q9).

**Keywords.** `and` and `not` are added to the reserved list (`keyword.vlt.md`; the
integrator owns that file, doc 138 §3.1). `keyword.vlt.md`'s test that lists `and` and
`not` among names that must *not* reserve loses both. `or` is already a keyword. A member or
path segment may still be named `and` or `not` (`x.and y`, `Not.not`), as any keyword can
after `.` since heimdall G19. #527's final count gains two, as #503 planned.

What is **not** touched: `@!` (an inner attribute), `data !Copy` (a declaration marker
before a type name), `-- !` (an inner doc comment), and `!` in type position. None is
prefix negation of an expression.

**GRAMMAR.md rows.** §1.4 gains *Boolean operators* — `SUGARED`, `and`/`or`/`not` written
`&&`/`||`/`!`, evidence `examples/boolean_words.vlt.md` (new) — and *Operators and
precedence* says the words replace the symbols at the same rungs. *A pattern test as a
value* changes *"under `!(…)`, an operand of `&&` and `||`"* to *"under `not (…)`, an
operand of `and` and `or`"*, and gains the `or`-continues sentence with
`crates/voltaic-cli/tests/ui/or_after_is.vlt.md`. §1.6's *Guards*, *match* and
*`while`* rows change `&& g` to `and g` and `if !(c)` to `not (c)`; the `while` fold
(`emit/control.vlt.md:450`) keys on `UnaryOp::Not`, which `not` produces, so it survives
unchanged.

### 3.2 Lowering

`and` → `&&`, `or` → `||`, `not` → `!`. The AST is unchanged: the parser produces the
same `BinaryOp::And`/`Or` and `UnaryOp::Not` the symbols produce today, so the emitter,
Lattice and every pass downstream see no difference, and the Rust is byte-identical by
construction. `a and not b or c` emits `a && !b || c` (the ticket's first criterion).

### 3.3 Both spellings in the window

Both are accepted. The symbols keep their meaning. The words are **contextual** until
refusal (doc 138 fact 4): `not` is the operator when an operand follows it; `and` and `or`
when operands stand on both sides. Elsewhere `and`/`not` are still names, so
`not = !(head is None)` (the one binding in the corpus,
`crates/voltaic-cli/tests/run/is_expression.vlt.md`) still parses.

What the window changes for a 3.x program is narrow: a *function* named `not` applied to an
argument, or a value named `and` standing between two operands. The corpus has neither
(§1.1), and §2.1 makes this sufficient. The rename of the one binding goes first, in the
same PR as the parser change.

### 3.4 The migrator rewrite (`migrate4/words`)

In order, one page:

1. Rename a binder named `and` or `not` to `r#and`/`r#not` (the Voltaic raw identifier,
   `GRAMMAR.md` §1.1). Gated: this is byte-identical only if the emitter writes `r#not`
   as `not` where Rust does not reserve the word; if it writes `r#not`, the gate refuses
   and the rename is **manual** (§10 R7 asks the implementer to check which).
2. Every `||` whose left operand ends in a pattern test is rewritten with the test
   bracketed: `head is None || s > 2` → `(head is None) or s > 2`. The brackets vanish
   from the Rust (finding 4). 17 compiler sites, 1 example, 5 tests at most.
3. `&&` → `and`, `||` → `or`, prefix `!` → `not ` (a space is inserted; `!!x` becomes
   `not not x`, which emits `!!x`). Token-for-token: the precedence is the same, so no
   brackets are added or removed.

Gate: byte-identical Rust (strict, not the parenthesis-forgiving default; nothing in this
rewrite needs the allowance). Manual: step 1 if the gate refuses it.

### 3.5 Diagnostics

- `&&`, `||`, prefix `!` in an expression: `VLT0118`, *"`&&` is retired"* with help
  *"write `and`"* (and `or`, `not`). The help for `!x` writes `not x`; for `!(e)`,
  `not (e)`.
- `VLT0170` `OrAfterIs`: *"after `is`, `or` continues the pattern"*, help *"to test and
  then take a disjunction, bracket the test: `(x is A) or y > 0`"*.
- `VLT0140` gains the same help when its binder followed an `or`.
- A binder named `and` or `not` after refusal: `VLT0114` (`ReservedWord`), unchanged code.

### 3.6 Fixtures and gates

- `examples/boolean_words.vlt.md` and `.stdout` (new): all three words, a negated test,
  bitwise `not`, a ladder with `and` after a binding test.
- `crates/voltaic-cli/tests/ui/`: `or_after_is.vlt.md` (`VLT0170`),
  `or_after_is_binder.vlt.md` (`VLT0140` with the new help), and after refusal
  `retired_andand.vlt.md`, `retired_oror.vlt.md`, `retired_bang.vlt.md`,
  `reserved_not.vlt.md`.
- `crates/voltaic-cli/tests/check/or_pattern_binder.vlt.md`: `| x is A or b =`, rustc's
  `E0408` remapped onto the `.vlt`.
- `crates/voltaic-cli/tests/run/not_precedence.vlt.md`: `not a == b` on integers and on
  booleans, `not (x is Some _)`, `(not mask) & bits`, with `.stdout`.
- `tree-sitter-voltaic/test/corpus/boolean_words.txt`: the probe's `words.vlt` cases
  (§1.3), including the ladder.
- `keyword_usage.rs` counts `and` and `not` (ticket criterion).
- `crates/voltaic-cli/tests/migrate4/words/`: one input/output pair per step of §3.4.

### 3.7 Risks

- **R-506a, `not` precedence.** If the owner prefers Python's reading (§12 OQ1), §3.4
  step 3 must add brackets under comparisons and the strict gate fails on each; the
  default gate's parenthesis allowance would then be load-bearing for the whole compiler.
- **R-506b, #509.** `not` frees prefix `!`; #509 takes postfix `!`. In the window both
  `!x` (3.x prefix) and `f!` (4.0 postfix) exist, told apart by adjacency (§6.1). After
  refusal only postfix remains.
- **R-506c, #515.** `Square side: 2.0` (labelled construction) does not use any of these
  words; no interaction found.

---

## 4. #507 — lambdas without the backslash

### 4.1 The 4.0 spelling, the admission rule and the ambiguity table

```voltaic
-- 4.0
doubled  = xs.map (x -> x * 2)
summed   = xs.fold 0 (acc x -> acc + x)
paired   = pairs.map ((l, r) -> l + r)
handle   = std.thread.spawn $ -> work 1
factory  = (-> 42)
ascii    = text.chars!.all ((c : char) -> c.is_ascii!)
curried  = a -> b -> a + b
fallback = parsed else e -> 0
```

**The admission rule.** A bare lambda may stand only at the **start of an expression
slot**: directly after `(`, `[`, `,`, `=` (a binding or equation body, a ladder row's
value), `$`, `->` (a curried body), `<-`, `else` (a handler, as today) or `move`, or at the
start of a line in a block. It never stands as a juxtaposed argument: an argument lambda is
bracketed, `xs.map (x -> x * 2)`. The corpus already writes every lambda this way — zero
bare argument lambdas in all three corpora (§1.1) — so the rule costs nothing to adopt.

**Parameters**, as today minus the backslash: names, `_`, `()`, and parenthesised tuple
patterns. A **typed parameter is bracketed**, `(c : char) -> …`, where 3.x allowed
`\c : char -> …`; 11 sites change (§1.1). `mut x ->` is not carried over: #518 infers
`mut`, and a `mut` at the start of a statement is already a binding (§1.3 found the
conflict). *Provisional (§12 OQ4)* if #518 is declined.

**How the parser decides.** At the start of a slot, it scans forward over tokens that can
form a parameter list — a name, `_`, or a bracketed group skipped to its matching `)` (the
lexer has already balanced it) — and stops at the first other token. If that token is `->`,
the slot holds a lambda; otherwise it is parsed as an expression and the scan is discarded.
The scan is linear and bounded by the line: no other construct puts a name or a bracketed
group directly before `->` in expression context (§4.1 row 8 is the closest, and its `:`
ends the scan). This answers #507's RESEARCH 2 and 3: yes, the slot rule removes every
ambiguity, and the lookahead is bounded.

**Every position where `->` can appear today** (#507 RESEARCH 1): a type (a signature after
`:`, an ascription, a field's type, a type argument, a function-pointer or `Fn` type), a
lambda after its parameters, a macro argument opener `\->` (retired by #510), and a
handler after `else e`. An expression can start after the arrow in the last three; before
it, only in a lambda and a handler. The table:

| # | Shape | Example | Reading | Rule | tree-sitter (probe) |
|---|---|---|---|---|---|
| 1 | after `(` | `(x -> x * 2)` | lambda | slot start | lambda, no `ERROR` |
| 2 | several parameters | `(acc x -> acc + x)` | lambda, 2 params | slot start | two `parameters` |
| 3 | tuple parameter | `((l, r) -> l + r)` | lambda | bracketed group then `->` | `parenthesized_pattern` |
| 4 | wildcard | `(_ -> 0)` | lambda | `_` is a parameter token | needs `"_"` in the parameter list (added in the probe) |
| 5 | unit parameter | `(() -> 1)` | lambda taking `()` | bracketed group then `->` | **misread**: a unit value then a nullary lambda; the grammar needs a `()` parameter alternative |
| 6 | nullary | `(-> 42)`, `$ -> work 1` | nullary lambda, `\|\| …` | `->` at slot start | lambda with no parameters |
| 7 | typed, bracketed | `((c : char) -> c.is_ascii!)` | lambda | bracketed group then `->` | `typed_parameter` inside the lambda |
| 8 | ascription to an arrow type | `(h : fn(u32) -> u32)` | ascription | the scan stops at `:` | `ascription` with an arrow `type_expression` |
| 9 | typed, unbracketed | `(c : char -> c.is_ascii!)` | ascription to `char -> …`, whose type parse fails | refused, `VLT0171` with help `((c : char) -> …)` | cannot be generated (§1.3) |
| 10 | binding or equation body | `curried = a -> b -> a + b` | lambda returning a lambda | slot start; right-associative | nested lambdas |
| 11 | `move` | `move x -> x + n` | `move \|x\| …` | `move` opens a slot | lambda with `move` |
| 12 | handler | `parsed else e -> 0` | handler | unchanged | `else_tail` holding a lambda |
| 13 | applied | `(x -> x) 3` | application of a lambda | bracketed lambda is an atom | lambda then argument |
| 14 | layout body | `xs.map (x ->` + indented block | lambda with a block body | as today | `block_expression` body |
| 15 | in a list | `[x -> x, y -> y]` | two lambdas | `[` and `,` open slots | two lambdas |
| 16 | bare argument | `xs.map x -> x * 2` | — | refused, `VLT0171`, help `xs.map (x -> x * 2)` | **permissive**: reads `map x` as parameters |
| 17 | constructor parameter | `(Some x -> x)` | — | refused, `VLT0171`: a parameter is a name, `_`, `()` or a bracketed pattern; help `((Some x) -> x)` *if* §12 OQ5 widens the parameter set, else a ladder | reads `Some`, then a lambda |
| 18 | signature | `double : u32 -> u32` | type | after `:` is type context | `signature_type` |
| 19 | labelled argument | `run key: (k -> k.len!)` | lambda after a label | the label's argument is bracketed like any argument | lambda inside `parenthesized` |

Rows 5, 16 and 17 are where the probe and the compiler differ. Row 5 is a grammar defect the
tree-sitter wave must fix. Rows 16 and 17 are programs the compiler refuses; the grammar
reading them some other way without an `ERROR` is acceptable for a highlighter, but each
needs a corpus case so the reading is pinned and noticed if it changes.

The probe confirms the plan's worry about flat runs in a narrower form: a lambda's body in
the tree-sitter tree is one operand (`x -> x * 2` has body `x`, then `* 2` beside it). That
is **unchanged from 3.x** — the backslash form produces the identical tree (`p` in
`lambda.vlt`) — so it is not a regression, and highlighting does not depend on it.

**GRAMMAR.md rows.** §1.4 *Closures* changes `\x -> e` to `x -> e` and states the slot rule
and the bracketed typed parameter, evidence `examples/expressions.vlt.md` and
`crates/voltaic-cli/tests/run/bare_lambda_positions.vlt.md` (new). *`move` closures* changes
its example to `move x -> x + n`.

### 4.2 Lowering

Unchanged. The parser builds the same `Expr::Lambda { params, body, is_move }` from both
spellings, so the emitter writes the same closure: `|x| x * 2`, `|acc, x| acc + x`,
`|(l, r)| l + r`, `|| 42`, `|c: char| c.is_ascii()`.

### 4.3 Both spellings in the window

Both parse, from one rule: the backslash, when present, opens a lambda as it does today;
when absent, the slot scan decides. A 3.x file holds a bare `x -> e` only as an `else`
handler, which already has this reading, so acceptance is additive. The typed form keeps
both shapes in the window (`\c : char ->` and `(c : char) ->`); only the bare unbracketed
one (row 9) is refused, and it was never 3.x.

### 4.4 The migrator rewrite (`migrate4/lambda`)

Runs after `migrate4/macro_call` (§2.2). Delete the `\` of every `Expr::Lambda` that
opened with one. Where the lambda stood as a bare argument (none in the corpus), bracket it.
Where a typed parameter was unbracketed, bracket it: `\c : char y ->` →
`(c : char) y ->`. Gate: byte-identical (the AST is the same, so the only way to fail is a
rewrite that misplaced a bracket). Manual: none expected.

### 4.5 Diagnostics

- `\` opening a lambda, after refusal: `VLT0118`, *"the backslash is retired"*, help
  *"write `x -> e`"*, or *"`-> e`"* for a nullary lambda.
- `VLT0171` `LambdaShape`, three messages: a lambda as a bare argument (help: bracket it);
  a typed parameter without brackets (help: `((c : char) -> …)`); a parameter that is not a
  name, `_`, `()` or a bracketed tuple (help per §12 OQ5).

### 4.6 Fixtures and gates

- One parser test per row of §4.1's table, as `run/` cases for the accepted rows
  (`crates/voltaic-cli/tests/run/bare_lambda_positions.vlt.md`, `.stdout`) and `ui/` cases
  for the refused rows (`lambda_bare_argument.vlt.md`, `lambda_typed_unbracketed.vlt.md`,
  `lambda_constructor_parameter.vlt.md`), plus `ui/retired_backslash.vlt.md` after refusal.
- A tree-sitter corpus case per row (`tree-sitter-voltaic/test/corpus/bare_lambda.txt`),
  including the three refused rows with whatever tree the grammar gives them, so a change
  in reading is a test failure. Ticket criterion: *each position in the ambiguity table has
  a parser test and a tree-sitter corpus case*.
- `examples/expressions.vlt.md`, `examples/section.vlt.md`, `examples/compose.vlt.md`
  respelled (by the migrator, at the crossing).
- `crates/voltaic-cli/tests/migrate4/lambda/`: a plain lambda, a nullary one, a typed one
  that gains brackets, and a lambda inside a macro argument (to pin the §2.2 order: the
  fixture fails if the lambda rewrite runs first).

### 4.7 Risks

- **R-507a, the decline the ticket allows.** The slot rule removes every ambiguity found;
  the probe generated. The ticket's `DECLINED.md` exit is not needed. Doc 138 R2 can be
  closed if the owner accepts §4.1.
- **R-507b, #510.** The macro arguments are `\->`; the order in §2.2 is mandatory.
- **R-507c, #518.** Drops `mut` parameters (§12 OQ4).
- **R-507d, #519.** `move x ->` keeps the 3.x placement of `move` until #519 infers it.
- **R-507e, #525 (arrow types).** If #525 makes `a -> b` a type in more expression-adjacent
  positions (an ascription is already one), row 8 is the case to re-run.

---

## 5. #508 — no trailing `()` line, no `: ()` signature

### 5.1 The 4.0 spelling and the tail rule

```voltaic
-- 4.0
main =
  c = Counter value: 1
  c.bump!
  print "{c.current!}"

tally xs =
  total = 0
  total += xs.len!
```

**The tail rule** (Q10, ruled, stated once): *a body whose last line is a statement returns
`()`; a body whose last line is an expression returns that expression's value, inferred as
today.* The rule applies to every block — a function body, a ladder arm, a lambda body, a
loop body — because Rust's blocks already behave exactly so.

A **statement** (#508 RESEARCH 1) is a line that is one of: a binding (`x = e`, a
destructuring or `let … else` binding), an assignment or compound assignment, an `over`
update, a `loop`, a `break`, `continue` or `return`, a nested item. Anything else is an
expression, including a call whose result is `()` — `print "…"` returns `()` because its
value *is* `()`, not because it is a statement — and including a ladder, whose value is its
arms'.

A tail call returning a non-unit value in a function with no written type (RESEARCH 2)
**returns it**. `main =` ending in `map.insert k v` returns an `Option`, which rustc refuses
for `main` (`E0277`, `Termination`); the author writes `_ = map.insert k v`, a statement.
That is Q10's ruling applied, and rustc is the check.

**What is retired.** A signature whose whole content is `()` — `main : ()`,
`quiet_on_broken_pipe : ()` — is refused at 4.0; deleting it is the fix. A **`-> ()` result
in an arrow signature stays** (`grow : f64 -> ()`): removing it would leave `grow : f64`,
which reads as a value of type `f64`. *Provisional (§12 OQ2).* The unit literal `()` stays
an expression (`Ok ()`, `| done = ()`); a `()` line that follows a statement is redundant
and the formatter deletes it, but it is not refused (§12 OQ3).

RESEARCH 3, *does this change any inferred signature in the corpus?*: no. Every corpus
function that could be affected has `: ()` written (§1.2 finding 2: there is no
signature-free `main`, and a signature-free body ending in a statement is `VLT0128` today),
so the change only turns refusals into acceptances.

**GRAMMAR.md rows.** §1.6 gains *A block's value* — `SUGARED`: a body ending in a statement
is `()`, evidence `examples/hello.vlt.md` (which becomes `main =` and one `print` line) and
`crates/voltaic-cli/tests/run/statement_tail.vlt.md` (new). §1.2's function-definition row
notes that `main` needs no signature.

### 5.2 Lowering

Two changes, both so that 4.0 source emits what the 3.x `: ()` + `()` source emits today:

- **Lattice** gives a block whose last line is a statement the type `()`, without
  inference, so a signature-free `main` or `tally` reaches `fn main()` / `fn tally(…)`
  instead of `VLT0128`. A no-parameter function called `main` with a unit result is
  `fn main()`, as the emitter already writes for `main : ()`.
- **The emitter**, in a function whose result is `()` (written or inferred), writes a tail
  expression of type `()` as a statement, `e;`. That is what it writes today for
  `print "hello"` followed by `()` (`tests/golden/hello.vrs`: `println!("hello");` then
  `}`), so `main = print "hello"` is byte-identical with the 3.x `hello.vlt.md`.

A tail expression whose type Lattice cannot solve is `VLT0128` as today (§12 OQ6).

### 5.3 Both spellings in the window

Both are accepted. The parser stops raising `VLT0113` on a `: ()` body that ends in a
statement; Lattice types a statement tail as `()`. Each only accepts more programs, so the
corpus's bytes do not move.

### 5.4 The migrator rewrite (`migrate4/unit_tail`)

1. Delete a signature line whose whole type is `()` when the equation beneath it has no
   parameters (`main : ()`, 2 compiler, 101 examples, 463 tests).
2. Delete every `()` line that is the last line of a block, one at a time, keeping each
   deletion the gate accepts. This is how the type-aware part is done without the formatter
   needing types: after a statement the deletion is always accepted; after a unit-typed
   expression (`print`) the emitter's rule in §5.2 makes it accepted; after a non-unit
   expression it changes the Rust and is refused, and the `()` stays — correctly, since
   there it discards a value.

Gate: byte-identical. Manual: nothing; a refused deletion is a correct `()`.

### 5.5 Diagnostics

- `name : ()` with no parameters, after refusal: `VLT0118`, *"a signature that says only
  `()` is retired"*, help *"delete it: a body that ends in a statement returns nothing"*.
- `VLT0113` is deleted from `code.vlt.md`; the number is never reused.
- No new error.

### 5.6 Fixtures and gates

- `crates/voltaic-cli/tests/run/statement_tail.vlt.md` (+ `.stdout`): `main` with no
  signature; a function ending in a binding, in an assignment, in a `loop` with `break`, and
  in a unit call; a function ending in a non-unit value that is returned.
- `crates/voltaic-cli/tests/check/main_returns_value.vlt.md`: `main` ending in
  `map.insert k v`, rustc's `E0277` remapped.
- `crates/voltaic-cli/tests/ui/unit_tail.vlt.md` and `.stderr` deleted with `VLT0113`;
  `ui/retired_unit_signature.vlt.md` added at refusal.
- `voltaic-fmt`: a formatter test that deletes a `()` after a statement and keeps one after
  an expression.
- `crates/voltaic-cli/tests/migrate4/unit_tail/`: a deletion after a statement, after
  `print`, and a kept `()` after `map.insert`.
- Ticket criteria: `main` with no signature and no `()` emits `fn main() { … }`; a non-unit
  tail is still returned; `voltaic fmt` removes a redundant `()` and `: ()`.

### 5.7 Risks

- **R-508a, #511.** A tail `x = v` is a statement either way (binding or, after #511,
  reassignment), so the tail rule is indifferent to #511's scope rule.
- **R-508b, #526.** `return` is a statement here; if #526 removes it (Q-ruled: decided after
  #513), the statement list shrinks by one and nothing else moves.
- **R-508c, #521 (`const` inferred).** A no-parameter, no-signature definition is a
  function today; if #521 infers `const` for `answer = 42`, its use changes from a call
  `answer!` to a value `answer` (§6.1). The surface reading must not depend on inference:
  this design assumes a no-parameter equation is a **function** whatever its body, and
  flags it to the implicit design (§12 OQ7).

---

## 6. #509 — `!` on every no-argument call

### 6.1 The 4.0 spelling and the lexing rule

```voltaic
-- 4.0
c.bump!
total  = xs.iter!.copied!.sum!
kind   = p.peek!.kind
now    = std.time.Instant.now!
fired  = (s.on_click)!
port   = text.trim!.parse!
first  = (xs.items!)[0]
assert_eq c.count! 3
print "{c.current!}"
```

**The rule.** A `!` with **no space before it**, directly after a name, a path, a `.member`
or a closing `)`, is a call with no arguments. A `!` with a space before it was prefix
negation (retired by #506). Adjacency is the whole rule, as it already is for `foo!`
against `! foo` (`grammar.js`'s `token.immediate("!")`) and for a label's glued `:`.

- **Postfix, tightest.** `f!` binds with `.`, indexing and application's postfix chain:
  `-f!` is `-(f())`, `not f!` is `!f()`, `xs.iter!.sum!` chains with no brackets.
- **`!` ends the call.** A `!` call takes no arguments, so in an argument list it is one
  atom and the next operand belongs to the enclosing application:
  `assert_eq c.count! 3` is `assert_eq!(c.count(), 3)`. This is what 3.x could not say
  (§1.2 finding 3).
- **At the head of an application, `f! x` is refused** (`VLT0172`). It could only mean
  `f()(x)`, which is rare and is written `(f!) x`; and refusing it keeps every 3.x habit —
  `println! "x"`, `name! (…)` — loud rather than silently applying a result.
- **`f` is always a value and `f!` always a call** (RESEARCH 4 and 5). No types are needed:
  the parser never asks what `f` is. `f!` and `f` are distinct as function values; a
  partially applied `add 1` is unchanged, and `f!` on a function that takes arguments is
  rustc's `E0061`.
- **`!=` stays one token** (RESEARCH 1). The lexer's longest match is unchanged, so
  `a.len != 0` is not-equal on the field read `len`. The glued `a.len!=0` is **refused**
  at 4.0 (`VLT0173`), because a reader of 4.0 sees `a.len!` in it; the corpus has none
  (§1.1). `s.area! = v` (a space between `!` and `=`) assigns to a call, which rustc
  refuses (`E0070`). The formatter always prints `a != b` spaced.
- **String holes** (RESEARCH 2): a hole is lexed as tokens, so `"{c.current!}"` is the
  call, and `"{a!=b}"` is not-equal. No format-spec syntax uses `!`.
- **Constructors** (RESEARCH 3): a unit variant or unit struct is a value, not a call, so
  `None`, `Red` and `Origin` take no `!`; `None!` reaches rustc as `None()`, `E0618`. A
  constructor *function* with no arguments is a call: `Vec.new!`, `String.new!`. A field
  holding a closure is called through brackets, `(s.on_click)!`, exactly as 3.x's
  `(m.f) ()`, while `s.on_click!` is the method call.
- **`.must`, the refinement's implied subject, sections** (Q7, ruled): `.must!`; `len! > 0`
  in a `where`; the selector `(.is_ascii_digit)` stays bare (a function value, not a call).
  A receiver-last call with a hole, `(.trim _)`, takes an argument and takes no `!`.
- **A glued bracket after `!`** is a verbatim macro body when the `!` follows a bare name or
  path, and an index when it follows a `.member`: `vec![1, 2]` is the macro;
  `counts.borrow_mut![at]` is `counts.borrow_mut()[at]` (Rust has no method macros, so the
  token before the name decides, type-free). A bare function's call is indexed through
  brackets, `(items!)[0]`. Six compiler sites index a call today, all after a `.member`, so
  none needs brackets. *Provisional on §12 OQ8* (verbatim bodies kept).

**GRAMMAR.md rows.** §1.4 *Function calls* gains the no-argument call `f!`, evidence
`examples/dot_chain.vlt.md`. *Method calls, field access* replaces *"`recv.name ()` is a
method call taking no arguments — the parentheses are the whole difference from the field
read"* with *"`recv.name!`"*, deletes the paragraph about the unit literal staying the empty
argument list, and replaces `(m.f) x` with `(m.f)!` where a field's closure is called with
no arguments. *Macro invocations* says a bare `name!` is the no-argument call, a macro when
§7.1 recognises it.

### 6.2 Lowering

The AST is the 3.x AST: `f!` is `Expr::Call { callee = f, args = [] }`, the node `f ()`
produces today, and `x.f!` is the zero-argument method node `x.f ()` produces. The emitter
writes `f()`, `x.f()`, `T::f()`, `(e)()` as it does today, and `name!()` when §7.1 turns the
call into a macro call. Nothing in Lattice or the emitter changes; the generated Rust is
byte-identical by construction. `c.bump!` emits `c.bump()`;
`xs.iter!.copied!.sum!` emits `xs.iter().copied().sum()`.

### 6.3 Both spellings in the window

`f ()` and `f!` are both accepted. `x.f!`, `T.f!` and `(e)!` are unreadable at 3.x, so
accepting them is additive. A bare glued `name!` is §2.3's case: it keeps the 3.x reading
unless §7.1 knows `name` is not a macro, and when it knows it is, the two readings emit the
same bytes. `name! \->` and a spaced verbatim body keep their 3.x readings. The glued
`name!=` keeps its 3.x reading (not-equal) until refusal.

### 6.4 The migrator rewrite (`migrate4/bang_call`)

Runs after `migrate4/macro_call` and `migrate4/words` (§2.2). For every `Expr::Call` and
zero-argument method node whose source spelled ` ()`, replace ` ()` with `!`; for `.must`,
append `!`; for a refinement's implied `len`, append `!`. It reads the AST, never the text,
because ` ()` with more arguments after it is a unit argument (§1.2 finding 3). Where a
rewritten call was indexed after a bare name (`f ()[0]`), it brackets: `(f!)[0]`. Where it
headed an application (`f () x`), it brackets: `(f!) x`.

Gate: byte-identical. ~22,600 compiler sites (doc 138 fact 3). Manual: none expected.

### 6.5 Diagnostics

- `f ()` / `x.f ()` after refusal: `VLT0118`, *"`()` as an empty argument list is
  retired"*, help *"write `f!`"*. A unit **argument** is `f (())`, and the help says so when
  the callee takes a parameter. Bare `.must`: `VLT0118`, help `.must!`.
- `VLT0172` `ApplyAfterCall`: *"a `!` call takes no arguments"*, help *"`(f!) x` applies
  its result; `f x` passes `x`"*.
- `VLT0173` `GluedNotEqual`: *"`!=` glued to a name"*, help *"write `a.len != 0` to
  compare, or `a.len! == 0` to call `len`"*.

### 6.6 Fixtures and gates

- `crates/voltaic-cli/tests/run/bang_call.vlt.md` (+ `.stdout`): a function, a method, an
  associated function, a field's closure, a chain, a call inside a hole, `assert_eq c.count!
  3`, `.must!`, `(xs.items!)[0]`, `counts.borrow_mut![0]`.
- `ui/`: `bang_apply.vlt.md` (`VLT0172`), `glued_not_equal.vlt.md` (`VLT0173`, the ticket's
  *ui case for the glued form*), and after refusal `retired_empty_call.vlt.md`,
  `retired_must.vlt.md`.
- `check/`: `none_called.vlt.md`, `None!` → rustc `E0618` remapped.
- `tree-sitter-voltaic/test/corpus/bang_call.txt`: the probe's `bang.vlt`. The probe parses
  it without `ERROR` but reads `(s.on_click)!` as `(…)` followed by an operator; the grammar
  needs a postfix-`!` rule after `)` so the corpus case pins a call.
- `examples/dot_chain.vlt.md`, `examples/receiver.vlt.md` respelled (at the crossing).
- `crates/voltaic-cli/tests/migrate4/bang_call/`: `pair v.len () 3` must **not** be
  rewritten (it is `pair(v.len, (), 3)`), a chain, an indexed call, `.must`.
- Ticket criteria: no `()` call remains in `examples/` or the compiler's crates — a grep
  gate in `crates/voltaic-cli/tests/` over code blocks, armed at refusal.

### 6.7 Risks

- **R-509a, #510.** The order and §2.3. If the owner rejects §7.1, doc 138 §4.4's split
  applies.
- **R-509b, #512.** `T.f!` assumes #512's dotted paths; in the window `T::f!` is the
  spelling and works the same way.
- **R-509c, #521.** §5.7 R-508c: whether a no-parameter definition is called with `!`
  depends on it staying a function.
- **R-509d, the formatter.** `voltaic-fmt`'s `expr_text.vlt.md` prints ` ()` today; batch 6
  A prints `!`, only for `g4` crates (Q3).
- **R-509e, scale.** The largest rewrite of the release by count; it is syntactic (doc 138
  batch 1 A), so the risk is volume, not inference.

---

## 7. #510 — macros called like functions

### 7.1 The 4.0 spelling and the recognition rule

```voltaic
-- 4.0
print "{a} {b}"
eprintln "to stderr: {a}"
assert_eq (a + 1) b
assert (a < b)
joined = format "{a}-{b}"
write f "square of {it.side}"
guarded =
  | a > b = unreachable!
  | _     = a + b
xs     = vec 1 2 3
ready  = matches!(head, Some(n) if n > 2)
view   = rsx!{ div { class: "card", "hello" } }
sum = loud $
  first  = a * 10
  first + b
```

A macro is called as a function is: its name, then its arguments by juxtaposition, each an
atom (bracket anything larger). A macro with no arguments is a `!` call (§6), which is why
`unreachable!` and `todo!` are spelled exactly as in 3.x. The compiler writes the `!` in the
Rust.

**How a name is known to be a macro** (#510 RESEARCH 1). A name in **callee position** —
applied to arguments, or called with `!` — is resolved in this order, first match wins:

1. **A Voltaic binding wins.** A local, a parameter, an in-file function or constructor,
   or a name explicitly imported whose crate's interface says it is a function, is not a
   macro. So a local closure named `format` is called, and `import std.fs.write` makes
   `write path data` the function. A name used as a **value** is never a macro call:
   the 104 locals named `line`, `file` and `column` in the compiler are untouched.
2. **A `macro_rules! name` in a `rust` block of the same file** is a macro (#47's route;
   `examples/macros.vlt.md`'s `loud`).
3. **An imported name whose crate's interface says it is a macro** — the interface file of
   #529, or the dependency's rustdoc JSON (#45, #623) — is a macro.
4. **A std macro.** A fixed table in the compiler: the stable macros of the Rust 2021
   prelude (`assert`, `assert_eq`, `assert_ne`, `cfg`, `column`, `compile_error`, `concat`,
   `dbg`, `debug_assert`, `debug_assert_eq`, `debug_assert_ne`, `env`, `eprint`,
   `eprintln`, `file`, `format`, `format_args`, `include`, `include_bytes`, `include_str`,
   `line`, `matches`, `module_path`, `option_env`, `panic`, `print`, `println`,
   `stringify`, `thread_local`, `todo`, `unimplemented`, `unreachable`, `vec`, `write`,
   `writeln`), and the same names under `std.`, `core.` and `alloc.`. The table is a page
   in the compiler, not read from the toolchain at build time, so the bootstrap does not
   depend on the std JSON (doc 138 R6); a test compares it with the pinned toolchain's std
   JSON when that is present.
5. Otherwise, a **function**.

A crate macro with no interface available is reached either by marking the import —
*provisional (§12 OQ9)*:

```voltaic
@voltaic::macro
import anyhow.{bail, ensure}
```

— or by a verbatim body, which needs no recognition at all. That satisfies the ticket's
*callable after an import, with no `!` in the source* at the call site.

This replaces four lists that exist today and must not drift from each other —
`const_eval.vlt.md`'s `IO_MACROS`, `unit_row.vlt.md`'s `UNIT_MACROS`,
`infer_row.vlt.md`'s `IO_MACROS` and the emitter's `is_format_slot` names — with one table
those four read. The table lives in `voltaic-driver` (proposed page
`crates/voltaic-driver/vlt/macro_names.vlt.md`), beside the resolver that knows rule 1's
scopes.

**`print`** (RESEARCH 3) is #315's plain function, already implemented
(`emit/expr.vlt.md`'s `is_print_call`): `print "…"` lowers to `println!`. It is not one of
doc 86 §7.4's `say`/`ask`/`die`, which are design vocabulary no crate implements; 4.0 adds
no function (no standard library). The table's `print` entry therefore lowers to `println!`
for **every** arity — today `is_print_call` takes only one string literal, so
`print "{} {}" a b` would fall through to Rust's newline-less `print!`, a silent difference
in output between two spellings of one call. Rust's own `print!` is reached as
`std.print "…"`. `println "…"` stays legal and means the same; the formatter does not
rewrite it.

**Arguments that are not expressions** (RESEARCH 2). `matches!`'s pattern with a guard,
`vec![x; n]`, `thread_local!`'s item, `cfg!(feature = "x")`, an `rsx!` DSL: none is a
Voltaic expression. They are reached through a **verbatim body glued to the `!`**,
`name!(…)`, `name![…]`, `name!{…}` — the Rust spelling, copied through, which is plan 81's
existing mechanism narrowed to its glued form — or through a `rust` block. The spaced body
`name! { … }` and the indented body under a bare `name!` are retired: in 4.0 a space after
`f!` begins an argument (refused by `VLT0172`), and a deeper line after a call continues
its chain (#667). *Provisional (§12 OQ8)*: the alternative is to move every verbatim body to
a `rust` block and leave `!` meaning one thing.

**Multi-line arguments.** The 3.x `loud! \->` with an indented block becomes `loud $` with
the block indented beneath. That `$` takes a block on the next line is **to be verified**
(no corpus file does it; `grammar.js`'s `binding` names a block explicitly and `$`'s operand
does not); if it does not, #510 adds it, which is additive.

**Hygienic macro definitions** (RESEARCH 4): #47 closed with the `rust` block as the route,
so a defined macro is `macro_rules!` in a `rust` block, recognised by rule 2 and called like
any other.

**GRAMMAR.md rows.** §1.4 *Macro invocations* changes from `name! \-> e` to `name a b`
with the recognition rule, evidence `examples/macros.vlt.md`. *Macro invocation with a
non-expression argument* narrows to the glued body, evidence `examples/macro_bodies.vlt.md`.
§1.1 *String interpolation* changes *"filled by the later `\->` arguments"* to *"by the
later arguments"*. A macro in type position (`pair![u8]`,
`tree-sitter-voltaic/test/corpus/macro_type.txt`) is a glued verbatim body and unchanged.

### 7.2 Lowering

The driver turns a call whose callee §7.1 recognises into the `Expr::MacroCall { name,
args }` node the parser builds from `name! \-> …` today. From there everything is
unchanged: the emitter's `macro_call` writes `name!(a, b)`, splices a format-slot string's
interpolation (`print "{a} {b}"` → `println!("{} {}", a, b)`), keeps `assert` on a
comparison as `assert_eq!`, and Lattice reads the same rows (`io` for the printing family).
Each argument is written without its source brackets, as the emitter already does for macro
and call arguments alike (probe 5: `assert_eq! \-> (s + 1)` → `assert_eq!(s + 1, 3)`), so
the brackets 4.0 needs around `a + 1` do not reach the Rust. A labelled argument on a macro
is refused by `VLT0137` as today. A macro used as a value (`xs.for_each print`) emits the
name and rustc refuses it (`E0423`, *expected value, found macro*); that is rustc's check.

### 7.3 Both spellings in the window

`name! \-> a \-> b` keeps its meaning. `name a b` is read by §7.1: a 3.x file that applies
a recognised macro name as a function emitted `name(a, b)`, which compiles only if a
function of that name is in scope — and rule 1 catches every such function Voltaic can see.
The one it cannot see is a name brought in by a **glob import** from a crate with no
interface (`import foo::*` then `write p d`). With #623's std import (batch 2, before batch
3), `std::fs::*` is known and rule 1 holds; for other crates the corpus has no such use
(§2.1), and the migrator's gate catches it in user code. Verbatim bodies keep their reading.

### 7.4 The migrator rewrite (`migrate4/macro_call`)

The first of the five to run (§2.2). For each `Expr::MacroCall` with `\->` arguments:
rewrite `name! \-> a \-> b` to `name a b`, bracketing any argument that is not an atom.
`println! \-> "…"` becomes `print "…"` (byte-identical: both lower to `println!`). A spaced
verbatim body loses its space; an indented one becomes a glued `name!{` … `}` block. A
macro the 4.0 rules would not recognise is rewritten only if the gate accepts it; when it
refuses, the migrator adds `@voltaic::macro` to the name's import and retries once
(§12 OQ9), and otherwise leaves the call and reports it.

Gate: byte-identical. 4,361 compiler, 522 example, 780 test sites. Manual: a crate macro
with neither an import to mark nor an interface; a multi-line argument if `$` + block is
not supported.

### 7.5 Diagnostics

- `name! \->` after refusal: `VLT0118`, *"`name! \->` is retired"*, help *"call it like a
  function: `assert_eq a b`"*.
- A spaced or indented verbatim body after refusal: `VLT0118`, help *"glue the bracket,
  `name!{ … }`, or move it into a `rust` block"*.
- `VLT0174` `MacroAmbiguous`: *"`width` is both a function here and a `macro_rules!` in
  this file"*, help *"rename one; Voltaic calls both the same way"*. This is new because
  Rust keeps macros and functions in separate namespaces and Voltaic's call site does not.
- No diagnostic for an unrecognised name: it is a function (rule 5), and if it was a macro
  rustc says so.

### 7.6 Fixtures and gates

- `examples/macros.vlt.md` and `examples/macro_bodies.vlt.md` respelled at the crossing.
- `crates/voltaic-cli/tests/run/macro_as_function.vlt.md` (+ `.stdout`): `print`, `print
  "{} {}" a b` (a newline, not Rust's `print!`), `std.print`, `assert_eq`, `assert` on a
  comparison, `format`, `write` to a `String`, `vec 1 2 3`, `unreachable!` in a ladder, a
  `macro_rules!` from a `rust` block, a local named `format` that shadows the macro.
- `crates/voltaic-cli/tests/run/macro_import_function.vlt.md`: `import std.fs.write` then
  `write path data` calls the function (rule 1); and a glob `std.fs.*` with `write` (§7.3).
- A crate fixture with an imported macro, after an import, no `!` at the call site (ticket
  criterion), under `crates/voltaic-cli/tests/` beside the existing crate fixtures.
- `ui/`: `macro_ambiguous.vlt.md` (`VLT0174`), and after refusal `retired_macro_arrow.vlt.md`,
  `retired_spaced_macro_body.vlt.md`.
- `crates/voltaic-driver/tests/`: the std table compared with the pinned toolchain's std
  JSON, skipped when absent.
- `tree-sitter-voltaic/test/corpus/macro_as_function.txt`, including **a call statement
  followed by a binding** (§1.2 finding 5), which fails on today's grammar.
- `crates/voltaic-cli/tests/migrate4/macro_call/`: an argument that gains brackets,
  `println!` → `print`, a nested macro (`vec! \-> vec! \-> true`), a spaced body, a lambda
  inside an argument (the §2.2 order).
- Ticket criterion: no `name! \->` and no `\->` remain in `examples/` or the crates — the
  same grep gate as §6.6.

### 7.7 Risks

- **R-510a, the table versus the toolchain.** A macro added to std after the pinned
  toolchain is a function to Voltaic until the table is updated; the std-JSON test is what
  notices.
- **R-510b, #512.** `std.print` and `core.panic` assume dotted paths; `std::print` in the
  window.
- **R-510c, #514 (borrows inferred).** `assert_eq a b` passes its operands to a macro,
  which takes them by reference itself; #514 must not insert `&` into a macro's arguments,
  and Lattice already treats `MacroCall` arguments apart from function arguments.
- **R-510d, #513.** `?` inside a macro argument disappears with #513; no interaction with
  the respelling itself.
- **R-510e, the tree-sitter merge** (§1.2 finding 5, §10 R4).

---

## 8. The rewrite registry entries

For the integrator, in registry order (doc 138 §3.1: each ticket writes its own page, the
integrator registers it):

| Order | Page (`crates/voltaic-driver/vlt/migrate4/`) | Fixtures (`crates/voltaic-cli/tests/migrate4/`) | Reads | Needs Lattice |
|---|---|---|---|---|
| 1 | `macro_call.vlt.md` | `macro_call/` | AST + §7.1 table | no (the table and scopes only) |
| 2 | `words.vlt.md` | `words/` | AST | no |
| 3 | `lambda.vlt.md` | `lambda/` | AST | no |
| 4 | `bang_call.vlt.md` | `bang_call/` | AST | no |
| 5 | `unit_tail.vlt.md` | `unit_tail/` | AST; each deletion gated | no (the gate stands in for types) |

None of the five needs Lattice to decide a rewrite, which answers doc 138 batch 1 A's
question for this batch: all five are syntactic, and the identity gate is the only
type-aware step.

Each ticket also writes its `docs/MIGRATION.md` fragment (Q-ruled: each ticket writes its
own entry), in §3.11's shape: the 3.x spelling, the 4.0 spelling, the pass, and what is
manual, each example a fixture pair that `migration_guide.rs` holds to the text.

---

## 9. Fixtures, gates and owned files, collected

| Ticket | Owns (doc 138 batch 3, refined) | New `ui/` | New `run/` / `check/` | tree-sitter corpus |
|---|---|---|---|---|
| #510 | `voltaic-lexer/vlt/{scan,lex}` (verbatim-body rule), `voltaic-parser/vlt/operand` (`macro_call`), `voltaic-driver/vlt/macro_names` (new), the four lists it replaces, `voltaic-emit/vlt/expr` (`is_print_call` arity) | `macro_ambiguous`, `retired_macro_arrow`, `retired_spaced_macro_body` | `run/macro_as_function`, `run/macro_import_function`, a crate fixture | `macro_as_function.txt` |
| #509 | `voltaic-lexer/vlt/lex` (glued `!=`), `voltaic-parser/vlt/{operand,juxtapose,expr}` | `bang_apply`, `glued_not_equal`, `retired_empty_call`, `retired_must` | `run/bang_call`, `check/none_called` | `bang_call.txt` |
| #506 | `voltaic-parser/vlt/{expr,pattern,match_rows}`; keyword change handed to the integrator | `or_after_is`, `or_after_is_binder`, `retired_andand`, `retired_oror`, `retired_bang`, `reserved_not` | `run/not_precedence`, `check/or_pattern_binder`, `examples/boolean_words` | `boolean_words.txt` |
| #507 | `voltaic-parser/vlt/operand` (`lambda`, slot scan) | `lambda_bare_argument`, `lambda_typed_unbracketed`, `lambda_constructor_parameter`, `retired_backslash` | `run/bare_lambda_positions` | `bare_lambda.txt` (19 rows) |
| #508 | `voltaic-parser/vlt/{operand,signature}` (`unit_tail` deleted), Lattice's block typing, `voltaic-emit/vlt/item` (unit tail as statement) | `retired_unit_signature`; `unit_tail` deleted | `run/statement_tail`, `check/main_returns_value` | — |

#509 and #510 both touch `operand.vlt.md` and `lex.vlt.md`, which is why doc 138 gives
them to one agent (batch 3 A). #507 also touches `operand.vlt.md` (`lambda`); batch 3 B
owns #507, so the integrator must sequence A's and B's edits to that file, or move
`lambda` and `macro_call` into separate pages first. **Flagged for the integrator**: doc
138 §3.4 lists `operand.vlt.md` for A only. *Resolved 2026-12-23:* doc 138 §3.4 now gives
`operand.vlt.md` and `parser/vlt/expr.vlt.md` to batch 3 A, B and C by function, merged
A → B → C; the tree-sitter call-statement fix is batch 6 B's first leaf; §8's order is
merged into doc 142 §3.

Gates beyond doc 138 §3.1: the additive invariant (every corpus byte-identical) for every
window PR; at refusal, the two grep gates (§6.6, §7.6) and `keyword_usage.rs`'s count.

---

## 10. Risks across the release

- **R1, `operand.vlt.md` is shared by #507, #509 and #510** (§9). Not a design risk; an
  ownership one doc 138 did not list.
- **R2, three provisional answers carry most of the weight**: `not`'s precedence (OQ1),
  verbatim bodies (OQ8) and the macro import mark (OQ9). Each has a stated fallback.
- **R3, doc 138's R3 (the `!` collision) is answered by §2.3**, conditional on §7.1.
- **R4, tree-sitter's call-statement merge** (§1.2 finding 5) predates 4.0 and becomes
  pervasive with #510. Batch 6 B must fix it before the respelled corpus reaches
  `editors.rs`, or every `print` line before a binding highlights as a pattern.
- **R5, the identity gate's parenthesis allowance.** `MIGRATION.md` §3.11's default gate
  forgives brackets; nothing in this design needs it, and the integrator should run these
  five with `--strict` so that a misplaced bracket is caught rather than forgiven.
- **R6, #516 (field shadows) and #511 (scope).** §7.1 rule 1 reads the same scopes; if
  #516 refuses a parameter named like a field, it refuses nothing §7.1 depends on.
- **R7, raw identifiers.** §3.4 step 1 depends on how the emitter writes `r#not`; to be
  checked in batch 3 B's RESEARCH.
- **R8, #527's count.** `and` and `not` are two of #503's twenty; nothing here adds a
  keyword beyond them. `@voltaic::macro` (OQ9) is an attribute, not a keyword.

---

## 11. GRAMMAR.md changes, collected

| Section | Row | Change |
|---|---|---|
| 1.1 | String interpolation | "later `\->` arguments" → "later arguments" |
| 1.2 | Function definitions | `main` needs no signature (#508) |
| 1.4 | Operators and precedence | words at the symbols' rungs (#506) |
| 1.4 | *Boolean operators* (new) | `SUGARED`, `examples/boolean_words.vlt.md` (#506) |
| 1.4 | A pattern test as a value | `not (…)`, `and`/`or`, `or` continues the pattern, `ui/or_after_is.vlt.md` (#506) |
| 1.4 | Function calls | `f!`, the no-argument call (#509) |
| 1.4 | Method calls, field access | `recv.name!`; the unit-literal paragraph deleted; `(m.f)!` (#509) |
| 1.4 | Closures | `x -> e`, the slot rule, bracketed typed parameters (#507) |
| 1.4 | `move` closures | `move x -> x + n` (#507) |
| 1.4 | Macro invocations | `name a b`, recognition (#510) |
| 1.4 | Macro invocation with a non-expression argument | glued body only (#510) |
| 1.6 | *A block's value* (new) | statement tail is `()`, `run/statement_tail.vlt.md` (#508) |
| 1.6 | Guards, `match`, `while` | `and g`, `not (c)` (#506) |

---

## 12. Open questions

Questions doc 138 §6 did not ask, each with a recommendation. None is decided by this
document; the body marks where it relies on one.

- **OQ1. `not` against comparison and `is`.** *Recommend:* `not` binds as Rust's `!`,
  tighter than every binary operator, so `not x is Some _` is `(not x) is Some _` and the
  negated test is `not (x is Some _)`. Reasons in §3.1: byte identity, Q9's bitwise `not`,
  Haskell's precedent. The alternative (Python's, looser than comparisons) reads better in
  English and costs brackets in the migrated corpus and a parenthesis-forgiving gate.
- **OQ2. `-> ()` in an arrow signature.** Ruling 4 removes the unit result type, and its
  example is `main : ()`. *Recommend:* retire only a signature whose whole type is `()`;
  keep `f : A -> ()`, since `f : A` would read as a value. 521 compiler sites stay.
- **OQ3. Is a redundant `()` tail refused, or only removed by the formatter?**
  *Recommend:* removed by the formatter and the migrator, not refused — it is the unit
  literal, which stays legal everywhere else.
- **OQ4. `mut` lambda parameters.** *Recommend:* not carried into the bare form, on the
  assumption that #518 infers `mut`. If #518 is declined, `(mut x) -> …` is the bracketed
  spelling.
- **OQ5. Constructor patterns as lambda parameters.** 3.x allows names, `_`, `()` and
  tuples only. *Recommend:* keep that set in 4.0 (no widening in a release that is meant to
  shrink); `(Some x -> x)` is `VLT0171` with a help pointing at a ladder.
- **OQ6. A signature-free function whose tail type Lattice cannot solve**, `main` included.
  *Recommend:* `VLT0128` as today, its help adding *"or end the body with a statement"*.
  Not special-casing `main` keeps one rule.
- **OQ7. Is a no-parameter equation a function or a value after #521?** *Recommend:* a
  function, called with `!`, whatever #521 infers, so that the surface never depends on
  inference. For batch 0 B (#521) to confirm.
- **OQ8. Verbatim macro bodies.** *Recommend:* keep the **glued** form, `name!(…)`,
  `name![…]`, `name!{…}`, as the Rust spelling copied through, and retire the spaced and
  indented forms. The alternative, every verbatim body in a `rust` block, makes `!` mean
  only *call* but turns 27 one-line `vec![…]`/`matches!(…)`/`rsx!{…}` sites into two-line
  blocks and moves type-position macros (`pair![u8]`) to a form that has no type position
  today. Note that #510's criterion *"no `!` macro call … remains"* then reads as *no
  `name! \->` call*.
- **OQ9. Marking a crate macro with no interface.** *Recommend:* an outer attribute on the
  import, `@voltaic::macro`, over a keyword or an import-list sigil; it costs nothing
  against the keyword budget and disappears once #529's interface file covers the crate.
- **OQ10. Method references, `(.len!)`.** With `!` marking the call, `(.len!)` could mean
  `|x| x.len()`, retiring `AGENTS.md`'s trap that `(.f)` is a field section. *Recommend:*
  not in 4.0 (additive, so a 4.x minor can add it after the freeze); recorded because
  Q7's *sections stay bare* is the line it would extend.
- **OQ11. This document's number.** Doc 138 says each design is `docs/<doc> - <plan> -
  <Name>.md`, but the three batch-0 documents each cover several tickets and the brief
  numbered them doc 139–141. *Recommend:* leave this one without a plan number, as docs
  134 and 136 are, and let each ticket's EXECUTE plan take a plan number when it is
  written.

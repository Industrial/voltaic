# Plan 141 — What Is Implicit

Status: `design`, wave 1 of eight tickets, for the owner's ruling at G0
Programme: Industrial/voltaic#503, batch 0 B of `docs/138 - Voltaic 4 Plan of Plans.md`
Tickets: #511 (plain `=` reassigns), #513 (errors propagate by default), #514 (borrows
inferred at call sites), #516 (no local may reuse a field's name), #518 (`mut` inferred),
#519 (`move` inferred), #520 (`async` inferred), #521 (`const` inferred)
Written 2026-12-23 against `plan/v4` at `3b8ae0ca` (3.1.0 plus doc 138).

Doc 138 §6.3 asked Q11–Q17 of this area, and the owner accepted every recommendation as a
ruling on 2026-12-23 (#503). This document takes those as decided and does not reopen
them. Where the design meets a question §6 did not ask, it is written in §12 as an open
question with a recommendation, and the body says which choice it assumed.

One rule governs all eight tickets, and it is #503's: *something is implicit only when the
choice cannot change what the program does or what it costs. Everything inferred stays
visible in inlay hints, `voltaic sig` and the `.vrs`.* `AGENTS.md`'s charter applies with
force: **Lattice computes what the emitter writes down, and it is not a type checker.** A
program Lattice accepts and rustc rejects is a Lattice bug. Nothing here inserts a clone.

---

## 0. Summary

| Ticket | 4.0 spelling | Emitter writes | Both spellings | Migrator | Retired spelling |
|---|---|---|---|---|---|
| #516 | a binder in a member may not reuse a field's name or `it` | unchanged | not a respelling: a new error, batch 2 | rename, alpha-identity gate | none; new `VLT0302` |
| #518 | `x = e`; `mut` never written on a binding | `let mut` from the uses, and from the binders #514 lends `&mut` (ruling 2027-01-01, §4.2) | additive: inference fills a missing `mut` | delete `mut` where inferred | `mut x = e` → `VLT0118` |
| #511 | `x = v`: same depth binds, inner scope assigns | `let x = v;` or `x = v;` by scope | meaning-changing: shadows renamed, then the flip, in the window (§5.3) | rename inner shadows; `:=` → `=` | `:=` → `VLT0118` |
| #514 | `head ys`; `&` stays legal and stays in types | `head(&ys)` from the callee's parameter | additive | delete a `&` inference supplies | none |
| #513 | a fallible call propagates; `~e` keeps the value | `e?` | the 3.x switch: `@!voltaic::propagate` on every file | `--propagate` on every file | `?`, the attribute → `VLT0118` |
| #519 | a closure, never `move` | `move` where it escapes | additive bar a reviewed diff | delete `move` where inferred | `move` → `VLT0118` |
| #520 | no `async` on a signature | `async fn` where the row holds `async` | additive | delete the marker where inferred | `async` marker → `VLT0118` |
| #521 | `NAME : T = v`; no `const` | `const`, `const fn` (private only) | `const fn` is a reviewed golden diff, alone | delete `const` | `const` → `VLT0118` |

Three escape hatches cover every case inference cannot settle, and none is a keyword:
`x@unique` (a mutating use, §4), `x@owned` on a capture (an owning closure, §8), and
`@async` above a signature or binding (§9, Q-B). The first two exist since plan 96 leaf 5;
the third is proposed and is the owner's choice under Q17.

---

## 1. What was read, and the counts

Read: #503 and its ruling comment; #511, #513, #514, #516, #518–#521 and #497 (none of the
eight has a comment); doc 138 whole; `AGENTS.md`; `docs/MIGRATION.md` §3.11; doc 87's
layout; `docs/GRAMMAR.md` rows 57–58, 75, 105–107, 136, 153–160, 185, 192–195;
`docs/DECLINED.md` lines 175–182 and 382, 542; doc 93 §1.3 and §10.2/§10.8; doc 105 §2.2
and §6; doc 112 §12; the propagation fixtures under `crates/voltaic-cli/tests/run/` and
`ui/`; `tests/lint/shadow_warning.vlt.md`; `tests/check/immutable_assignment.vlt.md`;
`crates/voltaic-diag/vlt/code.vlt.md`'s catalogue and bands.

Counts over the code blocks of the 269 `crates/*/vlt/**/*.vlt.md` pages and the 99
`examples/*.vlt.md`, strings blanked. They are an indentation heuristic (the script is
`.tmp/v4/implicit/scope.py` and `census.py`, untracked); each ticket's RESEARCH leaf
replaces them with resolver counts.

| What | Compiler | Examples |
|---|---|---|
| `:=` in all | 969 | 9 |
| … to a place (field, index, deref): always an assignment | 283 | 7 |
| … to a name bound in an outer scope: means the same in 4.0 | ~490 | 1 |
| … to a name bound **at the same depth**: no 4.0 spelling keeps its Rust | **5** | 0 |
| … to a name the heuristic could not place (guard arms on one line) | ~100 | 0 |
| `_ := e` | 0 | 1 (`examples/hole.vlt.md`) |
| an inner-scope `x = e` over an outer `x`: **changes meaning in 4.0** | ≤ 26, ≥ 6 of the first ten artefacts (members read as blocks) | 1 (`examples/control.vlt.md`'s `shadowed`) |
| a same-depth `x = e` over `x`: unchanged in 4.0 | ~140 | 0 |
| `mut x = e` | 4,354 | 50 |
| `&mut` | 1,666 | 13 |
| files under `@!voltaic::propagate` | 105 of 269 | 3 of 99 |
| `?` in those files, which no finder could supply | 327 | 7 |
| `?` in the other files | 372 | 9 |
| … of which on a bare name (`arrow?`), not a call | 23 | 0 |
| `~e` | 281 | 6 |
| `move \` | 12 | 1 |
| `async` on a signature, `async` block | 0, 0 | 9, 2 |
| `const` item; `const` on a function signature | 252; 0 | 19; 4 |

Three of these change the design, and the tickets did not know them:

1. **The 327 hand-written `?` under the attribute are the residue the name-keyed finder
   cannot see** (doc 112 §12): calls into `std`, which
   is excluded on purpose, `.map_err (…)` and `.ok ()` chains, and methods of a dependency
   type, which are keyed by name alone. `?` is refused in 4.0, so every one of them must be
   supplied by inference. That needs `std`'s and the dependencies' signatures, which is
   #623, so **#513 depends on #623** (doc 138 §2.1 has #623 → #514 only).
2. **Inferred error unions (#140) do not work under propagation** (doc 105 §6: *"A file with
   `@!voltaic::propagate` gets no unions: Lattice does not know `Ok` there"*). When
   propagation becomes the default, unions stop working in every file unless Lattice
   models a propagated call. That is a leaf of #513, not a follow-up (§7.2).
3. **Five same-depth `:=` have no 4.0 spelling that emits the same Rust.** Same depth is a
   new binding under Q11, so `at := first` becomes `let at = first;`. They are manual (§5.4).

---

## 2. The shape every inference takes

Each of the eight follows one pattern, which is what keeps rustc the independent check:

1. **Lattice reads a fact it already has** — a callee's parameter type, a use that mutates,
   a row, a scope — and the emitter **writes the Rust a careful author would have
   written**: `&ys`, `let mut`, `?`, `move`, `async fn`, `const`.
2. **Where the fact is unknown, the emitter writes the argument as it is** and rustc's error
   is mapped back onto the `.vlt` with a help that names the escape hatch. Voltaic never
   guesses towards a more permissive lowering, and never inserts a clone, a `move` it cannot
   justify, or a `?` into a position that could also hold the `Result`.
3. **The inferred fact is visible** in three places: an LSP inlay hint at the site
   (`&`, `mut`, `?`, `move`, `async`, `const`), `voltaic sig`'s row, and the `.vrs`.

Name resolution — which binding a name refers to — is needed by #511 and #516. It is not
type checking. Plan 54 §1.3 refused it as *"the scope tracking `AGENTS.md` forbids"*;
`crates/voltaic-driver/vlt/scope.vlt.md` (`bound_in`, for specialisation) already computes
every binder with its extent, and the charter reversal (doc 90 - 92) permits Lattice to know
it. This document reuses that page, extended.

---

## 3. #516 — a binder in a member may not reuse a field's name

Lands first (batch 2 C), because #511's member case depends on it.

### 3.1 The 4.0 spelling

Inside a **member with a receiver** (a function under its type whose first parameter is
`Self`, `&Self`, `&mut Self` or `mut Self`, where #320 puts the receiver's fields in scope
as bare names), no binder may take the name of a field of the receiver's type, nor the
receiver's own name `it`. A binder is every way a name is introduced:

- a parameter of the member, or of a local function in it;
- a local binding (`x = e`, a refutable `Some x = e else …`, a typed `x : T = e`);
- a pattern binder: an equation row, a guard row's `is` test, a `match`-shaped row, an
  or-pattern, a `ref`/`ref mut` binder, a record pattern's punned field;
- a lambda parameter;
- a comprehension draw (`x in xs`), a `do` row (`x <- e`), a `where` entry, a `with` binder.

A member **without** a receiver (an associated function such as `new`) has no fields in
scope, so `new count = Counter count: count` is legal and stays the idiom.

```voltaic
data Counter
  count u32
  step  u32

  bump : &mut Self -> u32 -> ()
  bump by =
    count += by * step

  reset : &mut Self -> u32 -> ()
  reset count =                 # VLT0302: `count` is a field of `Counter`
    …
```

A bare name in a member then always means exactly one thing: a field, a local, or the
receiver.

**GRAMMAR.md:** #320's fields-by-name rule has no row of its own today (row 106, *The
receiver, marked in a type*, is the nearest). A SUGARED row *Fields by name in a member* is
added, citing `examples/receiver.vlt.md`: *"a binder in such a member may not reuse a
field's name or `it` (`VLT0302`, #516)"*.

### 3.2 The lowering

Unchanged. The rule refuses programs; it adds no Rust. A field read keeps lowering to
`self.count`, which is what makes #497's misprint impossible: there is no binder that could
shadow the receiver for `voltaic fmt`'s `itify` to misread.

### 3.3 Both-spellings phase

Not a respelling, so there is no second spelling. It is a new error landed directly in
batch 2, with every tracked corpus renamed in the same PR (doc 138 §3.3 batch 2 C). Q4
ruled no 3.2.0 from the window, so no released compiler refuses a program 3.1 accepted.

### 3.4 The migrator

`migrate4/shadow_rename` renames each offending binder and every use it reaches, to the
field's name with `_local` appended (`count_local`), then a number on collision
(`count_local2`). The receiver's `it` becomes `each`, which is what #320 did by hand.

The gate cannot be byte identity: the Rust's local identifier changes. It is
**alpha-identity**: the 3.x Rust, with the rewrite's rename map applied to its locals,
equals the 4.0 Rust byte for byte. The map is the rewrite's output, so the gate checks a
claim the rewrite makes. This gate is new and belongs in #505's framework (batch 2 A); #511
uses it too (§5.4). If the framework does not have it in time, the compiler's own shadows
are renamed by hand in batch 2 C as doc 138 already plans, and the user-facing rewrite waits
for it.

**Manual:** none.

### 3.5 Diagnostics

- **`VLT0302` (new, name-resolution band):** *"`count` is a field of `Counter`, and a
  parameter of a member may not reuse it"* — the binder kind named (parameter, local,
  pattern binder, lambda parameter, draw, …). Help: *"rename it, for example
  `count_local`; inside a member, `count` already reads the field"*. For `it`: *"`it` is the
  receiver of this member"*. Labels on the binder and on the field's declaration.
- No retired spelling.

### 3.6 Fixtures and gates

- `crates/voltaic-cli/tests/ui/field_shadow_{parameter,local,pattern,lambda,draw,receiver}.vlt.md`
  with `.stderr`.
- `crates/voltaic-cli/tests/fmt/receiver_shadow.vlt.md` — #497's reproduction: a member with
  a binder named `it` near a field read; asserts the formatter output re-parses (it is now
  `VLT0302` on input, and the fixture pins that `fmt` refuses rather than emits `self`).
- `crates/voltaic-cli/tests/run/field_new_idiom.vlt.md` — `new count = …` in a receiverless
  member stays legal and runs.
- LSP: a `field` semantic token on each bare field read in a member (#516 AC 3), asserted in
  `crates/voltaic-lsp/tests/` beside the existing token tests.
- `migrate4/shadow_rename/` input, expected output and rename map.
- RESEARCH 1's count is the resolver's, produced by batch 2 C before the rule is armed.

### 3.7 Risks

- **#515** (labelled records): a record pattern's punned field binds the field's name, so
  matching another value of the receiver's own type inside a member (`other is Point x y`)
  is refused and must be written with labels (`Point x: ox y: oy`). The names design should
  say so beside its pattern rules.
- **#511**: once a local cannot be named like a field, a bare `count = 1` in a member is
  never a new local, so it is always the field's assignment (§5.1). That is why #516 lands
  first.

---

## 4. #518 — `mut` is inferred from use

### 4.1 The 4.0 spelling

`mut` is never written on a binding. Q14 ruled that `mut` stays **contextual in type
position**: `&mut T`, `&mut Self`, `mut Self` and `&raw mut` are unchanged.

```voltaic
count_words : &str -> usize
count_words text =
  n  = 0
  it = text.split_whitespace!
  loop
    Some _ = it.next! else break
    n += 1
  n
```

emits `let mut n = 0;` and `let mut it = text.split_whitespace();`.

**GRAMMAR.md:** *`let` bindings, `let mut`* (row 192) becomes *"`x = e`; `mut` is inferred
from use (#518)"*. *The receiver, marked in a type* (row 106) unchanged. *References,
`&mut`* (row 105) unchanged.

### 4.2 The lowering

A binding (a local, a pattern binder, a parameter) is emitted `mut` when Lattice finds at
least one **mutating use** of it, and only then:

1. an assignment to it from an inner scope (#511), or a destructuring assignment naming it;
2. a compound assignment (`+=` and the other nine), at any depth;
3. an assignment or compound assignment through a place rooted at it **by value**:
   `x.f = v`, `x[i] += 1`, `x.a.b = v` (not when `x : &mut T`, which needs no `mut`);
4. a `&mut x` — written, inferred by #514 from a `&mut T` parameter, or `x@unique`;
5. a method call whose receiver is `&mut self`, on `x` or on a place rooted at it
   (`x.items.push v`), as doc 94 §10.12 (#647) already resolves for a field;
6. a capture mutated inside a closure, which is (1)–(5) from the closure's body.

**Source 4 when #514 infers the `&mut` (the owner's ruling, 2027-01-01).** A bare argument
that #514 lends `&mut` is not in the program Lattice listed the uses of, so its binding
could not be found from its uses. The owner chose, of three options (#518 follows #514's
inferred borrows itself; the `mut` stays written; #514 records what it lends), the third:
`borrow_arguments` returns the binders of the names it lends `&mut`, and the `mut` inference
reads that record as it reads its own uses. The record is exact, since taking `&mut` of a
binding needs it `mut`, and it keeps #514 the only place that decides a borrow
(`crates/voltaic-driver/vlt/borrow.vlt.md`, `crates/voltaic-cli/tests/run/mut_inferred_lent.vlt.md`).
A **parameter** with a mutating use is emitted `mut name: T`. That is new Rust only for new
programs: 3.x could not write it, and wrote `x = x` then `mut x`, which #511 keeps meaning
the same (a same-depth rebinding) and therefore keeps emitting the same `let mut x = x;`.

A **pattern binder** with a mutating use is emitted `mut` in the pattern (`Some(mut v)`).
`ref mut` (row 185) is a borrow mode on the binder, not mutability of the binding, and stays
written: `mut` is contextual after `ref` as it is after `&` (§12, Q-E).

**Unknown:** a method whose receiver mode Lattice cannot see. No `mut` is emitted; rustc's
`E0596` (or `E0384`) is mapped back with the help *"Voltaic could not see that `next`
mutates `it`; write `it@unique.next!`, or import the method's signature"*. `x@unique` is
plan 96's existing mode ascription and lowers to `&mut x`, which rustc autoderefs for a
`&mut self` method.

**Never unused:** `mut` is only ever emitted from a mutating use Lattice found, so an unused
`mut` in the output (rustc's `unused_mut`, an error under the compiler's `-D warnings`) is a
Lattice bug by the charter, and `tests/check/` gets a case per source above.

### 4.3 Both-spellings phase

Additive. A missing `mut` with a mutating use was rustc's `E0384`/`E0596` in 3.x, so
inferring it only turns rejected programs into accepted ones; a written `mut` stays legal
and means the same through the window. One expectation changes on purpose:
`tests/check/immutable_assignment.vlt.md`, whose whole point was that Voltaic never adds a
`mut`, becomes a `run/` fixture, and its text is corrected with the date.

### 4.4 The migrator

`migrate4/mut` deletes each `mut` from a binding whose inferred mutability is the same,
gated on byte-identical Rust. It runs **after** #511's `:=` rewrite, because an inner `=`
is the mutating use that keeps a `mut` inferred.

**Manual:** a `mut` inference cannot reproduce — a method Lattice has no receiver mode for,
or a `mut` rustc would have warned unused. The report names each; the fix is `@unique` at
the mutating use or the method's signature. `std`'s receivers are typed by #623 first, which
is what makes the 1,220 `mut it = xs.iter ()` cursors in the compiler inferable
(`Iterator::next` is `&mut self`). **#518 depends on #623**, as #513 does.

### 4.5 Diagnostics

- `VLT0118` on `mut x = e`: *"`mut` is inferred from use; delete it"*.
- No new error. The mapped `E0596`/`E0384` help above.
- `VLT1003` (*ShadowedBinding*, help naming `:=`) is retired at refusal: its premise, a
  `mut` binding rebound with `=` where `:=` was probably meant, has no 4.0 spelling. The
  number is not reused.

### 4.6 Fixtures and gates

- `run/mut_inferred_{assign,compound,place,borrow,method,capture,parameter,pattern}.vlt.md`,
  one per source in §4.2, each with `.stdout`; the golden `.vrs` of each pins the `mut`.
- `check/mut_unknown_receiver.vlt.md`: a method with no signature; asserts the mapped help.
- `crates/voltaic-cli/tests/keyword_usage.rs` asserts the new count (AC 3), by the
  integrator at refusal.
- `migrate4/mut/`.

### 4.7 Risks

- **#509** (`!` calls): `it.next!` is a no-argument method call, so (5) reads the same
  either way. No interaction beyond spelling.
- **#514**: an inferred `&mut x` argument is a mutating use. The two must share the
  parameter-type lookup, or `x` is borrowed `&mut` from an immutable binding.

---

## 5. #511 — plain `=` reassigns, and `:=` is gone

### 5.1 The 4.0 spelling (Q11)

`target = value`:

| Target | Meaning |
|---|---|
| a place that is not a bare name: `x.f`, `x[i]`, `*r` | assignment, as `:=` is today |
| `_` | discard, `let _ = value;` |
| a name **bound at the same depth** (the same statement list), or not bound at all | a new binding, a Rust shadow, so its type may change |
| a name **bound in an enclosing scope** — an outer block, a loop or guard body's parent, a closure's enclosing function | assignment to that binding |
| a bare name in a member that is a field of the receiver | assignment to the field (`self.count = v`), which #516 makes unambiguous |
| a pattern of names | all names outer: destructuring assignment; none outer: new bindings; **mixed: `VLT0303`** |

The function's parameters are at the depth of its body's top level, so `text = text.trim!`
there is the familiar shadow, not an assignment to the parameter.

```voltaic
running_total : &[i64] -> Vec i64
running_total xs =
  total = 0
  out   = Vec::new!
  it    = xs.iter!
  loop
    Some x = it.next! else break
    total = total + x           # an inner scope: assigns the outer `total`
    out.push total
  out
```

emits `let mut total = 0; … total = total + x;`. A closure body is an inner scope (doc 138
Q11), so `xs.for_each (x -> sum = sum + x)` assigns `sum` (lambda spelling is #507's).

Same depth stays a binding, and its cost is stated, not hidden: a shadow keeps the old value
alive until the end of the block, where an assignment would drop it at once. An author who
needs the old value gone first writes `drop x` before the rebinding. There is no same-depth
overwrite spelling (§12, Q-A).

**GRAMMAR.md:** *Assignment* (row 193) becomes *"`x = e` from an inner scope, and any
`place = e`; `:=` is `VLT0118` (#511)"*. *Shadowing* (row 195) becomes *"a same-depth
`x = e` over `x`; an inner-scope one is assignment"*, citing a new 4.0 example in place of
`examples/control.vlt.md`'s `shadowed`. *Assignment to `_`* (row 153): `_ = e`. *Compound
assignment* (row 194): unchanged; a compound always mutates, at any depth.

### 5.2 The lowering

The resolver (scope.vlt.md, extended) classifies each `=` by the table above. A binding is
`let pattern = value;` (with `mut` from #518); an assignment is `place = value;`; a
destructuring assignment is `(a, b) = value;`, legal Rust since 1.59. No new Rust construct.

### 5.3 Both-spellings phase

`:=` and `=` are both accepted throughout the window, and **`:=` keeps its meaning**. What
changes meaning is an inner-scope `x = e` over an outer `x`: a shadow in 3.x, an
assignment in 4.0.

Doc 138 §1 fact 4 says the meaning *"flips only at refusal"*. That cannot carry the
crossing: once the shadows are renamed, the crossing rewrites `x := v` to `x = v` (batches
7–8), and in a window where an inner `=` still shadows, that rewrite changes what the
program does. The design therefore flips the meaning **in the window, in #511's own PR
(batch 5 A)**, in this order:

1. `migrate4/shadow_rename` renames every inner-scope shadow in every tracked corpus,
   alpha-identity gated. After it, no tracked program has the shape whose meaning changes.
2. The resolver gives an inner-scope `=` over an outer name the 4.0 meaning. Every corpus
   is byte-identical, because none has the shape.
3. g2 chain refresh. The g2-written compiler source has no inner shadows, so the old blob
   and the new tree agree on every file it compiles; the g4 blob cut at T1 reads the 4.0
   meaning, and only `g4` crates use it.

`:=` stays accepted until batch 10. No user program is exposed: Q4 ruled no release from
the window. This is a deviation from doc 138's text and is listed as Q-C for the turn plan
(batch 1 A) to adopt.

### 5.4 The migrator

Two rewrites, in this order:

- **`migrate4/shadow_rename`** (shared with #516): an inner-scope binder over an outer name
  gets `_inner` appended (then a number), with every use it reaches; alpha-identity gate.
- **`migrate4/reassign`**: `x := v` → `x = v` where `x` is bound in an outer scope, and
  `place := v` → `place = v`; byte-identical Rust. `_ := e` → `_ = e` changes `_ = e;` to
  `let _ = e;`, which is the same program; the gate accepts exactly that difference, as it
  accepted #317's `x += v` (`docs/MIGRATION.md`, *Compound assignment*).

**Manual:** a same-depth `x := v` (5 in the compiler: `hash.vlt.md:517`,
`ladder.vlt.md:341`, `legacy.vlt.md:309`, `respell.vlt.md:227`, `parser.vlt.md:515`; 1
fixture, `tests/check/immutable_assignment.vlt.md`). Its 4.0 reading is a new binding, and
the Rust changes from assignment to `let`. The report names each with two fixes: move the
assignment into the branch or loop body that already follows it, which is how all five read,
or rebind and let `mut` be inferred on the new binding. A mixed pattern `(a, b) := pair`
over one outer name is manual (one in the corpus).

### 5.5 Diagnostics

- `VLT0118` on `:=`: *"`:=` is retired: write `x = v`. From an inner scope `=` changes
  the outer binding; at the same depth it binds a new one"*.
- **`VLT0303` (new, name-resolution band):** *"this pattern assigns `a`, which is bound
  outside, and binds `b`, which is new"*. Help: *"bind `b` on its own line, or rename `a`"*.
- **`VLT1008` (new lint, the typo the ruling named):** an inner-scope `=` that binds a
  **new** name, never read, within edit distance 2 of a binding in an enclosing scope:
  *"`cuont` is a new binding and is never read; did you mean `count`, bound on line 3?"*. A
  new name never read without a near neighbour is rustc's `unused_variables`, and an
  assignment never read is rustc's `unused_assignments`; both are already mapped back onto
  the `.vlt` (#511 AC 3 is met by the three together).

### 5.6 Fixtures and gates

- `run/assign_{same_depth,inner,closure,pattern,member,place,discard}.vlt.md` — one per case
  the ticket names (AC 2), each with `.stdout`; `assign_same_depth` changes type on rebinding.
- `ui/assign_mixed_pattern.vlt.md` (`VLT0303`).
- `lint/typo_binding.vlt.md` and `lint/typo_binding_silent.vlt.md` (`VLT1008`, and the
  case that must stay silent: a new inner binding that is read).
- `examples/scope.vlt.md` (new) replaces `shadowed` as the GRAMMAR citation for both rows;
  `examples/control.vlt.md`'s `shadowed` is renamed by the rewrite in the batch 5 A PR.
- `migrate4/shadow_rename/`, `migrate4/reassign/`, `migrate4/reassign_same_depth/` (the
  manual report).
- `tests/lint/shadow_warning.vlt.md` is retired with `VLT1003` at refusal.

### 5.7 Risks

- **The shadow rename must find every inner shadow.** If it misses one, the flip in §5.3
  changes that program, and the identity gate catches it only because a shadow and an
  assignment always differ in Rust (`let` against none). Batch 5 A's PR therefore runs every
  corpus with the flip and requires byte-identity before merging.
- **#508** (no trailing `()`): a body ending in an assignment returns `()`, which is what
  Rust does already.
- **#507** (bare lambdas): a lambda body is an inner scope, so `x -> total = total + x`
  assigns; the tokens design's ambiguity table should carry the case.

---

## 6. #514 — borrows inferred at call sites

### 6.1 The 4.0 spelling

An argument is written bare, and the compiler writes `&` or `&mut` from the callee's
parameter type. `&` in types is unchanged. Q13: an explicit `&x` stays legal; `&mut` has no
mark at the call site and gets an inlay hint, because the callee's signature decides.

```voltaic
head : &[i64] -> i64
head ys = ys[0]

grow : &mut Vec i64 -> ()
grow ys = ys.push 1

main =
  xs = vec [3, 4]
  grow xs                 # grow(&mut xs); `xs` is inferred `mut`
  print "{(head xs)}"     # head(&xs)
```

**GRAMMAR.md:** *Borrow, mutable borrow and clone at a use* (row 136): the sentence *"the
`&` operator is kept for signed callees by decision (#344)"* becomes *"a borrow is inferred
from any callee whose parameter type is known — same file, another file, a dependency or
`std` (#514); an explicit `&x` stays legal"*.

### 6.2 The lowering

For a non-receiver argument `a` of type `A` to a parameter of type `P` (Rust already
auto-refs receivers, RESEARCH 5):

| `P` | `A` | Emitted |
|---|---|---|
| `&T` | `T` | `&a` |
| `&mut T` | `T`, `a` a place | `&mut a`, and the place's root is a mutating use (#518) |
| `&str`, `&[T]`, `&Path`, `&OsStr`, `&T` from `Box T` | `String`, `Vec T`, `PathBuf`, `OsString`, `Box T` | `&a`, relying on rustc's deref coercion (a fixed table, plus `Deref` instances Lattice can see) |
| `&T` / `&mut T` | already `&T` / `&mut T` | as written |
| a type parameter, `impl Trait`, a constrained `T` (`AsRef<Path>`, `Into<String>`) | anything | **as written** (Q13) |
| `T` by value | `T` | as written (a move) |
| unknown — a closure parameter, a macro argument, a callee with no signature | anything | **as written** |

The parameter types come from the same-file signature, a sibling's `.vlt.sig`, imported
rustdoc signatures (#45) and `std`'s (#623). A call by path goes through #512's resolver.

**Never a clone.** A by-value parameter given a binding the caller uses afterwards is
rustc's `E0382`, mapped back with *"`f` takes `xs` by value; pass `&xs` if `f` can take a
borrow, or `xs@clone` to copy it"*. A generic parameter given a value the caller still
needs is the same error with the same help. Lattice does not track moves; that is rustc's.

### 6.3 Both-spellings phase

Additive. In 3.x a bare argument to a signed `&T` parameter is rustc's `E0308`, so no
accepted 3.x program has one; inferring it changes no accepted program's Rust. An explicit
`&` keeps working forever.

### 6.4 The migrator

`migrate4/borrow` deletes each `&` / `&mut` at a call site where inference supplies the
same, with the parentheses it leaves redundant (`head (&ys)` → `head ys`); byte-identical
gate. Lattice marks each argument it would borrow, so the rewrite deletes exactly those and
does not need a compile per candidate.

**Kept, not manual:** a `&` before a generic or unknown parameter stays written and is
legal 4.0. `std::fs::read_to_string (&path)` keeps its `&` (`P: AsRef<Path>`), and the
gate is what proves it must: deleting it would move `path`.

### 6.5 Diagnostics

- No retired spelling.
- No new code. The mapped helps: `E0308` at an argument whose callee is unknown, *"Voltaic
  could not see `f`'s parameter type, so `xs` is passed as written; write `&xs`"*; `E0382`
  as in §6.2.

### 6.6 Fixtures and gates

- `run/borrow_inferred_same_file.vlt.md`, `run/borrow_inferred_sibling/` (two files),
  `crates/voltaic-cli/tests/rustdoc/borrow_inferred.vlt.md` against `probe`'s signatures —
  the three places AC 1 names, each emitting `head(&ys)`.
- `run/borrow_inferred_mut.vlt.md`, `run/borrow_inferred_deref.vlt.md` (`String` to
  `&str`, `Vec` to `&[T]`).
- `check/borrow_unknown_callee.vlt.md` and `check/borrow_moved_then_used.vlt.md` — the
  fallback and the no-clone case, mapped from rustc. **These are `check/`, not `ui/`:** AC 2
  and 3 say `ui/`, but `ui.rs` runs `voltaic build`, which never invokes rustc, so a case
  whose diagnostic is rustc's cannot live there (plan 54 §11.1 found the same).
- `migrate4/borrow/`.
- `docs/DECLINED.md`: the row is lifted with this text, under the owner's G0 ruling:

  > | ~~Deleting the expression-level `&x` / `&mut x` operator~~ | — | **Lifted 2026-12-23
  > (owner, #503 ruling 11; #514).** A borrow is inferred at a call from the callee's
  > parameter type wherever Lattice knows it: the same file, a sibling's sidecar, a
  > dependency's imported signatures (#45) and `std` (#623). **Limits:** a generic, `impl
  > Trait` or unknown parameter gets the argument as written, and rustc's error names `&x`;
  > an explicit `&x` stays legal; `&` stays in types; `&mut` has no call-site mark, only an
  > inlay hint; no clone is ever inserted. |

### 6.7 Risks

- **#623 is a hard prerequisite** (doc 138 already orders it). Without `std`'s parameter
  types, every `std` call keeps its `&` and the rewrite deletes almost nothing.
- **#510** (macros as calls): a macro's arguments are tokens, so they are never borrowed by
  inference, even once `format "…" x` looks like a call. Lattice's `typed_macro.vlt.md`
  types a few macros' *results*, not their parameters.
- **#512**: a call by path needs the dot resolver to find its signature. Batch 4 runs them
  side by side; #514 resolves through the resolver's API, not by parsing `::`.

---

## 7. #513 — errors propagate by default

### 7.1 The 4.0 spelling (Q12)

In a function whose result is `Result` or `Option`, a call that Lattice knows can fail, of
the same kind, passes its failure up with no mark. `~e` keeps the `Result` or `Option` as a
value. `?` is refused, and so is `@!voltaic::propagate`.

Whether a call propagates is decided by where its value goes:

| Where the value goes | Propagated? |
|---|---|
| a statement, value discarded | no (as today) |
| the function's tail, the function returning the same kind | no (#417, as today) |
| behind `~` | no |
| a position whose expected type Lattice knows is `Result`/`Option`: a parameter so typed, an ascription, a field, an element of a typed collection, the left of `else`, the scrutinee of `is` | **no — new** |
| a position whose expected type Lattice knows is the payload, or a fresh binding later used as the payload | **yes** |
| a position that could hold either — a generic parameter, a `{x:?}` hole, a macro argument whose type `typed_macro.vlt.md` does not know, a binding used only in such positions | **`VLT0717`**: write `~` or a type |

```voltaic
load : &str -> Result u32 String
load path =
  text  = std::fs::read_to_string path      # propagated: read_to_string(path)?
  n     = text.trim!.parse!                 # propagated
  maybe = ~cached path                      # kept: a Result value
  Ok n
```

**Kinds.** A call that fails with `none` in a function that returns `Result` (or the
reverse) is not propagated: it is `VLT0705` with the help *"convert it with `.ok_or e` (or
`.ok!`), or keep it with `~`"*.

**Error types.** Propagation emits `?`, so rustc's `From` conversion applies exactly as for
a hand-written `?`; in a signed function a missing `From` is rustc's `E0277` mapped back
(RESEARCH 2). In an unsigned function the inferred union (#140) gains the call's error,
which needs §7.2.

**Not a call.** A bare name or field of fallible type (`split = arrow?`, 23 in the compiler)
has no 4.0 spelling under the ticket's call-centred rule. The design assumes Q-D's
recommendation: a fallible **value** propagates where its expected type is known to be the
payload — a typed binding `split : usize = arrow`, an argument to a signed parameter, an
arithmetic operand — and never into a fresh untyped binding, so `copy = maybe` copies.

**Unknown callee.** A call Lattice cannot type is not known to fail, so it is not
propagated, as today. If its `Result` then reaches a payload position, rustc's `E0308` is
mapped back with *"Voltaic could not see that `weird` can fail; import its signature, or
call it through a signed helper"*. A signed one-line helper whose body is the call in tail
position is the escape with no new syntax.

**GRAMMAR.md:** *`?` operator* (row 160) becomes `REMOVE`-graded in the deleted table:
*"implicit propagation (#513); `~e` keeps the value"*. A new SUGARED row *Error
propagation* cites `examples/propagation.vlt.md` (new) with the table above.

### 7.2 The lowering

The emitter writes `e?` where the table says yes. Two changes inside Lattice make that
type-directed rather than name-keyed:

1. **Fallibility comes from the callee's type**, not from `Declarations::fallible`. A call
   whose result type Lattice knows is `Result`/`Option` — from a signature, a sidecar, #45,
   or #623's `std` and receivers — can fail. This retires doc 112 §12's exclusions of `std`
   and of methods keyed by name, which existed because the name-keyed finder could not tell
   one `get` from another; a typed receiver can.
2. **A propagated call's value is its payload, and its failure joins the function's
   `fail`/`none` row.** That is what doc 105 §2.2 left unmodelled (*"a bare fallible call's
   value is its payload, which Lattice does not model"*), and it is what makes inferred
   error unions work in every file. Without it, making propagation the default switches
   #140 off everywhere.

Drop and evaluation order (RESEARCH 5): the `?` sits immediately after the call, exactly
where a hand-written `?` sat, so the Rust is the same text and rustc sees the same order.

### 7.3 Both-spellings phase

The plan's switch, not the flip (doc 138 §3.4): in the window, propagation stays behind
`@!voltaic::propagate`, the new rules above apply **only under it**, and `?` stays legal
everywhere. The new value-position rule is additive under the attribute — a 3.x program
that propagated into a `Result`-typed position was rustc's `E0308` — except the ambiguous
row, which 3.x propagated silently. Under the attribute in the window `VLT0717` is therefore
a **warning**, and becomes an error at the flip. At refusal (batch 10) the attribute becomes
the default, then is refused.

### 7.4 The migrator

`migrate4/propagate` is 3.0's `--propagate`, extended to every file: it adds the attribute,
deletes each `?` the compiler now supplies, and writes `~` where a value is kept; byte-
identical gate. At refusal, `migrate4/propagate_default` deletes the attribute line, which
changes no Rust.

**Manual**, named by the report:

- a `?` inference still cannot supply after #623 (an untyped callee): import the signature
  or wrap it in a signed helper;
- a call 3.x propagated into an ambiguous position (`VLT0717`): add `~` or a type — a type
  changes the Rust (a typed `let`), so the gate cannot accept it silently;
- a `?` on a bare name, if Q-D is ruled otherwise; under Q-D's recommendation the rewrite
  writes the typed binding and the gate accepts exactly the added annotation.

Batch 6 C's dry run counts each; the 327 residual `?` in the compiler are the population.
Doc 114 §12's `without_the_import_a_call_into_a_dependency_is_not_propagated` becomes a
test of the error, not of silence.

### 7.5 Diagnostics

- `VLT0118` on `?`: *"errors propagate by default: delete `?`; write `~` before the call to
  keep the value"*. On `@!voltaic::propagate`: *"propagation is the default; delete the
  attribute"*.
- **`VLT0717` (new, effect-row band):** *"this call can fail, and its value goes where
  either the `Result` or its payload would fit"*. Help: *"write `~` to keep the `Result`,
  or give the payload's type"*.
- `VLT0705` extended to the kind mismatch above.
- LSP: an inlay hint `?` after every propagating call, and every propagating call appears in
  the function's `fail` or `none` row in `voltaic sig` (AC 3).

### 7.6 Fixtures and gates

- `run/propagate_kept_value.vlt.md` — a `Result` passed to a `Result`-typed parameter and
  ascribed, not propagated (AC 2).
- `run/propagate_std.vlt.md`, `run/propagate_method_chain.vlt.md` (`.map_err`, `.ok!`),
  `run/propagate_union.vlt.md` — an unsigned function whose union gains a propagated
  error (§7.2's second change).
- `ui/propagate_ambiguous.vlt.md` (`VLT0717`), `ui/propagate_kind_mismatch.vlt.md`
  (`VLT0705`), `check/propagate_unknown_callee.vlt.md` (the mapped `E0308`).
- The six existing `run/propagate_*` fixtures keep their outputs; at refusal their attribute
  lines are deleted by the rewrite.
- `migrate4/propagate/`, `migrate4/propagate_default/`.
- AC 1, *"no `?` remains … byte-identical"*, is measured at G2, after the crossing. Since
  the ruling of 2027-01-01 (§7.8) it reads *no `?` the compiler supplies remains*.

### 7.7 Risks

- **#623 is a hard prerequisite**, which doc 138 §2.1 does not draw (§1 fact 1 here).
- **#526**: Q19 waits on #513 because propagation deletes many `Some x = f a else return
  None` shapes. That respelling is **not** in this ticket's identity-gated rewrite — `let
  Some(x) = … else { return None; }` and `?` are different Rust — so it belongs to #526's
  test-gated pass, and #526's census should be taken after this one lands.
- **#522** (`errors` into `data`, inferred unions): depends on §7.2's second change.
- **#510**: macro argument positions are ambiguous unless `typed_macro.vlt.md` knows the
  macro; once macros look like calls the line is easy to misread, so `VLT0717`'s help should
  name the macro.

### 7.8 Where a written `?` stays (owner's ruling, 2027-01-01)

The census behind #840 deleted each written `?` in `crates/*/vlt` and `examples/` alone and
rebuilt. Of 371, 31 went with byte-identical Rust, and `voltaic migrate --only
propagate_default` deletes them. The other 340 change the Rust when deleted, because the
compiler does not propagate there. The owner ruled on each shape on #513:

| Shape | Sites | Ruling |
|---|---:|---|
| a statement or tail whose value is discarded, `(p.expect t "…")?` | 195 | **Q1 (a):** a written `?` stays legal |
| the scrutinee of `is`, or a condition, `(postfix p e)? is Ok grown` | 19 | **Q2 (a):** stays legal |
| a bare name or field, `split = arrow?` | 32 | **Q4 (a):** stays legal; Q-D stands, and a fresh untyped binding copies |
| a call the compiler cannot see is fallible, `split = body.stmts.split_first!?` | 93 | **Q3 (c):** stays legal; reading fallibility from the call's type, §7.2's first change, moves to 4.x (#842) |
| other | 1 | |

So #513's first acceptance criterion reads *no `?` the compiler supplies remains in
`examples/` or the compiler's crates, and the generated Rust is byte-identical*. A `?` the
compiler supplies stays `VLT0118` (§7.5). The kept positions are recorded as an exception
in `docs/DECLINED.md` and the deferral as a row there; `docs/MIGRATION.md`'s #513 section
says the same to a migrating reader.

---

## 8. #519 — `move` is inferred

### 8.1 The 4.0 spelling (Q16)

A closure is never written `move`. The emitter writes `move` only where the closure must own
its captures.

```voltaic
adder : i32 -> impl Fn(i32) -> i32
adder n = x -> x + n                          # move |x| x + n

watch : …
  watcher = notify::recommended_watcher (event -> drop $ tx.send event)
                                              # move: the parameter is 'static
```

**GRAMMAR.md:** *`move` closures* (row 154) becomes *"inferred where the closure escapes
(#519); `x@owned` on a capture forces it"*.

### 8.2 The lowering

`move` is emitted when **both** hold:

1. **the closure escapes** the frame that owns one of its captures, by plan 96 leaf 3's escape
   analysis: it, or a value built from it (an iterator adaptor, a `Box`, a field), is
   returned, stored through a `&mut` parameter or a field of the receiver, or passed to a
   parameter whose type carries `'static` — a written bound, `Box (dyn …)` with its implied
   `'static`, or `std::thread::spawn`'s `F: Send + 'static` read from #623's signature; and
2. **some capture would otherwise be captured by reference**: a `Copy` value or a value the
   body only reads. A capture the body consumes is already captured by value without `move`
   (Rust 2021), so a closure whose every capture is consumed gets no `move`.

The emitter's own internal closures (`do .method`'s chain, `@lazy`'s `LazyCell`) keep the
`move` they write today. An `async` block that escapes is the same rule (§9).

**Unknown:** a closure passed to a callee with no signature gets no `move`; rustc's `E0373`
is mapped back with *"Voltaic could not see that `f` keeps this closure; mark a capture
`n@owned`, or import `f`'s signature"*. `x@owned` (plan 96 leaf 5) on a capture inside a
closure makes that closure `move`.

Always-`move` was the alternative (RESEARCH 2), and Q16 declined it: it changes which
captures the caller may still use, which the implicitness principle forbids.

### 8.3 Both-spellings phase

Additive with one exception, as doc 138 §3.1 foresaw. A 3.x escaping closure without `move`
that captured by reference was rustc's `E0373`; inferring `move` there changes no accepted
program. Condition 2 is what keeps the exception small: an escaping closure that compiled
without `move` because every capture was consumed stays without it. If the corpus run finds
any closure whose Rust changes, the change lands alone with a reviewed golden diff and its
own seed refresh (R8).

### 8.4 The migrator

`migrate4/move` deletes a written `move` where inference writes it; byte-identical gate.
**Manual:** a written `move` inference does not reproduce — a callee with no signature — fixed
with `@owned` on one capture. The compiler's 12 are all `thread::spawn`, a `notify` watcher
or an iterator returned from a function, which #623 and #45 type.

### 8.5 Diagnostics

- `VLT0118` on `move`: *"`move` is inferred where a closure escapes; delete it"* — on a
  closure and on `async move` alike.
- No new code; the mapped `E0373` help above.

### 8.6 Fixtures and gates

- `run/move_returned.vlt.md` and `run/move_thread.vlt.md` (AC 2), `run/move_adaptor.vlt.md`
  (an iterator chain returned from a function), `run/move_not_needed.vlt.md` (a closure
  passed to `map` and used in place: no `move` in the golden), `run/move_owned_capture.vlt.md`
  (`@owned`).
- `check/move_unknown_callee.vlt.md` (the mapped `E0373`).
- `migrate4/move/`.

### 8.7 Risks

- **#525** (arrow types): an arrow type lowers to `impl Fn` in argument position and a `fn`
  pointer elsewhere (Q21). A `fn` pointer field cannot hold a capturing closure at all, and
  `Box (dyn …)`'s implied `'static` is condition 1's third case; the names design and this
  one must agree on which lowering carries `'static`.
- **#528** (`par`): a parallel comprehension's closures run under `std::thread::scope`,
  which does not need `'static`, so condition 1 does not fire. The `par` code action must not
  add `move`.

---

## 9. #520 — `async` is inferred from the effect row

### 9.1 The 4.0 spelling

No `async` on a signature. A function whose row holds `async` is emitted `async fn`. The row
gets `async` from an await — `<-` on a future, outside a `do` block — anywhere in the body
not inside an async block, and from a colourless call made async (#152), exactly as
`infer_row.vlt.md` propagates it across the call graph today (doc 93 §10.8). `voltaic sig`
prints it: `quadruple : i32 -> i32 ! async`.

```voltaic
quadruple : i32 -> i32
quadruple n =
  once  <- double n
  twice <- double once
  twice
```

Two shapes have no await to infer from, and §6.3's Q17 left their spelling to this design
and the owner:

- **A function that must be async but awaits nothing** — a leaf an API or a class member
  promises is async (`examples/async.vlt.md`'s `double`, `noop`; `examples/colourless.vlt.md`'s
  `fetch`). Inferred, it would be sync, and every `<- double n` would fail.
- **A block as a future value** — `examples/async.vlt.md`'s `deferred` binds a block and
  awaits it later. A block that awaits, inside an async function, is otherwise an ordinary
  block evaluated where it stands; whether it is deferred changes what the program does, so
  the principle says it must be written.

The proposal (Q-B, the owner chooses under Q17): **`@async`**, a Voltaic attribute consumed
like `@lazy` (#137) and never reaching the `.vrs`:

```voltaic
@async
double : i32 -> i32
double n = n * 2                     # async fn double(n: i32) -> i32

deferred : i32
deferred =
  @async
  work =
    n <- double 7
    n + 1                            # let work = async { … };
  n <- work
  n
```

And one shape needs nothing: a block whose expected type is a written `impl Future<Output =
T>` and whose value is a `T` is an async block, because no other reading type-checks.
`owned_len s = …` under `String -> impl Future<Output = usize> + Send + 'static` emits
`async move { … }`, `move` from §8 since the future is returned.

A class member that is async with no default body takes `@async` on its signature; an
instance member is async when its class says so.

**GRAMMAR.md:** *`async fn`* (row 58) becomes *"inferred from the row (#520); `@async` when
nothing awaits"*; *`async` blocks* (row 156) becomes *"`@async` above a binding, or a block
under a written `impl Future`"*.

### 9.2 The lowering

The emitter keys `async fn` on the row's `Suspends`, not on `FnSig::is_async`
(`crates/voltaic-emit/vlt/item.vlt.md:163`, `datatype.vlt.md:500`), with `@async` adding
`Suspends` to a row that lacks it. Colourless functions keep their two copies. An async
block is emitted `async { … }` or `async move { … }`.

### 9.3 Both-spellings phase

Additive. A 3.x function with an await and no marker was rustc's *"`await` is only allowed
inside `async` functions"*; inferring it changes no accepted program. The written marker
and `async` blocks stay legal through the window; `@async` is accepted beside them.

### 9.4 The migrator

`migrate4/async` deletes the marker where the row already holds `async`; where it does not,
replaces it with `@async` above the signature; `work = async` over a block becomes `@async`
above `work =`; `= async move` under a written `impl Future` loses the words. All
byte-identical. **Manual:** none in the corpus; the compiler has no async function.

### 9.5 Diagnostics

- `VLT0118` on an `async` marker: *"`async` is inferred from what the function awaits; delete
  it, or write `@async` above the signature if it awaits nothing"*; on an `async` block:
  *"write `@async` above the binding"*.
- `VLT0160`/`VLT0161` (`@lazy` placement and shape) gain `@async` siblings, or `@async`
  shares their codes; the integrator decides (§11.4).

### 9.6 Fixtures and gates

- `run/async_inferred.vlt.md` (a chain with no marker), `run/async_attribute_leaf.vlt.md`,
  `run/async_block_deferred.vlt.md`, `run/async_block_impl_future.vlt.md`,
  `run/async_class_member.vlt.md`.
- `examples/async.vlt.md` and `examples/colourless.vlt.md` rewritten in batch 9.
- A `voltaic sig` assertion that every async function's row prints `async` (AC 2).
- `migrate4/async/`.

### 9.7 Risks

- **The `<-` meanings.** `<-` is an await, `do`'s bind and the draw arrow in a condition.
  Only the first seeds `async`; the tokens design must not change how the parser tells them
  apart.
- **#524 / #527**: `async` leaves the keyword list only when Q-B is ruled. If the owner
  prefers a contextual `async` block modifier, it stays as a contextual word like `raw`.

### 9.8 Ruling (owner, 2027-01-01)

- **`async move` stays a block modifier**, a contextual word like `raw`. Q-B's alternative
  is taken for blocks: the type-directed block of §9.1 under a written `impl Future` is not
  built, and `owned_len s = async move …` is 4.0 spelling. #520's AC 1 covers signatures
  only: no written `async` marker after a signature's `:`.
- **The written marker is refused.** `name : async T` is `VLT0118`, with help naming
  `@async` (`crates/voltaic-cli/tests/ui/retired_async_marker.vlt.md`). `voltaic lift`
  writes `@async` above a lifted `async fn` instead of the marker, so the refusal does not
  turn lifted functions into `rust` blocks.
- **A row holds `async` exactly when the function is emitted `async fn`** (AC 2): a
  function under `@async` or inferred async, and one whose `do` over `Future` is lowered
  to an `async fn`, print it; a function that only calls async functions, or returns an
  `async move` block, does not. `crates/voltaic-cli/tests/async_row.rs` asserts both
  directions.

---

## 10. #521 — `const` is inferred for pure, total bindings

### 10.1 The 4.0 spelling (Q15)

A module-scope value is written with its type and value on one line, with no `const`:

```voltaic
MAX : usize = 1024
pub LIMIT : usize = 8
SCALED : u32 = square 4

square : u32 -> u32
square n = n * n                     # const fn square — private, pure, total
```

A two-line signature and equation stays a function, with or without parameters, so
`shadowed : i32` over `shadowed = …` is still `fn shadowed() -> i32`.

A **function** is emitted `const fn` when it is **private**, its row is empty (pure: no
`io`, `mut`, `async`, `fail`/`none` from propagation, `panic`) with no `diverge` (total,
#153), and its body uses only constructs on a const-safe list: arithmetic and comparison
on primitives, literals, field reads, tuple and record construction, rows and guards,
`loop`/`break`, `while`-shaped loops, and calls to functions themselves inferred `const`.
Anything else — a trait method, an iterator, an allocation, a closure — leaves it a plain
`fn`, silently, because nothing was asked for (RESEARCH 3). `voltaic sig` and an inlay hint
show `const`. Published functions never get `const fn` (Q15), and no `#[must_use]` is
emitted (Q15).

A **module-scope value** must be `const`: Rust has no `let` there. It is `const` when its
value is const-evaluable — `const_eval.vlt.md` (#150) already lowers a
comprehension or fold in it to index loops for rustc to evaluate — and otherwise it is
`VLT0150`, which suggests `@lazy`. It is never made lazy silently: laziness changes when the
value is computed and what the first use costs. `static` is #524's (into the `rust` block).

A **published** value (`pub LIMIT : usize = 8`) is `pub const`, as 3.x wrote it. Q15 ruled
on `const fn`; a value has no non-`const` lowering that keeps 3.x's meaning, so this design
assumes Q-F's recommendation.

**GRAMMAR.md:** *`const fn`* (row 57) becomes *"inferred for a private, pure, total function
(#521)"*. *`const` and `static` items* (row 75) becomes *"`NAME : T = v` at module scope is
`const` (#521); `static` is #524's"*. `VLT0106` (*ModuleScopeBinding*), which refuses the
one-line module-scope form today, is retired as that form becomes the spelling.

### 10.2 The lowering

`const NAME: T = v;` and `const fn`. rustc's const evaluator is the check. A `const fn` that
rustc rejects (`E0015`) is a gap in the const-safe list, therefore a Lattice bug, and the
list is the thing corrected.

### 10.3 Both-spellings phase

`NAME : T = v` at module scope is `VLT0106` today, so the value spelling is additive; written
`const` stays legal through the window. The inferred `const fn` **changes generated Rust** for
every private eligible function: it lands last in batch 4, alone, with its reviewed golden
diff and its own seed refresh (doc 138 §3.4, R8). The diff contains only added `const`
(AC 2), and the review checks that no published function gained it (AC 3).

### 10.4 The migrator

`migrate4/const`: `const NAME : T = v` → `NAME : T = v`, and a `const` marker on a private
function's signature deleted where inference agrees; byte-identical. **Manual:** a `const`
marker on a published function (none in the corpus), whose Rust loses `const` under Q15: it
moves to a `rust` block, or Q-F's opt-in if the owner wants one.

### 10.5 Diagnostics

- `VLT0118` on `const`: *"`const` is inferred; write `NAME : T = v` at module scope, and
  delete the marker from a function"*.
- **`VLT0150` (new, beside `VLT0145` *ConstIneligible*):** *"a module-scope value must be
  computed at compile time, and this one calls `read_config`"*. Help: *"mark it `@lazy` to
  compute it at first use"*.

### 10.6 Fixtures and gates

- `run/const_value.vlt.md`, `run/const_fn_inferred.vlt.md` (the golden pins `const fn`),
  `run/const_fn_published.vlt.md` (a published pure function: no `const` in the golden),
  `run/const_fn_ineligible.vlt.md` (an iterator in the body: plain `fn`).
- `ui/module_value_not_const.vlt.md` (`VLT0150`).
- `examples/constants.vlt.md` rewritten in batch 9.
- `migrate4/const/`.

### 10.7 Risks

- **#528** and #521 read the same purity facts; neither may widen "pure" for the other's
  benefit.
- **#524**: `static` and `@lazy`'s `LazyLock` statics are #524's and #137's; this ticket
  only removes `const`.

### 10.8 Ruling (owner, 2027-01-01)

- **Pattern rows are const-safe.** A body of pattern rows, a `case` or an `is` over
  primitives, with literal, `_`, name, range, tuple, alternative and `@` patterns, joins the
  §10.1 list, so `examples/const_eval.vlt.md`'s `parity` is inferred `const fn` and writes
  no marker (`crates/voltaic-cli/tests/run/const_fn_pattern_rows.vlt.md`).
- **A local `const` item and an associated `const` keep the keyword.** Both are the 4.0
  spelling: unmarked, a local would be a `let`, a class's requirement a method and an
  inherent constant would have no type. #521's AC 1 covers module-scope values and
  function markers only. A constant that fills a class's constant is still written
  `SIDES Square = 4`, and two types filling the same constant in one file are two members,
  not one function of two equations.
- **The written function marker is refused.** `name : const T` is `VLT0118`
  (`crates/voltaic-cli/tests/ui/retired_const_marker.vlt.md`). A published `const fn` has
  no Voltaic spelling (Q15, Q-F without the opt-in), so `voltaic lift` lifts a `const fn`
  bare and keeps it as Rust wherever inference does not write the `const` back.

### 10.9 Ruling (owner, 2027-01-02)

- **`VLT0150` replaces `VLT0145` at module scope, and `VLT0145` is retired**, its number
  never reused (doc 138's code table; `crates/voltaic-cli/tests/code_coverage.rs` lists it
  as retired). A module-scope value whose value rustc cannot compute is `VLT0150`, with the
  `@lazy` help; the eleven `ui/const_eval_*` and `ui/const_comprehension_pattern` fixtures
  write the keyword-less value and expect it. A refusal in an associated constant's value
  is left to rustc.
- **A written module-scope `const` is refused.** `const LIMIT : u32 = 10` is `VLT0118`,
  with help naming `LIMIT : u32 = 10` and `@lazy`
  (`crates/voltaic-cli/tests/ui/retired_module_const.vlt.md`). Local and associated
  `const` items stay legal, as §10.8 ruled. `voltaic lift` writes a Rust `const` as the
  keyword-less value.

---

## 11. Across the eight

### 11.1 The rewrite order, for the turn plan's commutation table

| Order | Rewrite | Ticket | Needs Lattice | Gate |
|---|---|---|---|---|
| 1 | `shadow_rename` (field shadows, then inner shadows) | #516, #511 | resolver | alpha-identity |
| 2 | `reassign` (`:=` → `=`) | #511 | resolver | identity; `_ :=` named difference |
| 3 | `propagate` (attribute on, `?` off, `~` on) | #513 | yes | identity |
| 4 | `borrow` (delete inferred `&`) | #514 | yes | identity |
| 5 | `mut` (delete inferred `mut`) | #518 | yes | identity |
| 6 | `move` | #519 | yes | identity |
| 7 | `async` | #520 | row | identity |
| 8 | `const` | #521 | row | identity |
| at refusal | `propagate_default` (attribute off) | #513 | no | identity |

What does not commute: 1 before 2 (an unrenamed shadow would turn into an assignment); 2
before 5 (an inner `=` is the use that keeps `mut`); 4 before 5 (an inferred `&mut` is a
mutating use, and deleting the written one must not lose the `mut`). 3, 6, 7 and 8 commute
with each other and with 4.

### 11.2 Two gate shapes #505 must provide

- **Alpha-identity** (§3.4): Rust equal after applying the rewrite's rename map to locals.
  Needed by #516 and #511's rename, batch 2 A.
- **A named difference** (§5.4, §7.4): the gate accepts exactly one declared change, as it
  accepted #317's compound assignment. Needed for `_ :=` and, if Q-D is ruled as
  recommended, for a typed binding.

### 11.3 Corrections to doc 138

- §2.1: add **#623 → #513** and **#623 → #518** (§1 fact 1, §4.4).
- §1 fact 4 and §3.4: #511's meaning flips in the window, in its own PR, after the rename
  (§5.3, Q-C).
- #514 AC 2–3 and #511's rustc-reported cases are `tests/check/`, not `tests/ui/`.

*Folded into doc 138 on 2026-12-23* (§1 fact 4, §2.1, §3.1, §3.4), with doc 141 §5.7's two
points for this area: #518 treats a local named in a `rust` block as possibly mutated, and
#521 never infers `const` for an interior-mutable value. §11.1's order is merged into doc
142 §3.

### 11.4 Diagnostic numbers

*Allocated 2026-12-23 by doc 138 §3.8, which renumbered three of this section's proposals
throughout this document:* `VLT0146` → `VLT0150` (doc 141's #515 also proposed `0146`),
`VLT0712` → `VLT0717` (doc 112 §8 reserves `0712`), lint `VLT1010` → `VLT1008` (a
contiguous lint band). The numbers below are the allocated ones: `VLT0302` field shadow, `VLT0303` mixed pattern assignment, `VLT0717` ambiguous
propagation, `VLT0150` module value not const, lint `VLT1008` typo binding. Every retired
spelling is `VLT0118` with the replacement in its help. `VLT1003` is retired at refusal.

### 11.5 Migration-guide fragments

Each ticket writes its `docs/MIGRATION.md` §3.12 row as a fragment (Q27), in §3.11's
table shape: change, 3.x spelling, 4.0 spelling, rewritten by (the `migrate4/<topic>` page
and fixture names above) or **manual** and why. The manual lists in §§3.4, 4.4, 5.4, 7.4,
8.4 and 10.4 are their source.

---

## 12. Open questions (not asked by doc 138 §6)

Each has a recommendation, and the body above assumed it.

- **Q-A. Same-depth overwrite.** Under Q11 there is no way to overwrite a binding at the same
  depth; a rebinding keeps the old value alive to the end of the block, which can change
  cost (a large buffer) and behaviour (a `Drop` with effects). *Recommend:* keep the ruling,
  document `drop x` before a rebinding as the idiom, and make the 5 same-depth `:=` in the
  compiler manual (§5.4).
- **Q-B. The spelling for async without an await, and for an async block value (Q17).**
  *Recommend `@async`*, a consumed attribute like `@lazy`, above a signature or a binding,
  plus the type-directed `impl Future` case needing nothing (§9.1). Alternatives: keep
  `async` as a contextual block modifier (like `raw`) and refuse it only on signatures; or
  refuse both shapes and rewrite the examples to await something. Census: 0 in the compiler,
  5 functions and 2 blocks in `examples/`, 2 probes.
- **Q-C. When #511's meaning flips.** Doc 138 says at refusal. *Recommend:* in the window,
  in #511's PR, after the rename and with every corpus byte-identical (§5.3), because the
  crossing cannot rewrite `:=` otherwise. The alternative is a per-file
  `@!voltaic::reassign` attribute, defaulted at refusal as #513's is; it works, and costs a
  second temporary attribute.
- **Q-D. Propagating a value that is not a call** (`split = arrow?`, 23 in the compiler).
  *Recommend:* a fallible value propagates where its expected type is known to be the
  payload (a typed binding, a signed parameter, an operand), never into an untyped fresh
  binding; the rewrite writes the typed binding under a named-difference gate. The
  alternative, *manual*, leaves `Some x = v else return None` and its Rust change to each
  author.
- **Q-E. `ref mut`.** #518's RESEARCH 3. *Recommend:* keep `ref mut` written; `mut` is
  contextual after `ref` as after `&`, because it is a borrow mode, not a binding's
  mutability. Q14's list for #527 gains this position.
- **Q-F. Published `const`.** Q15 ruled `const fn` for private items only. *Recommend:* a
  published module-scope **value** stays `pub const` (it has no other lowering that keeps its
  meaning); a published **function** has no `const fn` in 4.0, and the `rust` block is the
  route if one is needed. If the owner wants an opt-in, `@const` above the signature is the
  shape, matching `@lazy` and Q-B.
- **Q-G. The escape hatches are mode ascriptions.** `x@unique` for a mutation Lattice cannot
  see (§4.2) and `x@owned` on a capture for a closure that must own it (§8.2) reuse plan 96's
  `@` modes rather than adding words. *Recommend* both, so no removed keyword has to come
  back as an escape.

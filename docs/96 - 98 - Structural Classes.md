# Plan 98 — Structural Classes

Plan ID: `classes`
Depends on: 94
Milestone: 16 — *the surface*
Status: `in-progress`

---

## 1. What this plan is

`class` becomes a requirement list. The `instance` header is deleted, the restated
member signature with it, the one-file trap with it, and `deriving template` with it.

```
class Shape
  SIDES u32
  area self -> f64
  describe self = "a shape"

SIDES Square = 4
area (s Square) = s.side * s.side
describe (s Square) = "a square"

SIDES Circle = 0
area (c Circle) = 3.0 * c.radius * c.radius
```

A type satisfies `Shape` iff it has the members `Shape` requires. A parameter pattern
`(s Square)` attaches the equation to the type; which class it satisfies is a
consequence rather than a declaration.

### 1.1 Generation 1 documented this as its own deviation

`examples/class.sdx`'s header comment:

> An instance method **restates its signature**, which doc 18 §2.5's own example does
> not. Rust's `impl` restates it too, and Voltaic has no name resolution to copy one
> from the class — AGENTS.md forbids growing any. Doc 18 §2.5 records the deviation.

So generation 1 knew the restatement was a cost, named the cause — no name resolution
— and recorded it as a deviation from its own specification rather than defending it.
Row 92 removed the cause. This row removes the deviation.

Measured: `examples/class.sdx` is 29 code lines and 247 tokens; its port is 22 lines
and 137 tokens. **1.80×**, and the restated signatures plus the two `instance` headers
are most of it.

### 1.2 The one-file trap is deleted, not documented

`AGENTS.md` records it:

> **An `instance` must be in the same file as its `class`.** `Parser` carries
> `class_heads: BTreeMap<(String, String), SignatureHead>`, filled by `record_head`
> when a `class` is parsed and read by `borrowed_head` when an instance member is
> parsed — so the parser learns a member's signature from the class declaration, and
> **each file gets a fresh `Parser`**. An instance in another file parses as a run of
> top-level declarations and fails with `RDX0101` *"expected `:` after the name"* on
> every name in the line, which looks nothing like the actual cause.

It is honestly labelled there as *"a constraint, not a defect"*, and under the old
charter that was right: the parser needed the member's shape, not its types, so it did
not cross the no-type-checker line.

With resolution in `voltaic-lattice` the constraint evaporates. An equation and the
class it satisfies may live in different files, and `class_heads` leaves the parser
(doc 88 §2). This is the clearest case in the generation of a trap that was never a
design choice — it was the absence of resolution showing through, and the plan that
found it said so.

### 1.3 Deriving templates are subsumed

Generation 1's `deriving template` is an `instance` over the reserved type `Target`,
substituted into every declaration that lists it. It exists so one file and four lines
can replace a proc-macro crate.

Structural classes do the same thing directly: an equation whose receiver pattern is a
**class constraint** rather than a concrete type applies to every type satisfying it.

```
fmt (s impl Display) f = Display::fmt (s.Field0) f
```

What the template could do and this cannot: reach `Fields` / `FieldNames` — every
field of a declaration as a `self` access and as a string literal. That is reflection
over a declaration's shape, and doc 87 §22.4 declines it, naming the venue as the
`macro` construct that is itself out of this generation.

**So this row loses a capability**, and it is a real one: a template visiting
declarations of any width is what let generation 1 write one `Display` for many types.
The honest accounting is in §6.

---

## 2. Preconditions

- Row 94 `done`. Resolution and the type engine; a receiver pattern is attached by
  type, so this row cannot exist before inference.
- `examples/class.vlt.md` renamed by row 93 and green under generation 1.

---

## 3. Concrete proof this plan targets

`examples/class.vlt.md`, ported, running with output byte-identical to generation 1's
`examples/class.stdout`. Seven printed lines: two areas, two `describe`s — one
overridden, one defaulted — a `perimeter` from an inherent member, and two associated
constants reached through the type.

The defaulted `describe` on `Circle` is the case that matters: a class default that
did not reach the type would print the wrong word rather than fail to compile, which
is why generation 1 checked this file by running it.

---

## 4. Leaves

### Leaf 1 — `class` as a requirement list

Associated constants, method signatures, and optional default equations. **The one
place in Voltaic 2 where a signature is written**, because the requirement is the
contract and there is nothing to infer it from.

### Leaf 2 — receiver patterns

`(s Square)` in a parameter position: the binder, the type, and the attachment rule.
Includes the inherent case — an equation with a receiver pattern and no class — which
is generation 1's `instance Square` with no class name.

### Leaf 3 — satisfaction

A type satisfies a class iff it has every required member with a compatible
judgement. Produces the `impl Shape for Square` block in the emitted `.vrs`. A type
that has *some* of a class's members and is used where the class is required gets a
diagnostic naming the missing ones — `VLT03xx`, resolution.

### Leaf 4 — class constraints as receiver patterns

§1.3's `(s impl Display)` form, which is what subsumes the template.

### Leaf 5 — remove `class_heads` from the parser

§1.2. The parser stops learning signatures; resolution moves to `voltaic-lattice`.
Includes a fixture proving an equation and its class in **different files** now work,
because a deleted trap with no test is a trap waiting to come back.

### Leaf 6 — supertraits

`class Debug => Tally` becomes a constraint list on the class. Unchanged in meaning
from generation 1; the spelling follows whatever row 99 settles for constraint lists,
and this leaf defers to it rather than inventing a second syntax.

---

## 5. Acceptance criteria

1. `examples/class.vlt.md` runs with output byte-identical to generation 1's `.stdout`,
   the defaulted `describe` included.
2. An equation and its class in different files work, with a fixture.
3. `class_heads` is gone from `voltaic-parser`, and `RDX0101`-on-every-name is no
   longer reachable from a cross-file instance.
4. The emitted `impl` blocks are byte-identical to generation 1's for every corpus
   program, so this row changes the source and not the output.
5. A type missing a required member produces a diagnostic naming the missing members,
   not a unification failure.
6. `deriving template` is removed from the lexer, the parser, the emitter and the
   grammar, and `examples/template.vlt` is either ported to §1.3's form or moved to
   `tests/unreachable/` with the capability loss recorded. §6 decides which.

---

## 6. Out of scope, and the capability this row loses

**Declaration reflection.** `Fields` and `FieldNames` — every field of a declaration
as an access and as a string — have no replacement in this generation. Doc 87 §22.4
declines it; the venue is a `macro` construct that is itself out of this generation.

The accounting, stated plainly rather than buried:

- generation 1's `deriving template` can write one `Display` impl for declarations of
  any width, with no proc macro and no second compilation unit;
- generation 2's class-constraint receiver pattern can write one impl for every type
  satisfying a constraint, but cannot enumerate a type's fields;
- so a template that only uses `Field0` ports directly, and a template that uses
  `Fields` or `FieldNames` **does not port**.

`examples/template.sdx` must be read before this row is approved, and if it uses
`Fields` then criterion §5.6 resolves to "moved to `tests/unreachable/`" and the loss
is recorded in `docs/GRAMMAR.md` by row 104 as a construct generation 2 cannot
express. **A capability regression that is graded is a debt; one that is quietly
dropped is a lie**, and generation 1's own habit of asserting unreachable fixtures to
*keep failing* is the mechanism for saying so.

**The `instance` header survives for `* -> *` classes only** (owner decision
2026-12-07, #31 Q2). A higher-kinded class's members take no receiver (doc 103 §2.2), so a
receiver pattern cannot attach them, and the header's leading trivia is where
`#[voltaic::lowering(..)]` is read (doc 103 §2.5). Every other `instance` is deleted by
this row; `instance Monad (Result e)` is the exception, stated here so that row 105 is
not the only document that knows it.

**`deriving template` goes with leaf 4** (owner decision 2026-12-07, #31 Q3), not before
it: its replacement is the class-constraint receiver pattern, and removing it first would
leave nothing to migrate a template to. The reflection loss above is recorded now.

Also out of scope: trait objects (`dyn`) beyond what passthrough already gives; blanket
impls with where-clauses more complex than a constraint list; specialisation, which
rustc does not have on stable.

---

## 7. Gate

Standing gate, plus `examples/class.vlt.md`'s run expectation, plus the cross-file
fixture, plus §5.4's identical-output assertion.

---

## 8. Emerald reuse

None. Emerald's trait story was nominal and single-file, and this row's whole content
is the consequence of not being either.

---

## 9. Decision log

| Decision | Why |
|---|---|
| Structural satisfaction, not a declared instance | deletes the header and the restated signature; generation 1 called the restatement its own deviation |
| Keep signatures in the `class` body | the requirement is the contract; there is nothing to infer it from |
| Receiver pattern `(s Square)` carries the attachment | one notation serves the class case and the inherent case, as generation 1's `instance` did |
| Delete `class_heads` with a cross-file fixture | a deleted trap with no test is a trap waiting to come back |
| Delete `deriving template` | subsumed, except for reflection, which is declined with a venue |
| Record the reflection loss as an unreachable fixture | a graded regression is a debt; a silent one is a lie |
| Defer the constraint-list spelling to row 99 | two syntaxes for one idea is what generation 1 did with application order |
| Keep `instance` for `* -> *` classes only (2026-12-07, #31 Q2) | a higher-kinded member takes no receiver, so no receiver pattern can attach it (doc 103 §2.5) |
| Remove `deriving template` with leaf 4 (2026-12-07, #31 Q3) | its replacement is leaf 4's form; removing it first leaves templates nowhere to go |
| The missing-member diagnostic is leaf 2's, with a code from row 101's bands (2026-12-07, #31 Q4) | while the header exists rustc's E0046 already says it; the diagnostic earns its place when the header is gone |
| Build leaves 2 and 4 in generation 2 (2026-12-07, #31 Q1 superseded) | a g2 seed refresh from the g2 tree is legal (#32 Q1 = #36 Q1), so additive surface no longer waits for a generation 3 |
| A receiver equation attaches to the latest class declared **above** it that requires its name | the order `settle_members` lends a signature in; a class below lends nothing, so attaching to it would emit an impl with unsigned members |

---

## 10. Result

In progress. Leaf 3 shipped 2026-11-14, and it closed a limitation two rows back.
171 tests in the crate. Clippy clean; gate green at 28 tasks.

### 10.1 The declaration environment is the thing three rows were waiting on

`declarations.vlt` collects, from one program: every `data`'s fields as members of
their type (records by name, tuples by index), every `class`'s methods and associated
constants as *requirements*, and every `instance` member as a member of its target.

That one structure unblocks three separately-recorded deferrals:

- **Plan 94 §10.9's `Obligation::Member`.** It was deferred rather than guessed
  because a field access needs to know a type's fields. With declarations in hand it
  resolves, and `tests/solve.rs`'s limitation test is the one that had to change. The
  deferral survives for the *absent*-environment case, which is the right default: a
  missing declaration is not a licence to invent a type.
- **Plan 96 §10.4's `Copy` question.** Not closed, but now reachable: the environment
  is where a type's derive list lives, so "was the author's by-value choice free or
  forced" becomes answerable rather than unanswerable.
- **This row's leaf 3.** `satisfies` is literally "has every member the class
  requires", which is doc 87 §3.2's whole claim: no `instance` header is needed to say
  so.

### 10.2 Satisfaction of an unknown class is false, not vacuously true

An empty requirement list would make every type satisfy every class nobody declared,
because "for all zero requirements, the type has it" is true. That would let a
constraint on a *misspelled* class name pass silently, which is the worst possible
failure for a structural system — the whole point is that the check is on the members
rather than on a name, so a wrong name must not become a wrong pass.

`satisfies` returns false when the class has no requirements, and the test says why.

### 10.3 An instance member's receiver has a known type, and binding it cascades

Before this row an instance member's receiver was an unconstrained hole:

```
area : ?0 -> f64 @ self shared
```

The instance's target *is* the receiver's type, so binding it gives

```
area : Square -> f64 @ self shared
pos  : Cursor -> usize @ self shared
peek : Cursor -> Option<char> ! none @ self shared
```

and — this is the cascade — a field access through the receiver can only resolve once
the receiver has a constructor name for `owner_of` to look up. Without the binding,
`self.side` stays a hole no matter how complete the declaration environment is. The
two changes are one change.

A `class` declaration's own requirement signatures correctly keep their hole: there
`Self` has no concrete type, and `area : ?0 -> f64` is the honest answer.

### 10.4 Leaves outstanding

| Leaf | Status |
|---|---|
| 1 — `class` as a requirement list | `done`, as far as *reading* one goes; the surface is row 99's |
| 2 — receiver patterns | **in progress** — methods (§10.9), `VLT0310` (§10.10), across files (§10.11), constants, associated types and receivers with lifetimes or type variables (§10.12), members with no receiver as `Type::name args = …` (§10.14, Q10); what remains is the corpus migration that deletes the header for ordinary classes and inherent blocks |
| 3 — satisfaction | `done` 2026-12-07: the predicate's caller is leaf 2's `VLT0310`, which closes §5.5 for a receiver-attached implementation (§10.10) |
| 4 — class constraints as receiver patterns | `done` 2026-12-07 (§10.12): `(s impl Display)` is the blanket `impl<S: Display> K for S` (#31 Q9); `deriving template` deleted with it (§10.13) |
| 5 — remove `class_heads` from the parser | `done` 2026-12-07: same-file half #187 (§10.8); cross-file half #33 (doc 98 §10.16) for the header and #31 for receiver patterns (§10.11) |
| 6 — supertraits | `done` in meaning — `class Debug => Tally` (`examples/receiver.vlt.md`), via `class_supers`; §10.6 |

§6's open question is **answered** by the tree, §10.7: `examples/template.vlt` uses
both `FieldNames` and `Fields`, so criterion §5.6 resolves to "moved to
`tests/unreachable/`" when `deriving template` is removed.

As with rows 95 and 96: what shipped is the part that does not need the new surface,
measured against generation 1's own source while that source still states the answers.

### 10.5 The one-file trap no longer fails to parse, and what is left of it

§1.2 quotes AGENTS.md: an instance in another file than its class *"parses as a run
of top-level declarations and fails with `VLT0101`"*. Measured at #185 (2026-12-06),
that is no longer true of either compiler. An `instance Shape Square` with no `class
Shape` in the file parses with no error under the tree's parser and under
`seed/voltaic-g2.wasm`, and both emit `impl Shape for Square` with `area(&self) -> f64`
inferred from the body. `crates/voltaic-parser/tests/cross_file_instance.rs` pins it,
with the same instance beside its class as the control.

The reason is doc 97 §10.44. `borrowed_head` still finds nothing for a class in
another file, but a member it finds nothing for now falls through to
`unsigned_equations` instead of raising, so the member comes out unsigned and Lattice
infers it. `class_heads` is still there, so the trap is not deleted — it changed shape:

- a member whose body reaches no type (`scaled self k = …`, a constructor-only
  `next Red = Green`) fails with `VLT0128` *"cannot infer a signature"*, where the class
  would have supplied one;
- a member whose inferred signature differs from the class's is rustc's refusal, not
  Voltaic's: `describe self = "a square"` infers `-> &str`, a class's `-> &'static str`
  is then *"`impl` item signature doesn't match `trait` item signature"*.

Criterion §5.2 and §5.3 therefore stand: a cross-file equation does not *work* until
the member's signature comes from the class's requirement, which for a class in another
file means the requirement is published in its `.vlt.sig`. AGENTS.md's gotcha now says
this.

### 10.6 Leaf 3 is a predicate with no caller, and leaf 6 is done in meaning

Leaf 3's §10.4 row said `done`, which overstated it. `Declarations::satisfies`
(`crates/voltaic-lattice/vlt/declarations.vlt.md`) is tested in
`crates/voltaic-lattice/tests/declarations.rs` and called nowhere else: `impl Shape for
Square` still comes from the `instance` header, and no diagnostic for a missing member
exists, so criterion §5.5 is unmet.

Leaf 6 was recorded as deferred to row 99's constraint-list spelling. The meaning
shipped anyway: `class Debug => Tally` in `examples/receiver.vlt.md` parses through
`class_supers` and emits a supertrait bound. Only the spelling is row 99's.

### 10.7 §6's answer: `examples/template.vlt` does not port

§6 asked whether the template example uses `Fields` or `FieldNames` (it names
`examples/template.sdx`, generation 1's extension). It uses both, in one equation:
`labelled self = zip_pairs (&[FieldNames]) (&[Fields])`. So the template does not port
to a class-constraint receiver pattern, and when `deriving template` is removed the
example moves to `tests/unreachable/`, with the declaration-reflection loss graded in
`docs/GRAMMAR.md` as §6 says.

### 10.8 Leaf 5, same file: the member's signature comes from the requirement, not the parser

Done at #187 (2026-12-06). `class_heads`, `record_head` and `borrowed_head` are gone
from `voltaic-parser`, and `MethodContext` lost the `recording` and `implementing`
fields that drove them. What replaced them, end to end:

- **The class keeps its heads.** `SignatureHead` moved from the parser into
  `voltaic-ast`, and `ClassDecl` gained `heads`: each signed member's head *as written*
  — the spine, bounds, `given`, `where` text and flags — before the class's own
  generalising, receiver and type-variable passes rewrite its `Signature`. The raw head
  is what the instance needs; the class's processed signature cannot be turned back
  into it (a bound on a class parameter is dropped from it, for one).
- **`Requirement` carries it.** `voltaic_lattice::Requirement` gained
  `head: Option<SignatureHead>` (`None` for an associated constant), built by
  `Requirement::of_class`, which `collect` now uses.
- **The driver lends it.** `voltaic_driver::settle_members` walks the program in source
  order, inline modules included, and signs every unsigned method of an `instance
  Class …` from the latest requirement of that class read *before* the instance — the
  order rule `class_heads` had, kept because changing it would change output.
  `analyse_at` runs it first, so every emitting path has it; `voltaic sig` and
  `voltaic lean`, which read a parsed program without analysing it, call it too.
- **The parser still knows how a head becomes a signature.**
  `voltaic_parser::sign_member` repeats `equations`' steps on the unsigned member:
  the head's types onto the parameters, the return type, `given` and `where`,
  `generalise` with the instance's reserved variable, the flags and ABI, `receiver`,
  the instance-variable substitution, and the first equation's leading trivia, which
  the signed path attached and the unsigned one does not. Two inversions make it exact:
  parameter names `__vlt_aN` are put back to their pre-`receiver` positions before
  `receiver` runs again, and the receiver's `self` gets the head's `&self` back.

**Identity.** `voltaic-seed`'s `across_the_turn` passes: the g2 seed, which still has
`class_heads`, and the tree agree byte for byte on all fourteen crates and every
example. It is a live check of this path and not a vacuous one: with `sign_member`
short-circuited, both of its tests fail — `crates/voltaic-fmt/vlt/format.vlt.md`'s
`render` and the turn corpus's `unsafe_class.vlt` `width` go unsigned and raise
`VLT0128`. `crates/voltaic-driver/tests/settle_members.rs` pins the rule (a requirement
carries its head; settling signs the member and makes `&self` the receiver; a class in
another file or after the instance lends nothing; settling twice is a no-op), and
`cross_file_instance.rs`'s same-file control now asserts the parser leaves the member
unsigned and the class keeps the head.

**What changed in behaviour, deliberately not much.** Two checks the borrowed path ran
at parse time no longer run for a lent signature: the arity check (an instance equation
binding a different number of parameters from the class's spine) and the
single-equation attribute check. An arity mismatch now leaves the member unsigned for
Lattice to infer, and rustc's `impl` signature check is what refuses it. No ui
expectation covered either case.

**What is still outstanding for leaf 5:** the cross-file half — §5.2's fixture, and
requirements published in `.vlt.sig` so `settle_members` can read a class from another
file (#31 question 5, #33). `resolve::upstream` is where that lands; `Requirement` now
has the field to carry it.

### 10.9 Leaf 2, first part: a receiver pattern attaches a method's equation

Done at #31 (2026-12-07), after the owner's decisions on the ticket: Q1's "defer to
generation 3" was superseded once a g2 seed refresh from the g2 tree became legal (#32
Q1 = #36 Q1), so receiver patterns are generation 2 surface. This part adds the surface
and the attachment and nothing else; the seed is unchanged because no compiler source
uses it yet.

```
class Shape
  area : &self -> f64
  describe : &self -> &'static str
  describe self = "a shape"

area (s Square) = s.side * s.side
describe (s Square) = "a square"
export perimeter (s Square) = 4.0 * s.side
```

- **The parser** reads `(s Square)` in a parameter position as `Pattern::Receiver
  { binder, ty, span }` — a lowercase name (or `self`) followed by a capitalised type in
  parentheses, which no pattern could mean before, so nothing that parsed changes reading.
- **The driver's `attach`** (`crates/voltaic-driver/vlt/attach.vlt.md`), which
  `settle_members` now runs first, turns each top-level equation carrying one into a
  member of an `instance` block: the receiver slot becomes `self`, the binder is renamed
  to `self` everywhere it is not shadowed (the scopes come from the same `bound_in_fn`
  walk `specialise` uses), and the parser's own `receiver` pass (exported as
  `voltaic_parser::as_method`) makes the signature a method's. A name that a class
  declared **above** the equation requires goes to that class's block, the latest such
  class if two do; any other name goes to the inherent block. Equations for the same
  class and type share one block, placed where the first of them was.
- **Nothing downstream changes**: Lattice, `settle_members`' lending, the emitter and
  rustc see the program the `instance` header would have produced.
  `crates/voltaic-driver/tests/attach.rs` holds that byte for byte —
  `tests/attach/receivers.vlt` and `tests/attach/instances.vlt` transpile to the same
  Rust — and pins the grouping, the above-only rule and the two-class tie.
  `crates/voltaic-cli/tests/run/receiver_patterns.vlt.md` runs it.

**Deliberately not yet**, each a later part of this leaf or of the migration that deletes
the header for ordinary classes:

- associated constants (`SIDES Square = 4`) and associated types — both need a
  declaration form with no parameter to carry the receiver;
- an applied, generic or borrowed receiver type (`(v Vec<u8>)`, `(p Parser<'a>)`) — the
  parser refuses it with `VLT0104`, naming the `instance` block as the way to write it
  (`tests/ui/receiver_applied_type.vlt`);
- a trait the file cannot read the requirements of — `Display`, `Drop`, `From` and every
  other foreign trait — has no requirement list to attach by, so `fmt (s Square) f` is an
  inherent method today. 32 of the corpus's `instance` headers name such a trait. Whether
  those keep a header is a decision the plan did not take, and it is put to the owner
  rather than guessed (#31 Q6–Q9).

### 10.10 The missing-member diagnostic is `VLT0310`, and leaf 3's predicate has its caller

Done at #31 (2026-12-07), owner decision Q4: the diagnostic is leaf 2's, with a code from
row 101's bands, which #231 admitted. It is `VLT0310`, in `03xx`, name resolution.

When `attach` puts a receiver equation into a class's block, the driver then asks
`Declarations::missing` which of the class's requirements the type lacks, and refuses the
program with the list: *"`Square` is missing `scaled`, which `Shape` requires"*
(`crates/voltaic-cli/tests/ui/missing_member.vlt.md`). A block written with an `instance`
header is not checked: rustc's E0046 already names the same members there, and Q4 is
explicit that the diagnostic earns its place only where the header is gone.

That makes `missing` the predicate's caller, and it needed two corrections to be one:

- **A requirement with a default is not missing.** `Requirement` gained `defaulted` — a
  method with a default equation, a constant with a value — and `satisfies` is now
  *the class requires something, and nothing without a default is missing*. Before this,
  a class's default method counted against every type that did not restate it.
- **An associated constant is a member.** `collect` recorded an instance's methods and not
  its constants, so `instance Shape Square` with `const SIDES : u32 = 4` still lacked
  `SIDES`. It is recorded now as `MemberKind::Constant`, which the sidecar does not
  publish (a constant is not reached through `.`).

`crates/voltaic-lattice/tests/declarations.rs`'s `a_defaulted_requirement_is_never_missing`
pins both.

### 10.11 Leaf 5, across files: done, for the header and for receiver patterns

Doc 98 §10.16 (#33, from #31 Q5) published a class's requirements in its `.vlt.sig` and
made `settle_members_at` sign an instance member in another file or crate from them. That
is §5.2 for the `instance` header. #31 (2026-12-07) extends it to receiver patterns:
`settle` reads the published requirements **before** `attach` runs, so an equation whose
name a published class requires attaches to that class. A class declared in the file
still wins over a published one of the same name, because it is read later.

`crates/voltaic-cli/tests/cross_file_class.rs` holds both:
`a_receiver_equation_attaches_to_a_class_in_another_file` (`hexagon.vlt`'s `area (h
Hexagon)` becomes `impl Shape for Hexagon`, with `describe` typed `&'static str` from the
class), and its negative, `without_the_sidecar_a_receiver_equation_is_inherent`.

So criteria §5.2 and §5.3 are met and leaf 5 is `done`. Two limits are recorded rather
than hidden:

- a published requirement does not say whether the class gives it a default, so it is read
  as defaulted and `VLT0310` does not fire for a class in another file; rustc's E0046 still
  does;
- a published class's parameters are not in the sidecar either, so a receiver equation can
  attach to a class like `Convert t` from another file. A class declared in the same file
  is never attached to when it has parameters.

### 10.12 Constants, associated types, applied receivers and leaf 4

Done at #31 (2026-12-07), from the owner's decisions Q7–Q9:

- **A class's constant**: `SIDES Square = 4`. An equation whose name is all capitals, with
  one capitalised pattern and a one-expression body, is the constant `SIDES` of `Square`
  when a class above it requires that constant. The constant's type comes from the
  requirement (`const SIDES : u32`). With no such class it stays the function it always
  parsed as.
- **An associated type**: `type Item Square = f64`, and with parameters `type Pair<T>
  Square = (T, T)`. `TypeAlias` gained `generics` and `owner`. A generic alias with no owner
  is refused, because Rust has no free generic type alias of that shape.
- **An inherent constant**: `export const CORNERS Square : u32 = 4`, keeping its `export`,
  attributes and doc comment. `ConstDecl` gained `owner`.
- **Lifetimes and type variables on the receiver** (Q8): `(r Reader<'a>)`, `(w Wrapper<t>)`.
  Voltaic's type variables are lowercase, as everywhere else, so the owner's `Wrapper<T>`
  is spelled `Wrapper<t>`; an uppercase argument is a concrete type. A type argument that
  is itself a type expression (`Box<dyn Shape>`) is still `VLT0104`. A receiver's borrow
  is inferred, so a `&` type is not a receiver either.
- **Leaf 4, a class constraint as the receiver** (Q9): `describe (s impl Display) = …`
  attaches to the class requiring `describe` as `impl<S: Display> Describe for S`. The type
  parameter is the binder, capitalised (`s` gives `S`), which is the owner's own spelling
  and keeps rustc's `non_camel_case_types` lint quiet; a `__vlt_` name would trip it. It is
  the same impl `instance given <T: Display> Describe T` writes
  (`crates/voltaic-cli/tests/run/receiver_blanket.vlt.md`). A blanket block is not checked by
  `VLT0310`; rustc's E0046 reports a missing member there.

`crates/voltaic-driver/tests/attach.rs`'s `constants_types_and_lifetimes_emit_what_the_headers_emit`
holds `members_receivers.vlt` and `members_instances.vlt` byte-identical.

Bounds on an applied receiver (Q8's "bounds via `given`") have no form in this part: the
corpus has one constrained instance, `instance given <T: Display> Describe T`, and it is
exactly leaf 4's blanket form. A receiver bound like `(w Wrapper<t>)` with `T: Show` waits
for a use.

### 10.13 `deriving template` is deleted, and criterion §5.6 is met

Done at #31 (2026-12-07), owner decision Q9: `deriving template` goes, **accepting** the
loss of per-type forwarding, which §6 had not counted.

§6 named one loss, reflection (`Fields`, `FieldNames`). Building leaf 4 found a second.
A class-constraint receiver writes **one** blanket impl, the same for every type
satisfying the constraint. A template written against `Field0` (`Forward`'s `Display`
through the first field) or against the type itself (`Zeroed`'s `Target $ Default::default
()`) stamps a **different** impl onto each declaration that names it. That is substitution
over a declaration's shape, the same thing reflection is, so nothing in generation 2
replaces it. Doc 87 §3.4's example, `fmt (s impl Display) f = Display::fmt (s.Field0) f`,
mixes the two and cannot be lowered: a blanket `Display` for every `T` overlaps every other
`Display` impl and is E0210. The owner took the deletion with that loss stated, and
`docs/DECLINED.md` records it.

What went:

- the AST's `Item::DeriveTemplate` and `DeriveTemplate`; the parser's `derive_template`;
  the emitter's `TemplateTable`, its `thread_local!` and the textual substitution; the
  formatter's and the LSP's arms; `VLT0122` (`DeriveTemplateShape`), whose only trigger was
  the construct;
- `template` from `grammar.js`, every highlighter and `COLOURED_BUT_NOT_A_KEYWORD`;
- `examples/template.vlt`, its golden and its `.stdout`. The example is now
  `tests/unreachable/template.vlt.md`, asserted to keep failing, as §6 said it would be.

An item-position `deriving` is `VLT0118` now, the retired-spelling code, and the
diagnostic names both replacements (`crates/voltaic-cli/tests/ui/deriving_template_retired.vlt.md`).
`docs/GRAMMAR.md` regrades the row `UNREACHABLE` and adds *Receiver patterns*, which no row
graded until now.

### 10.14 Members with no receiver: `Type::name args = …`

Done at #31 (2026-12-07), owner decision Q10. A member that takes no `self` — a
constructor, an associated function — is defined the way it is called:

```
Sidecar::new : Self
Sidecar::new = Sidecar { … }

Requirement::of_class c = …
```

`FnDecl` gained `owner`. The parser reads a capitalised name, `::` and a name at item
position as the owner and the member's name, and every equation of the member repeats both.
A zero-parameter equation is legal there, because it is an associated function and not a
module-scope binding. `attach` places it in a block by the same rule as a receiver
equation: the class declared above it that requires the name, or the type's inherent impl.

When a member with no receiver comes first and a receiver with lifetimes or variables comes
later (`Reader::over` then `rest (r Reader<'a>)`), the two meet in one block, and the block
takes the applied target. A type variable the impl now binds is dropped from the member's own
generics, which is what the header's `instance (Reader 'a)` did through its reserved
variables. `crates/voltaic-driver/tests/attach.rs` holds both forms byte-identical.

### 10.15 The header is deleted: the corpus migration and `VLT0118`

Done at #31 (2026-12-07), in two pull requests (#272 the rewriter, #279 the refusal and
the corpus) so the corpus-wide edit could be re-run rather than hand-merged while #32
deleted keywords across the same files. No seed refresh of its own was needed: the blob
#274 committed was built after #272 merged, so it already reads the split.

**The rewriter** (`voltaic migrate --headers`, `voltaic_driver::unheader`) decides each
block by the rule `attach` applies when it reads the result back: the class must be one
attach knows (declared above in the file, or published in a sidecar), every member must
attach to that class, or to none for an inherent block, and a target with type arguments
needs a member taking `self` to carry them. A member with `self` becomes
`name (self T) … = …` with its signature kept; one without becomes `T::name … = …`;
`const X : t` becomes `const X T : t` and `type I = t` becomes `type I T = t`. Only the
block's text is replaced, so every other byte of a file is kept. The gate is migrate's
byte-identical Rust, with two differences reported for review rather than refused: a
comment above the header now sits inside the `impl`, and two headers for one type become
one `impl` (`voltaic-ast/vlt/pattern.vlt`, `voltaic-lattice/vlt/sidecar.vlt`).

**What keeps its header**, because nothing else says what it says: a foreign trait
(`Display`, `Drop`, `Iterator`, `ServerHandler`, …), a `* -> *` class (`Monad`, §6's
Q2), a multi-parameter class (`Convert f64 Meters`), `unsafe instance`, a constrained or
`given` instance (`instance given <T: Display> Describe T`), a block over a type
variable, and a block carrying an attribute (`#[cfg(test)]`, `#[tool_router]`), which
has no other place to go. `examples/local.vlt.md`'s instance inside a function body is not
an item the rewriter reaches.

**Two fixes the rewrite needed.** Adjacent equations of one name parse as one group, so
`render … (self Item)` directly above `render … (self Stmt)` became one two-clause
function in the first impl; `attach` now splits a group where the receiver type changes,
each part with its own parameter names. And a receiver may name a primitive type,
`(self u8)`, which `examples/class.vlt.md`-style fixtures over `u8` needed.

**The refusal.** A header the rewriter would remove is `VLT0118`, the retired-spelling
code, pointing at `instance` and naming the rewrite. `migrate`'s own gate still compiles
a header-form original, so it can compare the two.

**Measured.** Of the 223 files with an `instance` line, the rewriter ran over 187: 96 were
rewritten, all fourteen crates' among them; 89 keep every header for the reasons above; 2 do not parse
(`deriving template` fixtures). Header-form fixtures stay where a test compares the
receiver form against them (`tests/attach/*instances.vlt`, `tests/migrate/headers.vlt`)
or reads the parsed program without settling it (`voltaic-lattice/tests/`,
`voltaic-lean/tests/`, `settle_members/`, `cross_file_instance/`), since the header
still parses and only the driver refuses it. Lattice's `cursor.vlt` answer key moved to
`crates/voltaic-driver/tests/cursor_modes.rs`, which settles first. The goldens changed
only in comment placement (`tests/golden/class.vrs`) and diagnostic line numbers.

**What a user loses**: nothing a header could say for an ordinary class. A comment
written above an `instance` line now documents the first member, which is where it sits.

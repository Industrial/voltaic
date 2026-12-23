# Plan 105 — Specialised Classes

Plan ID: `specialised-classes`
Depends on: 94, 98, 104
Milestone: 18 — *specialised classes*
Status: milestone 1 `done` 2026-12-01, released as 0.4.0 (§10); milestone 2 not
started. Approved by the owner 2026-11-30, all waves; this document was wave 0. Ticket: Industrial/voltaic#22. Execution plan:
`.maestro/missions/hkt-specialised-classes.plan.md`.

---

## 1. What this plan is, and why it is legal in generation 2

`class Monad m` over a type constructor, **specialised away before emission**. A
function generic over `m` is a *template*: it is never emitted. Each constructor it is
used at — `Option`, `Result e`, a user's `Parser` — gets one monomorphic Rust function,
`__vlt_<fn>_<ctor>`, and each instance says by attribute how its bind is written in Rust:
as `?` statements, or as a `.method(move |x| …)` closure chain. One plain `do` block
spends the word plan 55 §9 decision 4 kept reserved for exactly this.

```
class Monad m
  pure : a -> m<a>
  bind : m<a> -> (a -> m<b>) -> m<b>

#[voltaic::lowering(statement)]
instance Monad Option
  pure a = Some a
  bind m f = f m?

both : Monad m => m<a> -> m<b> -> m<(a, b)>
both ma mb = do
  a <- ma
  b <- mb
  pure (a, b)
```

At `Option`, `both` becomes `fn __vlt_both_option<A, B>(ma: Option<A>, mb: Option<B>) ->
Option<(A, B)> { let a = ma?; let b = mb?; Some((a, b)) }` — the function a Rust author
would have written by hand. No trait named `Monad`, no GAT, no `dyn` and no class
parameter reaches the `.vrs`.

This is milestone 1 of the ticket. §6 lists milestone 2, which is named and not leafed.

### 1.1 The generation-2 freeze is on what the seed must parse, and this adds nothing to it

Doc 97 wave 9 (`docs/97 - 99 - The Surface Contraction.md:281-310`) records that after
row 103's migration **no addition the seed cannot parse is legal**: the version-skew rule
in `AGENTS.md` demands a seed refresh in the same commit, and a refresh built from a
generation-2 tree is `built by: g2`, which `blob.rs` refuses and doc 100 §1.2 forbids.
Row 104's register entry (`docs/89 - Voltaic 2 Plan of Plans.md:235`) carries the same
conclusion for its three gap rows. Read quickly, that
forbids this plan outright. Read exactly, it does not, and the difference is the whole
staging argument.

What the seed must parse is fixed by what the seed is *asked* to compile.
`crates/voltaic-seed/tests/across_the_turn.rs` asks it two things:

- `the_g2_blob_and_the_tree_agree_on_every_ported_crate` (`:166`) — every crate listed in
  `seed/GENERATION`, i.e. `crates/*/vlt/`;
- `the_g2_blob_and_the_tree_agree_on_the_examples` (`:215`) — every `examples/*.vlt`, read
  off the directory at `:222`.

Doc 97's `as` cast broke the second and nothing else, which is the measurement the freeze
rests on. The freeze is therefore a freeze on **the tree and the example corpus**, and
this plan touches neither with new syntax:

| Where the new surface appears | Read by a seed test? |
|---|---|
| `crates/voltaic-cli/tests/ui/` and `tests/run/` | no — `voltaic-cli`'s `ui.rs` and `run.rs` run the *tree's* compiler |
| Lattice, parser, driver and emit fixture directories under `crates/*/tests/` | no — integration tests of the tree's crates |
| `benchmarks/pairs/` | no — read by `crates/voltaic-bench/tests/zero_cost.rs`; nothing under `crates/voltaic-seed/tests/` names `benchmarks` (checked 2026-11-30; `leaf-bench-pair` re-checks before it writes) |
| `examples/`, `tests/golden/`, `crates/*/vlt/` | **never** in this plan |

The compiler's own `.vlt` is edited — `voltaic-ast/vlt/expr.vlt` gains a variant — but in
generation-2 syntax only, so the blob still reads every file it is given. And the tree's
output on every input the seed gate compares must stay **byte-identical** to the blob's,
which is why every code leaf in §7 carries `cargo nextest run -p voltaic-seed` as its
seed invariant.

The cost is stated rather than hidden: a feature that may not appear in `examples/` has
no golden and no place in the tour. That is the generation-3 promotion in §6.2, and it is
the same deferral row 104 recorded for its gap rows — except that here the capability
ships now and only its *showcase* waits.

### 1.2 Why this is not the `with M` venue, and what it answers instead

Doc 93 §6 and doc 86 §5.6 name the venue for general monadic comprehension as a `with M`
block modifier, deferred because *"shipping an effect row and a user-monad construct in the
same generation would mean two answers to one question on day one"*. This plan is the
reopening, by a different route, and the two-answers objection is answered by scope: the
effect row stays the closed answer for its seven effects, and classes answer the user's own
types. The amendments to docs 86, 93, 80-86, `DECLINED.md` and the register are wave 0's
other leaf, `leaf-charter-amendments`; this document is what they cite.

---

## 2. The admitted fragment, and what it refuses

### 2.1 Kinds are arity, and only `* -> *` is admitted

Lattice's `Ty` is `Hole | Con { name, args } | Nil`
(`crates/voltaic-lattice/vlt/ty.vlt.md:23-30`), and constructors unify by same name and same
arity (`unify.vlt:57-65`). This plan adds one variant:

```
Apply { head Variable, args Vec<Ty> }
```

`head` is always a **variable**. A concrete constructor is already a `Con`, so `Apply`
exists only for `m<x>` where `m` is a class parameter. A constructor *value* is a
`Con { name, rest }` read as `λx. name<x, rest…>`.

**The applied argument fills the first Rust type argument.** `Option<T>`, `Result<T, E>`
and `Vec<T>` all carry their element first, so `instance Monad (Result e)` means
`m x = Result<x, e>`. Unifying `Apply { m, [x] }` with `Con { n, [b0, b1, …] }` binds
`m ↦ Con { n, [b1, …] }` and `x ~ b0`. That is deterministic, first-order, and complete
for every specialisation: no higher-order unification is ever attempted.

The alternative was an explicit hole, `instance Monad (Result _ e)`, which needs
`TypeApp.args` to admit `_` — an AST change for a convention every standard container
already satisfies. The owner chose the first-argument convention on 2026-11-30. A type
whose element is not its first argument is not an instance in milestone 1; it is written
with a newtype that puts it first.

### 2.2 What makes a class higher-kinded is syntactic

A class is higher-kinded iff it has **exactly one parameter**, that parameter appears
**applied** (`m<…>`) in a member signature, and **no member takes a receiver**. The test
reads the declaration and nothing else.

That is what keeps every existing class meaning what it meant. A class parameter in
generation 2 is a trait parameter and the implementing type is `Self`
(`examples/receiver.vlt.md:68-86`, `class Scale t` becoming `impl Scale<f64> for Meters`); no
existing class applies its parameter, so none can become higher-kinded by accident.
`class Scale t` is a fixture of `leaf-kinds` precisely to assert that it does not.

### 2.3 Templates need a written signature

A template is a function whose written signature carries a bound naming a higher-kinded
class:

```
both : Monad m => m<a> -> m<b> -> m<(a, b)>
```

Inferring higher-kinded generality for a signatureless function is out of scope: it is the
one place this design would have to *choose* a generalisation rather than compute one. A
signatureless function that uses a plain `do` is not a template; it gets a monomorphic
instance from its context (§5).

Lattice's globals stay monomorphic. `Scheme` and `instantiate` exist in
`crates/voltaic-lattice/vlt/scheme.vlt.md:49-64` and have never been called — `lib.vlt` only
re-exports them — and `lookup` returns the stored type unchanged
(`generate.vlt:442-447`). This plan instantiates **only template schemes and higher-kinded
class members**; every other global keeps `written_globals`' path (`generate.vlt:138-144`).
That narrowness is what keeps every existing `.vlt.sig` sidecar and every existing
`Outcome` identical.

### 2.4 Each excluded shape, and its code

| Shape | Code | Why it is refused |
|---|---|---|
| A class parameter applied in a class with two parameters, or with a receiver member | `VLT0129 KindShape` | §2.2's test failed; the class is not higher-kinded and cannot apply its parameter |
| `m<a, b>` — a constructor applied to two arguments | `VLT0129` | only `* -> *` is admitted (§2.1) |
| `m` used bare, or as a field type in a `data` | `VLT0129` | a constructor of kind `* -> *` is not a type, and Rust has nowhere to put one |
| An instance argument with the same name as a template type variable | `VLT0129` | milestone 1 does not alpha-rename silently (§3.3) |
| No instance resolvable for a plain `do` | `VLT0130 InstanceUnresolved` | §5 |
| A template named outside call position (passed as a value) | `VLT0130` | the only reachable form of higher rank; it needs a `forall` Voltaic does not have |
| A higher-kinded instance with no `voltaic::lowering` attribute, an unknown form, or a `bind`/`pure` body outside §4's shapes | `VLT0131 LoweringShape` | §4 |
| A worklist pair whose constructor is not ground, or more than 64 pairs from one root | `VLT0132 SpecialisationDiverges` | polymorphic recursion over `m` has no finite specialisation |
| A `parameter` instance's value anywhere but a `do` row, a tail or a call given the state (§6.3, after 0.4.0) | `VLT0133 ParameterPosition` | the value is a function of a state that is in scope only there |
| Under `closure, repeated`, a row whose source is a name bound outside the closure that runs it (§6.4, after 0.4.0) | `VLT0134 ContinuationCapture` | the closure runs once per element and would move the name out each time |
| Under `closure, static`, a name whose written type is a non-`'static` reference used after the first row (§6.5) | `VLT0134` | the continuation must be `'static` |
| A template call at a `closure, static` instance (§6.5) | `VLT0131` | its copy would need bounds nothing writes |
| An import of a template that names an unpublished item of its home file (§6.6, after 0.4.0) | `VLT0135 TemplateEscape` | its copy in the caller would resolve that name differently |

The four codes continue the error band after `VLT0128 SignatureNotInferred`
(`crates/voltaic-diag/vlt/code.vlt.md:55,91`); lints live in the 1000s
(`LatticeConflict = 1004`, `:95`). Each is added by the leaf that first raises it, with its
`tests/ui` case in the same commit, because `crates/voltaic-cli/tests/code_coverage.rs`
fails on a code no `.stderr` contains and its `NOT_YET_REACHABLE` list (`:26`) is empty and
should stay so.

`VLT0130` is deliberately the sibling of `VLT0128`: both say Voltaic cannot compute what
to write, and both refuse rather than guess.

### 2.5 The instance header is load-bearing here, and row 98 plans to delete it

A higher-kinded instance is declared with an `instance` header whose target is a
parenthesised application — `instance Monad (Result e)` — and the header's leading trivia
is where `#[voltaic::lowering(..)]` is read from. Row 98's §1 plans to **delete** the
`instance` header in favour of structural satisfaction by receiver pattern
(`docs/96 - 98 - Structural Classes.md:12`). §2.2 requires that a higher-kinded class's
members take **no receiver**, so a receiver pattern cannot attach them. If row 98's
remaining leaves land as written, a higher-kinded instance needs a declaration site that
row does not provide. This plan keeps the header for higher-kinded instances only, and
that is an exception row 98 must carry, not an oversight. Recorded here so whichever row
lands second sees it.

---

## 3. Specialisation

### 3.1 Lattice answers, the driver rewrites, the emitter stays dumb

Lattice produces a span-keyed `Instantiation` table: each template call span, and each
`do` span, mapped to the constructor `Ty` it was used at. A new driver pass, `specialise`,
runs inside `analyse_at` after annotation:

1. seed a worklist with every `(template, constructor)` pair the table records in
   non-template code;
2. for each pair, clone the template's `FnDecl`, rename it (§3.3), substitute `m<X>` in
   every `TypeExpr` and drop the higher-kinded bound;
3. re-solve the copy, so the calls and `do`s inside it resolve against the concrete
   constructor — which may push new pairs;
4. rewrite call sites to the copy's name, inline `pure` and rewrite each `do` (§4);
5. erase higher-kinded classes, their instances and the templates themselves (§3.4).

The emitter receives an ordinary monomorphic `Program` plus one new form,
`Expr::Do { form = Statement }`.

`analyse_at` (`crates/voltaic-driver/vlt/annotate.vlt.md:98`) is the one wiring point because
every emitting path goes through it: `compile_tree.vlt:19`, `compile_dir.vlt:30`,
`check.vlt:22` and `migrate.vlt:8` in the driver, `crates/voltaic-cli/vlt/build_command.vlt.md:24`,
and `crates/voltaic-mcp/vlt/tools.vlt.md:41`. The call-site and `do` rewrites are new `Pass`
variants in `crates/voltaic-driver/vlt/visit.vlt.md:33-113`, the existing rewriter, rather than
a second walker.

### 3.2 Two rejected alternatives

**Rejected: the emitter consumes a span-keyed table.** Copies call other templates, so
specialisation is a fixpoint over the AST. Doing it in the printer would mean the emitter
clones bodies and owns a worklist; `voltaic check` and the `.vrs.map` would both describe a
program that never existed as an AST; and the `MethodScope` thread-local the emitting paths
already enter (`build_command.vlt:22`, `check.vlt:31`, `compile_dir.vlt:33`) would grow from
a lookup table into a second compiler stage hidden inside `Sink`.

**Rejected: specialise inside Lattice.** Doc 86 §3 makes Lattice an inference engine whose
job is to compute what the emitter writes down. An AST rewriter is not that, and putting one
there would make Lattice the only crate that both answers questions about a program and
changes it.

### 3.3 Naming

A copy is named `__vlt_<fn>_<constructor snake>`: `__vlt_both_option`, `__vlt_both_result`.
The prefix is `AGENTS.md`'s generated-identifier rule, so a copy cannot collide with a user
name. There is **one copy per `(fn, constructor)`**, not per instantiation: the instance's
remaining arguments — `e` in `Result e` — stay Rust generics on the copy, so a call at
`Result<_, IoError>` and one at `Result<_, ParseError>` share `__vlt_both_result<…, E>`.
That is why a clash between an instance argument and a template type variable is `VLT0129`
rather than a silent rename: milestone 1 would rather refuse than print a generic list the
author did not write.

The name is not injective — `t` at `PX` and `t_p` at `X` both spell `__vlt_t_p_x` — and a
second pair that spells a name already taken is `VLT0129` for the same reason, raised at the
call that made it. Every name that does not collide is unchanged (§10.5).

### 3.4 Erasure, and where the comments go

A higher-kinded class has no Rust counterpart, its instances are consumed as lowering
oracles (§4), and a template is replaced by its copies. All three are removed from the
`Program` before emission, so none reaches the `.vrs`.

Comments do. Doc 02 §10.1 makes comments trivia that must reach the generated `.vrs`, and
today `emit_class` and `emit_instance` write an item's leading trivia before the item
(`crates/voltaic-emit/vlt/datatype.vlt.md:32-54,354-376`). An erased item's leading comment
trivia therefore **moves to the next emitted item**. The one thing dropped is the
`voltaic::lowering` attribute, which is consumed exactly as `voltaic::allow` is
(`crates/voltaic-emit/vlt/sink.vlt.md:490-492`; `docs/GRAMMAR.md:83` records that exception
and gains this one beside it) — an unconsumed `voltaic::` attribute is rustc's `E0433`.

---

## 4. Lowering contracts

The instance's own members are the oracle for how its bind is written; the
`#[voltaic::lowering(..)]` attribute on the instance picks which of two forms that is. Both
forms already exist in the emitter, which is why neither needs a new lowering.

### 4.1 `#[voltaic::lowering(statement)]` — `bind m f = f m?`

The only accepted `bind` body in milestone 1. The `?` statement form is already in the
emitter: `BindMode { Await, Question }` is a thread-local and `emit_bind` writes
`let p = e?;` under `Question` (`crates/voltaic-emit/vlt/binding.vlt.md:61-92,205-216`),
entered for a `try` block at `crates/voltaic-emit/vlt/expr.vlt.md:307-316`.

- **At a function-body tail whose declared return head is the constructor**, the `do`
  becomes `Expr::Do { form = Statement }` and its rows are spliced into the function body as
  `let p = e?;` statements. That is `leaf-emit-statement`, in `emit_body`
  (`crates/voltaic-emit/vlt/item.vlt.md:69`).
- **Anywhere else** the `do` is rewritten to the existing `Expr::TryBlock`, which lowers to
  an immediately-invoked closure. `benchmarks/pairs/try_block.vlt` and `.rs` already prove
  that closure free at `-O`.

Neither case is a diagnostic. A non-tail statement-form `do` is not an error the author has
to work around; it is the same program, lowered through a construct that already has a
zero-cost proof.

### 4.2 `#[voltaic::lowering(closure)]` — `bind m f = .method f m`

`method` becomes `Expr::BindBlock { method }`, the node `do .method` already parses to
(`crates/voltaic-parser/vlt/block.vlt.md:49-62`) and the emitter right-folds into
`recv.method(move |x| rest)` (`binding.vlt:33-52`, dispatched at `expr.vlt:290`). The emitted
text is therefore **exactly** `do .method`'s, by construction rather than by test — and
`tests/golden/bind.vrs`'s `doubled` (`:70-72`) is the witness `leaf-corpus-grammar`
compares against.

### 4.3 `pure` is inlined, and it is the author's

`pure a = <expr>`, with `a` used exactly once in `<expr>`, is inlined by substitution:
`pure x` at `Option` becomes `Some x`. A `pure` body that uses its argument twice or not at
all is `VLT0131`, because substitution would duplicate or drop an expression.

This is a **user-written** member, not a fabricated one. Doc 80-86 §6 says *"No `pure`,
ever"* and doc 93 §6 says fabricating `pure` would be the inference doc 86 §2 clause 1
forbids; both are about the compiler inventing a constructor the author did not name. Here
the author names it, in the instance, and the compiler copies it. The amendment to doc
80-86 §6 says so in those words.

### 4.4 What is refused

A higher-kinded instance with no `voltaic::lowering` attribute, with a form other than
`statement` or `closure`, or whose `bind` or `pure` is outside the shapes above, is
`VLT0131`. Milestone 1 reads two shapes and refuses the rest rather than pattern-matching
an arbitrary body into one of them.

---

## 5. How a plain `do` finds its instance

First match wins:

1. **The template's `m`, in a copy.** Inside `__vlt_both_option`, `m` is `Option`.
2. **The enclosing function's declared return head**, when the `do` is the body's tail.
3. **An ascription on the binding** the `do` is assigned to.
4. **Lattice's inference over the rows** — each row's value unifies with
   `Apply { m, fresh }`, and the first row that fixes `m` fixes it for the block.

None ⇒ `VLT0130 InstanceUnresolved`.

The order puts what the author **wrote** before what Lattice **inferred**, which is doc 86
§8's posture: inference is never invisible, so where a written answer exists it wins and the
inferred one is only consulted when nothing was written.

Plain `do` is reserved today: `bind_block` raises `VLT0114 ReservedWord` when `do` is not
followed by `.` (`crates/voltaic-parser/vlt/block.vlt.md:51-53`), and
`crates/voltaic-cli/tests/ui/reserved_do.vlt.md` pins it. `leaf-surface-do` spends that
reservation: `do` with no `.` parses to `Expr::Do { form = Unresolved }`, and `do` used as
an identifier is still `VLT0114`. Until `leaf-specialise` lands, every `Expr::Do` reaching
`analyse_at` is refused as `VLT0130`, so the surface is never accepted and then emitted
wrong in between.

**Correction, 2026-12-01: that blanket refusal is gone.** `leaf-specialise` (ad79cde) deleted
the interim walker in `annotate.vlt` and raises `VLT0130` **per site**, only where none of
the four rules above resolves a constructor — a `do` (or a template named outside call
position) whose constructor stays a hole. Every `do` that resolves is lowered: in a copy
through the template's `m`, elsewhere through Lattice's `Outcome.instantiations`.
`crates/voltaic-driver/tests/specialise/` and `crates/voltaic-cli/tests/run/` hold the
accepted cases, beside `crates/voltaic-driver/tests/specialise/refused/` for the refused
ones. The paragraph above is kept as the state between the two leaves.

`do .method` is untouched: it keeps its own node and its own path, so no program that is
valid today can start raising `VLT0130`. `examples/bind.vlt.md` and its golden are the witness.

`Expr::BindBlock` is matched at nine places in six files —
`crates/voltaic-ast/vlt/expr.vlt.md:103,281,316`, `crates/voltaic-driver/vlt/visit.vlt.md:183`,
`crates/voltaic-emit/vlt/expr.vlt.md:317`, `crates/voltaic-fmt/vlt/expr_text.vlt.md:126,317`,
`crates/voltaic-lattice/vlt/infer_row.vlt.md:128` and `crates/voltaic-parser/vlt/block.vlt.md:58` —
and `Expr::Do` is added at the same nine.

---

## 6. Milestone 2, and generation 3

### 6.1 Milestone 2 — named, not leafed

- **The parameter form.** `StateT s n` lowered as a `&mut S` parameter, `ReaderT` as `&R`,
  `WriterT` likewise; transformer stacks and how two forms compose. **Single layers done
  after 0.4.0 (#75)**: §6.3.
- **`Future`.** **Done after 0.4.0 (#76)**: §6.7. Not a Rust type constructor — an `impl Future<Output = T>` has no name to
  apply — so a `.await` statement instance needs a design of its own.
- **`Iterator`.** **Done after 0.4.0 (#77)**: §6.4. `flat_map` takes an `FnMut`, and a bind row that uses a captured value
  twice would need the implicit clone `AGENTS.md` declines non-negotiably. The answer is a
  diagnostic at the bind row, never a clone.
- **id_effect's `Effect`.** **Done after 0.4.0 (#78)**: §6.5. Its `Send + 'static` bounds make some closures unwritable; again
  a diagnostic at the row.
- **Cross-file and cross-crate templates.** **Cross-file done after 0.4.0 (#79), cross-crate (#262)**: §6.6. Templates are erased in the file that declares
  them, so a call from another file would name a function that is never emitted — rustc's
  `E0425`. Fixing it means publishing templates in the `.vlt.sig` sidecar. Milestone 1 also
  inherits `AGENTS.md`'s rule that an `instance` must sit in its `class`'s file.
- **Explicit `bind` calls** under statement form. **Done after 0.4.0 (#80)**; §10.4 has
  what is lowered and what is still refused.
- **The fate of `do .method`**: kept as sugar beside plain `do`, or retired. Milestone 1
  keeps it, unchanged, by construction (§4.2). **Decided 2026-12-07 (#81): kept as sugar,
  permanently.** It is the shortest way to write one chain (no class, no instance), a
  `closure` instance emits exactly its text, so the two cannot drift, and retiring it would
  break every program using it for no gain in what can be expressed. No deprecation lint,
  no migrator rewrite.
- Per-instance law tests; a code-size report on copies; and dogfooding against the
  dotfiles' 176 `.flat_map (move \…)` chains. **Law tests done after 0.4.0 (#82)**:
  `crates/voltaic-cli/tests/laws.rs` runs left identity, right identity and
  associativity over the copies of `Option` and `Result e`, in both forms, under both
  lowerings, with each fixture under `crates/voltaic-cli/tests/laws/`. **Code-size
  report done after 0.4.0 (#83)**: `docs/COPY_SIZE.md`, generated and compared by
  `crates/voltaic-cli/tests/copy_size.rs`, counts each template's copies and their
  lines and bytes of Rust over the run and law fixtures. It is informational: no
  threshold is gated, and a change in size reaches review as a diff to the table.
- **Two more bench pairs**: a template at `Option`, and a closure-form instance. Milestone 1
  gates only `specialised_try`, at `Result` in statement form (§10.2). **Done after 0.4.0
  (#84)**: `benchmarks/pairs/specialised_option` and `specialised_closure`, the second over
  a user type; §10.2 has the machine-code gate that came with them.

### 6.2 Generation 3: promotion to `examples/`

§1.1's staging is what makes milestone 1 legal, and its cost is that the feature has no
example and no golden. Promotion to `examples/` with goldens is a generation-3 act: it is
the first moment a seed exists that can parse the surface, so it is the first moment the
example corpus may use it.

**Corrected 2026-12-07: done at generation 2 (#86).** The owner's answer to #32 Q1 made a
refresh of the g2 seed from the g2 tree legal, as a chain (`seed/SEED.md`), so promotion no
longer waits for a generation 3. Once every other milestone-2 child had merged, #86 made one
refresh in its own PR: the previous blob bootstrapped the tree at `ae344cf`, that tree built
the new blob, and the new blob regenerated all 149 generated files byte-identically and
rebuilt itself to the same bytes. The next PR added `examples/specialised.vlt.md`, with
`tests/golden/specialised.vrs` and `examples/specialised.stdout`: an `Option` instance in
statement form, a `Result` instance in closure form, an `Iterator` instance (`repeated`), a
`parameter` instance threading a counter, the `both` template copied at `Option` and
`Result`, and a comprehension draw (#106) that picks the `Option` copy. The previous blob
refuses that draw with `VLT0130`, so the refresh was required, not just allowed. §1.1's
table said `examples/`, `tests/golden/` and `seed/` were never touched by this plan. That
held for milestone 1 and for every milestone-2 child except #86, the one that promotes the
surface.

### 6.3 The parameter form (#75)

Decided by the owner on 2026-12-07 (#75, the triage's recommendations 1(a), 2(a), 3(b), 4
and 5(a)). A `parameter` instance's type is **never a Rust value**: `State<a, s>` is
written as a function of the state, so the lowering rewrites signatures and calls as well
as `do` blocks, which statement and closure form never had to.

```
#[voltaic::lowering(parameter, mut)]
instance Monad (State s)
  pure a = a
  bind m f = f m

tick : State<u32, Counter>
tick = \c ->
  c.count += 1
  c.count

twice : State<(u32, u32), Counter>
twice = do
  a <- tick
  b <- tick
  pure (a, b)
```

becomes `fn tick(c: &mut Counter) -> u32`, and `fn twice(__vlt_state: &mut Counter) ->
(u32, u32) { let a = tick(__vlt_state); let b = tick(__vlt_state); (a, b) }`.

- **The attribute carries the access** (1(a)): `parameter, mut` passes the state as
  `&mut S`, `parameter, ref` as `&R`. `bind` must be `bind m f = f m` — once the state is a
  parameter, a stateful value is a call, and binding it is applying the rest to its result —
  and `pure a = a`, inlined as for the other forms (§4.3). The instance's type has exactly
  one argument after the element, the state; it is **not declared**: `State` is a name the
  instance gives, and no `data State` is needed or emitted.
- **Which functions take the state** (3(b)): every top-level function whose declared return
  type's head is the instance's constructor, template copies at it included. It gains the
  state as its last parameter and returns the element. Its body is one of three things:
  a `do`, whose rows are spliced in as `let` statements passing `__vlt_state` to every call
  of a stateful function (a bare zero-argument name becomes a call); a lambda over one name,
  which is a **primitive** (2(a)): its parameter becomes the state parameter, so `get`,
  `put`, `modify`, `ask` and `tell` are ordinary functions the author writes —
  `ask = \r -> r`, `tell w = \log -> log.push w` — and Voltaic catalogues none of them;
  or any other expression, which is the element itself, with a stateful call at its tail
  given the state. There is no `run`: the caller passes the state, `twice (&mut c)`.
- **Writer is author-named** (4): it is `parameter, mut` over the author's log type, and
  its `tell` is whatever the author's primitive does with the log (`push`, `extend`, …).
- **What is refused, as `VLT0133 ParameterPosition`**: a stateful function used anywhere
  but a row of such a `do`, the tail of a stateful function, or a call given the state as
  its last argument (stored in a binding, passed as an argument, returned through a lambda);
  a `do` at the instance that is not a stateful function's whole body (nothing passes it
  the state); a parameter whose type is the instance's (so a template that takes stateful
  values, like `both`, has no copy at it); a stateful function of more than one equation, or
  a guarded one. A `parameter` attribute without `mut` or `ref`, or with any other word, and
  an explicit `bind` call at the instance are `VLT0131`.
- **Limits, each a refusal or rustc's**: only top-level functions are stateful (a function
  in a `module` block is not seen); a local named like a stateful function is taken to be
  it. Borrowing the state across rows (`a <- get` then `put …` while `a` is live) is
  rustc's borrow error, never a clone.

Fixtures: `crates/voltaic-cli/tests/run/parameter_state.vlt.md`,
`parameter_reader_writer.vlt`, `crates/voltaic-driver/tests/specialise/parameter_form.vlt.md`,
and `tests/ui/parameter_position.vlt`, `parameter_do_position.vlt`, `parameter_access.vlt`.

**The one admitted stack** (5(a), the ticket's second PR): a parameter layer over a
statement-form base. `#[voltaic::lowering(parameter, mut, Result)]` names the base after the
access, the instance's `bind` is the base's statement shape `bind m f = f m?`, and its
`pure` the base's (`pure a = Ok a`). The instance's type carries the element, the state, and
then the base's other arguments, so `Parse<char, Input, String>` is
`fn(…, &mut Input) -> Result<char, String>`, and each row is `let a = next(__vlt_state)?;`
(`crates/voltaic-cli/tests/run/parameter_stack.vlt.md`). Every other stack is `VLT0131`: a base
in closure form (a closure-shaped `bind` under a named base,
`tests/ui/parameter_stack_shape.vlt`) and a base that is itself a `parameter` instance's type; a
statement layer over anything has no spelling at all.

### 6.4 `Iterator`, in closure form (#77)

Decided by the owner on 2026-12-07 (#77, the triage's recommendations 1(a), 2(a), 3(c)).

```
#[voltaic::lowering(closure, repeated)]
instance Monad Iterator
  pure a = std::iter::once a
  bind m f = m.flat_map f

pairs : u32 -> impl Iterator<Item = (u32, u32)>
pairs n = do
  a <- 1..n
  b <- 0..a
  pure (a, b)
```

becomes `(1..n).flat_map(move |a| (0..a).flat_map(move |b| std::iter::once((a, b))))`.

- **A trait is a special case of the constructor** (1(a)). `Iterator` has no name to apply,
  so `TRAITS` in `crates/voltaic-driver/vlt/lowering.vlt.md` lists it with its associated type,
  and a copy's `m<x>` is written `impl Iterator<Item = X>` (`__vlt_flatten_iterator`). Lattice
  reads `impl Trait<Assoc = X>` as the trait applied to `X` and prints it back as written
  (`crates/voltaic-lattice/vlt/annotation.vlt.md`), so a `do` or a template call whose
  constructor is fixed by such a type resolves to the instance. An instance over a listed
  trait takes no further arguments (`VLT0131`). That table is a rule for spelling a type,
  not an instance: the instance is still the author's.
- **The author says the continuation repeats** (2(a)): the `repeated` modifier on `closure`.
  Voltaic does not read `flat_map`'s `FnMut`, and catalogues no method.
- **What `VLT0134 ContinuationCapture` refuses** (3(c)): under `repeated`, a row whose source
  is a bare name bound outside the closure that runs it, i.e. anything but the row before's
  binder. `b <- ys` with `ys` a parameter would move `ys` out of an `FnMut` once per element:
  rustc's `E0507`, or a clone Voltaic never writes. Element captures stay rustc's: `a` used in
  a later row is moved into each inner closure, which rustc accepts when `A: Copy` and refuses
  otherwise, and Lattice does not know which types are `Copy`. So a template like `both` at
  `Iterator` is refused, and `pairs` above is the accepted shape.
- Not checked: an explicit `bind m f` call at a `repeated` instance (it is `.flat_map(f)` as
  written, and its captures are rustc's).

### 6.5 id_effect's `Effect`, in closure form (#78)

Decided by the owner on 2026-12-07 (#78, the triage's recommendations 1(b), 2(a), 3(a)).
`Effect<A, E, R>` is a type constructor with its element first, so §2.1's convention covers
it and the instance is ordinary closure form; what is new is that `flat_map`'s continuation
must be `Send + 'static`.

```
#[voltaic::lowering(closure, static)]
instance Monad (Effect e)
  pure a = Effect {
    value = Ok a,
  }
  bind m f = m.flat_map f
```

- **The author says the continuation is `'static`** (2(a)): the `static` modifier on
  `closure`, beside #77's `repeated`. Voltaic does not read `flat_map`'s bound.
- **No template is copied at a `static` instance** (1(b)): the copy would keep its element
  types generic, and nothing writes the `Send + 'static` bounds `flat_map` needs on them, so
  rustc would reject a function the author never wrote. A template call at it is `VLT0131`.
  A `do` or an explicit `bind` at a concrete `Effect<…>` needs no copy and is lowered.
- **What `VLT0134` refuses here** (3(a)): a name whose **written** type is a reference
  without `'static` (a parameter of the enclosing function), used in any row after the
  first, which is inside the continuation. Only written types are read, so it never refuses a
  program rustc accepts; `Send` and every inferred borrow stay rustc's (`E0521`, `E0277`). A
  name rebound by a row, or shadowed by a lambda or pattern inside the row, is not the
  borrow. A borrow used in the first row, before any bind, is accepted.
- Tested against a local stand-in with id_effect's `flat_map` shape
  (`given <B, F: FnOnce(A) -> Effect<B, E> + Send + 'static> self -> F -> Effect<B, E>`),
  because this repository has no id_effect dependency (doc 53-59 §11.5):
  `crates/voltaic-cli/tests/run/effect_instance.vlt.md`, `crates/voltaic-driver/tests/specialise/effect_form.vlt.md`,
  `tests/ui/static_borrow.vlt`, `tests/ui/static_template.vlt`.

### 6.7 `Future`, in statement form over `.await` (#76)

Decided by the owner on 2026-12-07 (#76, as recommended: Q1 (a), Q2 (a) with (b) elsewhere,
Q3 no new diagnostic).

```
#[voltaic::lowering(statement)]
instance Monad Future
  pure a = std::future::ready a
  bind m f = f m.await
```

- **The trait special case** (Q1): `Future` joins `Iterator` in `TRAITS`, so a copy's `m<x>`
  is `impl Future<Output = X>`, Lattice reads that type as the trait applied to `X`, and a
  `do` or template call fixed by it resolves to the instance.
- **`bind m f = f m.await`** under `statement` is read as the awaited form
  (`Lowering::Awaited`). `<-` already means `.await` inside `async` code (doc 30), so the rows
  need no rewriting.
- **Where the `do` is** (Q2): the whole body of a function whose declared return type is
  `impl Future<Output = X>` makes the function `async fn … -> X`, and so does a template copy
  at `Future`. A `do` anywhere else becomes an `async move` block, a value of type
  `impl Future`, which the caller awaits or runs. The last row, a `Future`, is awaited into
  `__vlt_last` and returned, so the author's `pure` (`std::future::ready`) is used as written.
- **No new diagnostic** (Q3): both shapes are valid anywhere. An explicit `bind` call at the
  instance is `VLT0131` (write a `do`). What fixes the constructor is the same as for any
  instance (§5); a `do` bound to an unascribed local with untyped rows is still `VLT0130`, and
  `impl Future` cannot be written on a `let` in Rust, so such a `do` is passed straight to the
  function that takes it.
- Voltaic ships no executor (doc 03 §14.3); the run fixture brings the nine-line one from
  `examples/async.vlt.md` (`crates/voltaic-cli/tests/run/future_instance.vlt.md`,
  `crates/voltaic-driver/tests/specialise/future_form.vlt.md`).

### 6.6 Cross-file templates (#79)

Decided by the owner on 2026-12-07 (#79, the triage's recommendations: the body travels and
the copy is made in the caller; Q2 (a); same-crate from the sibling's source; the
instance-in-its-class's-file rule kept; cross-crate as its own ticket).

A file's **published source** is the verbatim text of its higher-kinded classes, their
instances (with the `voltaic::lowering` attribute, without comments) and its exported
templates (`crates/voltaic-driver/vlt/publish.vlt.md`, `published_source`). It is written into
the file's `.vlt.sig` as `| `-prefixed lines after the judgements, so `voltaic sig --emit`,
`voltaic gen` and `VLT0901`'s freshness check all see it. The reader skips `|` lines, and no
compiler crate publishes any, so the g2 seed never meets one.

- **Within a crate** an `import crate::a::both` that names a template or a higher-kinded
  class of `a.vlt` makes `analyse_at` read `a.vlt` itself (always fresh: editing the
  template and building the caller never copies a stale body), take its published source,
  and parse it again **past the end of the importing file** (leading blank lines, so every
  span is beyond the file's own and Lattice's sites never collide). The items are appended
  before Lattice runs; specialisation then copies the template in the caller exactly as if
  it were the caller's own, and erasure removes it again. The import of an erased name is
  dropped, so it never becomes `use` of a missing item (`E0432`). A class or instance the
  caller already declares is not imported twice. The crate's root is the directory holding
  `lib.vlt` or `main.vlt` above the file, else the file's own directory.
- **`VLT0135 TemplateEscape`** (Q2 (a)): a copy resolves every name in the caller's scope,
  so a template that names a top-level item of its home file other than the published
  classes, their members and other published templates (a helper `tag` beside it) could
  silently call the caller's own `tag`. Importing it is refused at the import. Rewriting such
  names to their home path (Q2 (b)) is the follow-up if this is too tight.
- **`compile_dir`'s cache key** covers the imported published text, so a template edited in
  `a.vlt` re-emits every caller.
- **Kept** (Q4): an `instance` still sits in its `class`'s file. Class and instances travel
  together in the published source, so the feature does not need the rule lifted.
- **Across crates** (#262) an `import other_crate::module::both` reads the published source
  from `crates/other-crate/vlt/module.vlt.sig`'s `| ` lines, the **committed sidecar and
  never the upstream `.vlt`** (plan 100 leaf 2), and copies it exactly as a sibling's. The
  crate directory is the import's head with `_` spelled `-`, as for `upstream`; the workspace
  is the directory holding `crates/` and `Cargo.toml` above the importing file. An import
  with no module segment (`other_crate::both`, a root re-export) is not followed, nor is a
  sidecar with no `| ` section, so the import stays an ordinary `use`.
- **The escape check is computed when the sidecar is written**, because the importer of
  another crate cannot see the unpublished items beside a template. Each escape is one
  `|! <template> names <item>` line after the published source, and an import of that
  template is `VLT0135`, as within a crate. Within a crate the check still reads the sibling's
  `.vlt`, which is always fresh.
- **Not covered:** the importer trusts the committed sidecar, so a sidecar older than its
  `.vlt` copies the older body; `VLT0901` (`voltaic sig`, `voltaic gen --check`) is what keeps
  it current. A `.vlt.sig` is already an input of its dependents' moon hash
  (`dependency_sources`, row 104 leaf 5), so a refreshed sidecar re-checks every consumer.

Fixtures: `crates/voltaic-cli/tests/cross_file_template.rs` with
`tests/cross_file_template/`, `tests/ui/template_escape.vlt` with
`tests/ui/escaped/home.vlt`, and `crates/voltaic-cli/tests/cross_crate_template.rs` with
`tests/cross_crate_template/` (a two-crate scratch workspace).

### 6.8 A fused `do` over an effect built from a future (#51)

Decided by the owner on 2026-12-12 (#51, the triage update's three recommendations): the
spelling is a `lift = <path>` modifier on `statement`, written
`@voltaic::lowering statement, lift = <path>`, which reuses §6.7's `async move` path rather
than adding a fourth form; it is built only if a measurement shows the closure form costs
something; and the fixtures name no library.

#### 6.8.1 Wave 1: the measurement

`benchmarks/pairs/closure_chain.vlt.md` is a `closure` instance over `Task`, a stand-in effect type
that is a boxed future (`Pin<Box<dyn Future<Output = A>>>`, the shape of an effect built from
one), defined in the fixture's own `rust """` block. Its `do` of two binds and a `pure` lowers
to `x.flat_map(move |a| y.flat_map(move |b| Task::from_future(ready((a, b)))))`.
`benchmarks/pairs/closure_chain.rs` is the same function written by hand as one `async` block:
`Task::from_future(async move { let a = x.await; let b = y.await; (a, b) })`. The function
compared, `pair_sum`, builds both `Task`s, runs the block with the nine-line executor and adds
the pair.

Measured 2026-12-15, rustc 1.97.1, `-O -Ccodegen-units=1`, AMD Ryzen 9 7950X:

| | closure chain (generated) | one `async` block (hand-written) |
|---|---:|---:|
| functions defined in the optimised module | 13 | 10 |
| call sites of the allocator in the module | 8 | 6 |
| lines of optimised IR in the module | 1,405 | 927 |
| heap allocations per evaluation, counted | 6 | 4 |
| time per evaluation, 20,000,000 evaluations, three rounds | 44.2–44.5 ns | 24.7–24.9 ns |

The IR is **not identical**, so the ticket's fourth criterion (close with the numbers and no
code) does not apply, and the modifier is built in a second change. The difference is one
boxed future per bind beyond the first: every `flat_map` boxes a new future around its
continuation, and `pure` boxes `ready`. The single `async` block is one state machine with
one box, which rustc builds itself.

Two findings about how to measure it:

- **The per-function comparison sees that there is a cost and not where it is.**
  `pair_sum`'s own body differs only in the size of the first state machine (72 bytes against
  56) and calls the allocator four times either way. The extra boxes are made inside the
  futures' `poll` functions, which are reached through a vtable and never inlined into the
  target. So the measured pair is compared over the whole module, by
  `voltaic_bench::module_ir`, and `the_closure_chain_is_not_one_state_machine` in
  `crates/voltaic-bench/tests/zero_cost.rs` asserts the direction (more functions, more
  allocation sites), not the counts, which a rustc upgrade may move.
- **The timing is reported, not asserted**, as `benchmarks/REPORT.md`'s are, for doc 38-44
  §1.2's reason. It was taken by a throwaway harness that includes both halves and counts
  allocations through a global allocator; the gate is the IR.

Wave 1 named this pair `fused_do`. Wave 2 renamed it `closure_chain`, which stays in
`zero_cost.rs`'s `MEASURED` as the baseline and as the negative case for the whole-module
comparison, and gave the name `fused_do` to the `lift` form below.

#### 6.8.2 Wave 2: `statement lift = <path>`

```
@voltaic::lowering statement lift = Task::from_future
instance Monad Task
  pure a = Task::from_future $ core::future::ready a
  bind m f = f m.await
```

The ruling's spelling has a comma after `statement`; `voltaic fmt` writes the attribute
without it, as it does `parameter mut`, and both are read the same.

- **Read** (`crates/voltaic-driver/vlt/lowering.vlt.md`): `lift = <path>` is the one modifier
  `statement` takes, once, with a path of names and `::`. Its `bind` must be the awaited
  shape, `f m.await`, which is §6.7's `Lowering::Awaited`; the oracle carries the path
  beside it. A `lift` whose `bind` is `f m?`, a `lift` with no path, and a `lift` on a
  trait instance such as `Future` (whose `do` is already an `async` block) are `VLT0131`.
  `Oracle::lift` is a field of its own rather than another word in `modifiers`, so #54's
  `resumable` can be a further modifier of the same attribute without a new form.
- **Lowered** (`crates/voltaic-driver/vlt/awaited.vlt.md`, `lifted`): every `do` at the type,
  a function's body included, becomes `<path>(async move { … })`, with the same
  `let p = e.await;` rows §6.7 writes. A function whose body it is keeps its declared
  return type and is not made `async`, because its value is the lifted block, not the
  block's output.
- **The final row.** A final `pure x` is the block's value, `x`, and is not built and
  awaited. This is the one place the instance's `pure` is not inlined: `lift (async { x })`
  is the instance's `pure x` by the author's own definitions, and inlining it would box a
  `ready` future only to await it, which is exactly the allocation the modifier exists to
  remove. Any other final row is awaited into `__vlt_last` and returned, as in §6.7. A
  `pure` in any other row is inlined as written.
- **No template is copied at a `lift` instance**, for §6.5's reason: the copy keeps its
  element types generic, and the bounds the author's `lift` places on what the block holds
  (`'static` for `Task::from_future`, `Send + 'static` for an effect library's) are
  written nowhere. A template call there is `VLT0131`
  (`crates/voltaic-cli/tests/ui/lift_template.vlt.md`); a `do` at a concrete type needs no
  copy. An explicit `bind` call is `VLT0131` as at `Future`.
- **The compiler names no library.** The path is the author's text, emitted as written.

Verified by `benchmarks/pairs/fused_do`, whose generated Rust is the hand-written
`Task::from_future(async move { let a = x.await; let b = y.await; (a, b) })` and whose
optimised IR is identical to it over the **whole module** (`WHOLE_MODULE` in
`zero_cost.rs`), with the panic-location constants `@alloc_…` renamed in order, since they
encode source positions that differ between the two files. Also
`crates/voltaic-cli/tests/run/lift_instance.vlt.md`, which runs a body `do`, a `do` passed to a
function, a final non-`pure` row and a `pure` in a middle row, and
`crates/voltaic-driver/tests/lowering/lift*.vlt` for the refusals. `do .method` and the
`statement`, `closure` and `parameter` forms emit what they did before: every golden,
snapshot and specialisation fixture is unchanged.

To fit the change under the 1,500-line cap, the type-text rewriting `specialise.vlt`'s
copies use (`applied`, `applied_trait`, `unwrapped` and their helpers) moved, unchanged, to
`crates/voltaic-driver/vlt/applied.vlt.md`.

#### 6.8.3 Recorded, not answered here: typed errors, interruption and `R`

The ticket's second research question, whether awaiting an effect inside the block keeps
typed errors, interruption points and the requirement parameter, is a question about the
effect library's contract for building an effect from a future (id_effect's `from_async`),
not about Voltaic. Voltaic writes `<lift>(async move { … })` and the author's `lift` decides
what the error, interruption and environment of the result are. It is recorded as an
id_effect-side question, and the fixtures here stay free of any library.
---

## 7. Leaves

Common to every code leaf: edit `.vlt`, never `src/*.rs`; regenerate with
`VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test port` and each touched `.vlt.sig`;
the crate's test count must not drop; `cargo nextest run -p voltaic-seed` green (§1.1);
`bin/with-devenv moon run :check :lint :test`, exit code checked.

| Wave | Leaf | What | Depends on | Gate |
|---|---|---|---|---|
| 0 | `leaf-charter-design-doc` | this document | — | `--test design --test plan_orientation --test generation_headers` |
| 0 | `leaf-charter-amendments` | `DECLINED.md`, doc 86 §5.6, doc 93 §6, doc 80-86 §6, register row 105 | — | `--test declined --test status --test design` |
| 1 | `leaf-surface-do` | plain `do` parses to `Expr::Do`; refused as `VLT0130` until wave 3 | — | `-p voltaic-parser`, `--test ui --test code_coverage` |
| 1 | `leaf-tree-sitter` | `grammar.js`: plain `do`, parenthesised instance target; corpus cases | — | `--test tree_sitter --test editors` |
| 1 | `leaf-kinds` | `Ty::Apply`, constructor-variable unification, `Kind` check | — | `-p voltaic-lattice`, `--test sidecars_current --test inferred --test annotate_before_emit` |
| 2 | `leaf-instantiate` | template schemes; per-call-site and per-`do` `Instantiation` table | kinds, surface-do | `-p voltaic-lattice`, `--test sidecars_current --test inferred` |
| 2 | `leaf-instances` | read `voltaic::lowering`, validate shapes, erase with comment relocation | kinds | `-p voltaic-driver`, `--test ui --test code_coverage --test check` |
| 2 | `leaf-emit-statement` | splice a statement-form `Do` into the body under `BindMode::Question` | surface-do | `-p voltaic-emit` |
| 3 | `leaf-specialise` | the worklist: copies, call rewrites, `pure`, `do` | instantiate, instances, emit-statement | `-p voltaic-driver`, `--test ui --test code_coverage --test source_map` |
| 4 | `leaf-corpus-grammar` | `tests/run` and `tests/ui` corpus; `GRAMMAR.md` rows | specialise, tree-sitter | `--test run --test grammar_inventory --test construct_coverage --test keyword_usage --test tree_sitter` |
| 4 | `leaf-bench-pair` | `benchmarks/pairs/specialised_try` — a template at `Result` and its hand-written `?` twin | specialise | `-p voltaic-bench` |
| 5 | `leaf-release` | `CHANGELOG.md`, 0.3.0 → 0.4.0, register status, §10 below | corpus-grammar, bench-pair | the full gate |

The owner gate sits between wave 0 and wave 1. Leaves within a wave touch disjoint files.

---

## 8. Gate

```bash
bin/with-devenv moon run :check :lint :test        # exit code, not output text
bin/with-devenv cargo nextest run -p voltaic-seed  # blob/tree agreement, fixpoint
bin/with-devenv ./vlt-fmt.sh --check
git diff --stat bc9942b -- examples/ tests/golden/ seed/   # must be empty
```

The last line is §1.1 as a command. A diff under `examples/`, `tests/golden/` or `seed/`
means the staging leaked, and `across_the_turn.rs` would say so on the blob side anyway.

---

## 9. Decision log

| Decision | Why |
|---|---|
| Specialise in a driver pass inside `analyse_at` | one wiring point for every emitting path; the emitter stays a printer (§3.1) |
| Not in the emitter, not in Lattice | a fixpoint over the AST is neither a printer's job nor an inference engine's (§3.2) |
| Only `* -> *`, first-argument convention | first-order, deterministic unification; matches every standard container; no AST change (§2.1) |
| Higher-kinded-ness is syntactic | existing classes cannot change meaning (§2.2) |
| Templates need a written signature | inferring higher-kinded generality would be a choice, not a computation (§2.3) |
| Instantiate only template schemes | every existing sidecar and `Outcome` stays identical (§2.3) |
| `__vlt_<fn>_<ctor>`, one copy per constructor | generated-identifier rule; instance arguments stay Rust generics (§3.3) |
| The instance's members are the lowering oracle | both forms already exist in the emitter; the author names the bind (§4) |
| Non-tail statement form falls back to `TryBlock` | an existing construct with a zero-cost proof, not a diagnostic (§4.1) |
| `pure` inlined, written by the author | doc 80-86 §6 forbids a *fabricated* `pure`, and this one is not (§4.3) |
| Written answers before inferred ones in `do` resolution | doc 86 §8: inference is never invisible (§5) |
| `VLT0129`–`VLT0132` in the error band | errors are the 100s, lints the 1000s (§2.4) |
| New syntax only in test corpora, fixtures and bench pairs | the generation-2 freeze is on what the seed must parse (§1.1) |
| Comments of erased items move to the next item | doc 02 §10.1 (§3.4) |

---

## 10. Result

Milestone 1 landed on 2026-12-01 as twelve commits on `feat/22-specialised-classes`, one per
leaf, every one gated on the seed's byte-identity test (12/12 throughout) and on no crate
losing a test. Test counts from the 0.3.0 baseline: lattice 284 → 332, parser 63 → 66,
emit 383 → 390, driver 143 → 179, cli 329 → 331 (plus eight `tests/run` programs and nine
new `tests/ui` cases, which each run inside one test), bench 4 with one new pair. The counts
include §10.5's review fixes. Nothing under `examples/`, `tests/golden/` or `seed/` changed.

### 10.1 What it emits

`both` over `instance Monad (Result e)`, called at two error types:

```rust
fn __vlt_both_result<A, B, E>(ma: Result<A, E>, mb: Result<B, E>) -> Result<(A, B), E> {
    let a = ma?;
    let b = mb?;
    Ok((a, b))
}
```

One copy, generic over the instance's remaining argument, no trait, no closure. A
closure-form instance writes the same `.and_then(move |` chain `do .and_then` writes
(`crates/voltaic-cli/tests/run.rs`, `a_closure_instance_writes_the_named_bind_chain`).

### 10.2 Zero cost, measured two ways

`benchmarks/pairs/specialised_try` asserts identical optimised IR between the specialised
output and its twin, and the twin is **the hand-written equivalent of the generic helper the
specialiser generates**, not flat `?`. So what the pair gates is that the class, instance,
template and `do` add nothing over writing that helper by hand. Against a *flat* twin
(`let a = x?; let b = y?; Ok((a, b))`) the IR text differs only by inlining residue
(`noalias.scope.decl`, alias-scope metadata, `.i` labels), and the optimised x86-64 machine
code of the caller is identical, 47 of 47 lines — but that was **measured once**, by
`.tmp/bp/asm.sh`, and was **not gated** at 0.4.0 (it is now; see below). The IR comparison was not weakened to admit the flat
twin. Only `Result` in statement form has a pair; `Option` and the closure form are deferred
to milestone 2 (§6.1). Making that pair
possible meant routing `zero_cost.rs` through the driver: it had called the emitter
directly and so never ran specialisation.

**The machine-code comparison is gated after 0.4.0 (#84).** `voltaic-bench`'s
`function_asm` reads one function's optimised listing with its directives, comments and
local label numbers dropped, and `the_specialised_copies_are_flat_machine_code` asserts
that a pair with a flat twin under `benchmarks/flat/` compiles to that twin's code. It is
deterministic for the reason the IR gate is: both halves go through the same rustc and
flags for the same target in the same run. Two pairs are gated, `specialised_try` and
`specialised_closure`, whose `.and_then` chain through `__vlt_both_parser` is the same
machine code as the chain written inline. The third new pair, `specialised_option`, is
**not identical**: against `let a = x?; let b = y?; Some((a, b))` its x86-64 code has
`testl %esi, %ecx` where the flat twin has `testl %ecx, %esi`, the same instruction with
its registers swapped. It therefore has no flat twin; admitting it would mean normalising
commutative operands, a weaker claim than *identical*. `the_machine_code_comparison_can_fail`
runs the comparison on `unequal`, as `the_comparison_can_fail` does for the IR.

### 10.3 Findings

1. **A pre-existing Lattice bug, exposed by the copies.** `written_globals` read a generic
   function's signature as one fixed type, so its `A`, `B`, `E` were rigid names shared by
   every caller. Through a generic copy this raised a false `VLT1004` when the arguments were
   untyped and *hid a genuine contradiction* when they were typed. A generic function with a
   complete signature is now a scheme instantiated per use (`2d2d4c0`).
2. **Lattice reached far fewer positions than the specialiser needed.** Sites were recorded
   only where `expr_type` already walked. The wider walk (binding values, macro arguments,
   lambdas, method arguments, case arms, …) runs only when a program declares a
   higher-kinded class, which keeps every existing program's inference unchanged by
   construction (`dc99d2d`).
3. **The tree-sitter grammar silently misparsed any parenthesis in a block-level
   signature** as an expression with no `ERROR` node — plan 67's symptom, unfixed until
   signatures gained a delimited group (`0ada0f7`).
4. **`voltaic fmt` cannot round-trip a generic user type in a data field** (#18): two
   fixtures are excluded from `vlt-fmt.sh` for it, and the run corpus's closure case uses
   `Option` rather than a user type. *Fixed by #18's PR: the formatter prints a data
   field's type as written, and the exclusions are gone.*
5. **The port's crate order is not dependency order**: an AST variant fails at
   `voltaic-fuzz` before emit and driver are written. Worked around per leaf; not fixed.

### 10.4 Limits carried to milestone 2

`\x -> both x x` under a `.map` with nothing fixing the constructor is `VLT0130`, because
Lattice does not type `.map`; so are comprehensions, `over`, sections and local functions.
A template with two constructor variables is refused. Statement form splices only into a
single-clause body; elsewhere it is a `try` block. Copies keep the template's visibility.
Every limit refuses; none miscompiles.

**Statement form at a multi-clause tail: fixed after 0.4.0 (#92).** The clauses of a
multi-clause function merge into one `match` that is the body's last expression, so each
clause's tail is a tail of the function, and `emit_arm` already wrote a statement-form `do`
there through `emit_body`. Only `mark_tail` stopped short: it returned at once unless the
function had one clause with irrefutable patterns. It now marks the tail `do` of every
clause whose body is plain (`crates/voltaic-driver/tests/specialise/statement_multi_clause.vlt.md`,
`crates/voltaic-cli/tests/run/statement_multi_clause.vlt.md`). A guarded clause's rows are still
written as a `try` block, since `emit_guards` has no statement-form path.

**A template with two constructor variables: fixed after 0.4.0 (#91).** `templates_of` took
a template only when its signature had exactly one higher-kinded variable. A template now
carries one `(variable, class)` bound per constructor variable, in the order its bounds name
them, and Lattice's scheme for it records one constructor per variable at each call site. A
call is a pair of the template and its constructors, the copy is named for all of them in
order (`__vlt_zipped_option_result`, and `__vlt_zipped_result_option` for the other order),
and each variable is substituted by its own instance. Inside the copy a `do`, member or
template call resolves through the class bound at the constructor it is at; when two
variables are fixed to one constructor under different classes, the use is resolved as
outside a template. Two instances whose remaining arguments share a name — `Result` for both
variables makes one copy with a single `E` for two error types — is `VLT0129`, by the same
no-silent-renaming rule as §3.3 (`crates/voltaic-cli/tests/run/specialised_two_constructors.vlt.md`,
`crates/voltaic-cli/tests/ui/shared_instance_argument.vlt.md`,
`crates/voltaic-driver/tests/specialise/two_constructors.vlt.md`).
One limit is carried: a use inside the copy is matched to a variable by its constructor
alone, so `Monad m, Seq n` called at `Option` for both has two classes at one constructor,
and every `do`, `pure` or `bind` in that copy is `VLT0130` naming both, though the signature
says which class each uses. Telling them apart needs each site to record which variable it
is at, not only its constructor. That is a refusal, never a different program.

A local is recognised by name, not by scope: if a function binds a name a class member or
template has — a `pure = …` binding, a lambda parameter, a pattern — every use of that name
anywhere in that function is taken to be the local and left alone. A member call written
*before* the local, or outside the lambda that binds it, is therefore not lowered, and rustc
reports the unresolved name (`E0425`) rather than Voltaic. That is a rejection, never a
different program. **Fixed after 0.4.0 (#90).** Each binder is now recorded with the span
it covers — the rest of its block, a lambda's body, a `case` arm, an `if let` or loop
body, a clause with its `where` rows — and a use is the local only inside that span.
One over-approximation is kept: a local `fn` item nested in a body is still inside its
enclosing function's binders, though Rust's nested `fn` cannot see them, so a member
call there that shares a name with an outer local is left alone as before.

**Comprehensions, `over`, sections and local functions: fixed after 0.4.0 (#87).** Lattice's
deep walk (`deeper` in `crates/voltaic-lattice/vlt/generate.vlt.md`) had no arm for
`Expr::Comprehension`, `Expr::Over` or `Expr::Section`, and `statement_type` none for a
`where` function's `Expr::Item`, so a template call inside one was never looked up and had no
site. Each is walked now: a comprehension binds its draws and walks its guards and element, a
section walks its operand, a `where` function with no type parameters is typed from its own
signature and its name bound for the calls after it, and the lambda `over` applies is walked
with its parameter bound to the selected field's type, through one `Member` obligation per
selector name (`crates/voltaic-driver/tests/specialise/comprehension_element.vlt.md`,
`section_operand.vlt`, `local_function.vlt`, `over_field.vlt`,
`crates/voltaic-cli/tests/run/specialised_sites.vlt.md`). The `.map` case is not: Lattice types
no `std` method, so `.map (\x -> both x x)` over a `Vec` of `Option`s, and a comprehension
whose draw alone would fix the constructor, still refuse as `VLT0130`. Typing an iterator's
element needs a decision on how Lattice learns `std`'s signatures, and is #106.
**Comprehension draws typed after 0.4.0 (#106, owner decision 2026-12-07: draws only,
`.map` to #45).** A draw `x in xs` now carries an `Element` obligation: once `xs` resolves to
`Vec<T>`, `VecDeque<T>`, `HashSet<T>`, `BTreeSet<T>` or `Option<T>`, `x` is `T` (a reference
to one gives `&T`), so `[ both x x | x in xs ]` with `xs : Vec<Option<u8>>` copies `both` at
`Option` (`crates/voltaic-cli/tests/run/specialised_comprehension_draw.vlt.md`). The table is the
comprehension's own lowering (`xs.into_iter()`), not a `std` catalogue for Lattice; any
other source stays a fresh hole, and `.map` stays `VLT0130` until #45 reads `std`'s
signatures. Like the rest of the deep walk, it runs only in a program that declares a
higher-kinded class.

A template call whose arguments fix the constructor but not the element type was refused:
`both (Some 1) (Some 2)` was `VLT0130`. **Fixed after 0.4.0 (#61).** The literal was not the
cause: Lattice gave the prelude constructors no type, so `Some 1` and `Some 1u8` were both an
open hole, and only an ascription or a typed parameter fixed the constructor — which is also
why a `println!` interpolation, with neither, was refused. Under a higher-kinded class
Lattice now types `Some`, `None`, `Ok` and `Err` (unless the file declares a constructor of
that name), and `ground_name` grounds on the constructor's name alone, since that is all a
copy is named and lowered by: `Ok 5` resolves to `Result` with its error type open, and the
copy keeps `E` generic as §3.3 already does
(`crates/voltaic-cli/tests/run/specialised_open_element.vlt.md`).

An explicit `bind m f` was lowered only through a `closure` instance, as `.method f m`;
under a `statement` instance it was `VLT0131`. **Fixed after 0.4.0 (#80).** It is now
§4.1's contract written out, `f(m?)`, in the same two positions a `do` takes: bare at the
tail of a clause whose declared return head is the constructor (`mark_clause` records the
call), and inside a `try` block anywhere else. A lambda `f` is applied by binding its
parameter, `let n = m?;` followed by its body, which is what `do { n <- m; … }` writes,
because rustc cannot infer a closure literal's parameter from the call it is applied in
(`E0282`); at a tail that is a block expression. A `bind` given one argument, or three, is
still `VLT0131`: `bind m` is a function waiting for its `f`, and `?` has nothing to apply to
until it gets one (`crates/voltaic-driver/tests/specialise/explicit_bind.vlt.md`,
`crates/voltaic-cli/tests/run/statement_explicit_bind.vlt.md`,
`crates/voltaic-cli/tests/ui/explicit_bind_arity.vlt.md`).

A `do` row must be monadic in both forms. A unit-valued row — `println!`, an `if` whose
branches are unit — is written `…?;` under statement form and rustc rejects it (`E0277`),
just as the closure form's `.and_then` on a unit rejects it (`E0599`); a logging line belongs
before the `do` or inside a row's own expression. Each is a rejection, not a different
program.
**Kept a rejection, and made Voltaic's (#89, owner decision 2026-12-07):** a row before the
last that certainly has no value (a `print`/`println`/`eprint`/`eprintln`/`assert`-family
macro, `()`, or an `if` whose branches both end in one) is `VLT0131` at the row, in both
forms, instead of rustc's error in generated code (`crates/voltaic-driver/vlt/unit_row.vlt.md`,
`crates/voltaic-cli/tests/ui/unit_do_row.vlt.md`). Any other macro is left to rustc, because its
result type is not syntactic.

A `loop { break g }` row was the one shape found where the forms differed: the closure form
accepted it, while statement form wrote a block-like statement Rust types as `()` and rustc
rejected it (`E0308`). **Fixed after 0.4.0 (#88).** `sequenced` now classifies a `loop` whose
`break` carries a value — unlabelled and not inside an inner `while`, `for` or `loop`, or
labelled with the loop's own label — as a bind, and `emit_bind` parenthesises it, so the row
is written `(loop { … })?;`. A `loop` with no valued `break` has no value to bind and stays an
ordinary statement (`crates/voltaic-cli/tests/run/statement_loop_row.vlt.md`,
`crates/voltaic-emit/tests/statement_do/loop_row.vlt.md`).

### 10.5 Review findings, fixed before release

The milestone-1 review reproduced one miscompile and four smaller defects. All five were
fixed on the branch before 0.4.0 was tagged, each with a fixture.

- **B1 — a bare `do` row was dropped under statement form.** In
  `do { g; a <- ma; pure a }` the closure form wrote `g.and_then(move |_| …)`, as doc 80-86
  §1.5 says a non-final row without `<-` must, but the statement form wrote `g;` and
  discarded a `None`: `gate None (Some 1)` printed `Some(1)` instead of `None`. A non-final
  row is now classified once, by `voltaic_emit::sequenced`: anything with a value — every
  expression, and an `if` with an `else` — is a bind and is written `g?;`, while a binding,
  assignment, `return`, loop, `guard` or declaration stays an ordinary statement. The emitter
  applies it at a function's tail and the specialiser applies it to the `try`-block fallback,
  so both statement positions agree with the closure form wherever the closure form lowers
  at all, one shape excepted: a `loop { break g }` row, which statement form writes in a
  position rustc rejects (§10.4; a rejection, never a different value, and fixed after 0.4.0
  by #88). A second review
  found no row on which both forms build and print different results
  (`tests/run/statement_bare_row.vlt`, `tests/specialise/bare_row.vlt`,
  `tests/statement_do/bare_row.vlt`).
- **N1 — copy names were not injective.** `t` at `PX` and `t_p` at `X` both became
  `__vlt_t_p_x`, which Voltaic accepted and rustc rejected as `E0428`. A collision among
  generated copies, or with a function already in the file, is now `VLT0129` at the call
  that made the second pair (§3.3). No existing name changed (`tests/ui/copy_name_collision`).
- **N2 — a local named like a member was refused.** `pure = \v -> …` then `pure x` was
  `VLT0130`, because the specialiser matched bare names. It now collects the names each item
  binds and leaves those alone, with the by-name limit recorded in §10.4
  (`tests/specialise/shadowed_member.vlt`).
- **N3 — two classes over one constructor chose by declaration order.** With an instance of
  both `Monad` and `Chain` for `Option`, a plain `do` or a bare `pure` outside any template
  took whichever instance was declared first. That is now `VLT0130`, naming both classes
  (`tests/ui/ambiguous_instance`). Inside a copy the template's class still decides, so a
  template is unaffected. Separately, an instance refused as `VLT0131` no longer also draws a
  `VLT0130` saying the constructor *has no* instance of that class
  (`tests/ui/refused_instance`).
- **N4/N5 — the record overstated what was measured.** §10.2 and the changelog now say what the
  bench pair's twin is and that the flat-`?` machine-code equality is unmeasured by any gate;
  `DECLINED.md` says the implicit-clone diagnostic is rustc's in milestone 1; the changelog
  says the generic-signature fix can change inference for existing programs; and §10's count
  of `tests/run` programs is corrected.

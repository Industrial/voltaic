# 114 — Plan 116: User-declared effects

Industrial/voltaic#135. A program declares an effect, calls its operations by their bare
names, and runs code under a handler that answers them. This row ships the
**tail-resumptive** half: a handler answers each operation at once and the computation
continues, which is a logger, a configuration source, a counter, a clock. The **one-shot**
half (suspend, resume exactly once) is #549, built on #54's state enum and written up in
`docs/125 - 127 - Resumable Do.md` §9. **Multi-shot** stays declined. The idea is Koka's and Eff's; the lowering is Xie and Leijen's evidence
passing, specialised: the evidence is a generic parameter, so nothing is boxed and nothing
is dispatched dynamically.

## 1. Rulings this plan implements

The owner accepted every recommendation of the 2026-12-12 triage on #135.

| Ruling | Where it lands |
|---|---|
| 1. **The lift.** Tail-resumptive is lifted now; one-shot is lifted in principle and built only after #54; multi-shot stays declined, because resuming twice copies the frame, which is an implicit clone | `docs/DECLINED.md`, *Effect handlers (resumable)*; §6 |
| 2. **A user effect is not a member of the effect row.** It is a capability Lattice infers and threads, printed in its own list beside the row. The row's alphabet stays closed at seven (doc 86 §5.1) | §3 |
| 3. **No new keyword.** The effect is a `class` whose members are its operations, a handler is an `instance`, the scope is the existing `with`, and a tail-resumptive handler needs no `resume` | §2 |
| 4. **Lowering:** a generic parameter (`impl Log`, static dispatch), never `&dyn`; `&` or `&mut` by mode. Acceptance criterion 1 requires the same optimised IR as passing the capability by hand | §4, §7 |
| 5. Tail-resumptiveness follows from the spelling: an `instance` member returns once. Nothing needs checking until one-shot arrives | §5 |
| 6. **Split.** This ticket: the design, the `DECLINED.md` amendment, tail-resumptive handlers and the bench pair. One-shot and its two diagnostics go to a child blocked on #54 | #549 |

## 2. The surface

```voltaic
class Log
  log : &Self -> String -> ()

data Console

log (c Console) message = println! \-> "{message}"

greet : String -> ()
greet name = log $ format! \-> "hello {name}"

main : ()
main =
  with Console
    greet $ "ada".to_string ()
  ()
```

- **An effect** is a `class` with no parameters and no associated types. Its **operations**
  are its members whose first parameter is the receiver, `&Self` or `&mut Self`. Any such class is an effect the
  moment one of its operations is called bare; until then it is an ordinary trait, so no
  existing program changes meaning (a bare call of a trait method was rustc's `E0425`).
- **An operation is called by its bare name**, with no receiver: `log message`. An
  operation of no arguments is `tick ()`. Only a call is an operation: the same name
  mentioned as a value is left alone, which is what kept `docs/canonical/canonical.vlt`'s
  free `first` (a layout reference beside a `Container` class with a `first` member) from
  reading as one. A top-level function or an `import` of the same
  name wins over the operation, and so does any local binder of the name in the function.
- **A handler** is any value of a type with an instance of the class, written the usual way
  (a receiver pattern, a member block under the type, or an `instance` header). One value
  handles every effect its type has instances of.
- **`with h`**, then the code indented below it, runs that code under the handler `h`. A
  `with` whose next tokens are a name and `=` is still doc 30 §3.3's callback bind, so no
  existing program changes meaning. The handler is any expression; a record literal may
  span lines. An inner handler wins over an outer one for the effects it handles.

The scope is a **block**, not the rest of the enclosing block as the callback bind is,
because a handler that ends where its indentation ends is what makes "which handler answers
this call" a question about indentation alone.

### 2.1 How the parser represents it

`with h` and its body parse as the block they lower to: a block whose first statement binds
the handler to the reserved name `__vlt_with` (`voltaic_ast::HANDLER`), followed by the
body. No `Expr` variant is added, so every analysis that already walks blocks and bindings
— rows, modes, termination, refinements — reads a handler scope as the ordinary code it is,
and Lattice types the handler like any other binding. `Block::handler` recognises the
shape; the formatter prints it back as `with h` (`stmt_text::handler_text`), and the unit
tail rule (plan 55 §1.6) looks through it to the body's own last line.

## 3. What Lattice infers

`crates/voltaic-lattice/vlt/capability.vlt.md`. Ruling 2 is the design constraint: a
capability is **not** a row member. Rows are unified, and the closure of their alphabet is
what keeps that unification decidable; a program declares a finite set of effects, so the
set a function needs is a first-order fixed point over the file's call graph and never
meets unification at all.

1. **Operations**: the receiver members of every parameterless class without associated
   types, less the names a top-level function or an import already takes.
2. **Reaches**: every call of an operation and every mention of a top-level function, by a complete walk
   of each item's body (`walk_expr`), less mentions of a name the function binds anywhere
   (a parameter, a pattern, a lambda parameter, a `for` binder). Conservative on purpose: a
   shadowed name is never mistaken for an operation.
3. **Handlers**: every handler scope, with the type that answers it: Lattice's type for the
   `__vlt_with` binding, else the handler's spelled head (a constructor, a record literal, a
   `Type::new` call, an ascription), else the type of the local it names. The effects it
   handles are the classes that type has instances of in the file.
4. **Needs**: for each top-level function other than `main`, the effects of its reaches that
   no enclosing handler supplies, joined to a fixed point. The innermost handler supplying an
   effect wins.

`voltaic sig` prints the result in its own list, after the row:

```
greet : String -> () ! io needs Log @ name shared
visit : String -> () ! io + mut it needs Log, Tally @ name shared
```

The sidecar's `Judgement` reads it back, and a judgement that gains a need **narrows**: a
caller must now supply something it did not, which `voltaic sig --semver` reports as
breaking.

## 4. The lowering

`crates/voltaic-driver/vlt/effect.vlt.md`, the last pass of `analyse`, after every signature is
written. For `examples/effects.vlt.md`:

| Voltaic | Rust |
|---|---|
| a function that needs `Log` | gains `__vlt_log: &impl Log` as its last parameter |
| a function that needs `Tally`, whose `bump` takes `&mut Self` | gains `__vlt_tally: &mut impl Tally` |
| `log message` inside it | `__vlt_log.log(message)` |
| `greet name` inside a function that needs `Log` | `greet(name, __vlt_log)`; for a `&mut` capability, `visit(name, &mut *__vlt_tally)` |
| `with Console` and its body | `{ let __vlt_with_0 = Console; … }`, and a call inside passes `&__vlt_with_0` |
| `with counter`, a local | no binding: the local is lent in place, `&mut counter`, so it is still the caller's after the scope |

- **`impl Trait` in argument position**, never `&dyn`, is ruling 4: each caller's handler type
  is a monomorphisation, so the operation is a direct call rustc can inline.
- **`&` or `&mut`** is decided per effect by the receivers its operations declare: if any takes
  `&mut Self`, the capability is unique. That is the mode every use of the effect demands,
  which is what doc 94's mode inference would conclude, without a second analysis.
- **A handler binding is `mut` only when a use needs it**, so no `unused_mut` is emitted, and
  its name is `__vlt_with_<n>` with `n` the handler's index in the file: stable under edits
  above it.
- **Every check stays rustc's.** A stateful handler lent in place must be a `mut` local; a
  handler whose instance is missing a member is `VLT0310` as before; an operation called
  with the wrong arguments is rustc's error against the `.vlt`.

## 5. Tail-resumptiveness

A tail-resumptive handler resumes the computation exactly once, immediately, with the
operation's result. An instance member returns exactly once, so every handler written in
this row is tail-resumptive by construction: the operation's return value **is** the
resumption, and there is no `resume` to misuse. There is nothing to check until a handler can
suspend, which is #549's.

That is also why this half needed no runtime representation and the old decline's reason
(clause 2) never applied to it: the continuation of an operation call is the rest of the
caller's own Rust function.

## 6. What stays declined, and why

- **Multi-shot resumption** copies the suspended frame to resume it twice. That is an
  implicit clone (doc 01 §25.1, which the charter reversal kept non-negotiable), and a frame
  holding a `&mut` borrow or a handle has no copy at all. Declined permanently.
- **One-shot** suspension is lifted in principle: its frame is an ordinary state `enum`, which
  is #54's. It is built after #54 lands, by #549, together with the double-`resume` and
  borrow-across-suspension diagnostics.

## 7. Diagnostics

| Code | When |
|---|---|
| `VLT0709` | An operation, or a function that needs an effect, is called where nothing handles it and no capability can be passed: in `main`, a member, a test or a constant. Also a needing function used as a value rather than called (`for_each greet`): the help offers the lambda, whose call is threaded like any other |
| `VLT0710` | A `with` whose handler's type Lattice cannot tell, or whose type has an instance of no effect |

## 8. Not in this row

- **Members, tests and constants take no capability.** Only top-level functions are
  threaded; an operation called inside an instance member is `VLT0709`. An instance member's
  signature is its class's, so a capability parameter there would change the trait.
- **Across files.** Needs are inferred per file and printed in the sidecar, but a function
  imported from another file is not threaded. The sidecar line already carries what an
  importer needs to do it.
- **Copies.** A specialised template copy (plan 105) or an `_async` copy (plan 109) is made
  before this pass runs and is not threaded.
- **The row of an operation call** is what Lattice already computes for a call by that name:
  the rows of the instances of the class in the file, joined. That is an upper bound — `greet`
  reads `io` because `Console`'s `log` prints — and it is the safe direction for
  `voltaic sig --deny`. A receiver mutation reads as `mut it` in the caller's row; making an
  operation contribute only its handler's effects at the handler's scope is a later refinement.
- **Generic effects** (`class Reader t`) are not effects in this row: a class with parameters
  is never one.

## 9. Evidence

- `examples/effects.vlt.md`, with `tests/golden/effects.vrs` and `examples/effects.stdout`: two
  effects, one stateful, a constructor handler, a record handler, a local lent in place,
  nested scopes, an inner handler winning, needs inferred through a loop.
- `benchmarks/pairs/effect_handler` and `benchmarks/pairs/effect_state`: each compiles to
  **the same optimised LLVM IR** as the program with the capability passed by hand
  (`crates/voltaic-bench/tests/zero_cost.rs`), for a shared capability with a constructor
  handler and for a unique one lent in place. This is acceptance criterion 1.
- `crates/voltaic-cli/tests/ui/effect_unhandled.vlt.md`, `effect_value.vlt`,
  `effect_in_member.vlt` (`VLT0709`) and `effect_handler_shape.vlt` (`VLT0710`).
- `tree-sitter-voltaic/test/corpus/handlers.txt`: `with h` beside the callback bind.

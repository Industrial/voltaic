# 115 — Plan 117: Kinds beyond one argument

Industrial/voltaic#136: *constructor variables of kinds beyond `* -> *` are admitted and
specialised away exactly as `Monad m` is, so rustc never sees a variable of higher kind.*
Haskell's `Bifunctor` and higher-kinded data are where the idea comes from. Doc 103 (plan 105)
is the machinery this extends: Lattice records the constructor each use is at, and the driver's
`specialise` pass copies a template once per constructor and erases the class.

## 1. The owner's rulings (2026-12-12)

The 2026-12-12 triage was accepted as written, with one clarification on Q5.

| | Ruling | Where |
|---|---|---|
| 1 | Admit `* -> * -> *` first, for classes and templates (`Bifunctor`); admit `(* -> *) -> *` (higher-kinded data) second; every other kind stays declined, and `docs/DECLINED.md`'s *Kinds beyond `* -> *`* row is amended to name the two admitted kinds. | §2, §3, §5, §6 |
| 2 | No kind annotations. Kinds are inferred from use, and a variable whose kind cannot be decided is `VLT0129` with a new message that asks for a use that settles it. | §2 |
| 3 | Termination reuses `VLT0132`'s bound unchanged for both kinds. | §4 |
| 4 | A specialised struct gets a readable name, not a `__vlt_` one: `User Option` is `UserOption`, `User Vec` is `UserVec`. A clash with a user type is a diagnostic, as N1 (doc 103 §10.5) is for functions. | §5.2 |
| 5 | No built-in `Id`. A synonym `type Id a = a` may stand in a constructor position, the specialiser expands it, and `User Id` emits `UserId` (the owner chose `UserId` over `User`). | §5.3 |
| 6 | Two PRs. The first: this document, the `DECLINED.md` amendment, `* -> * -> *`, and a `Bifunctor` bench pair. The second: higher-kinded data, a seed refresh if its surface needs one, #83's copy-size entry and the collision `ui/` cases. | §7 |

## 2. Kinds are still arity, and they are read from use

Doc 103 §2.1 made a kind an **arity**: a class parameter applied as `m<a>` is `* -> *`. Lattice's
`Ty::Apply { head, args }` and `unify_applied` never assumed the arity was one — unifying
`Apply { p, [a, c] }` with `Con { Result, [b0, b1, rest…] }` binds `p ↦ Con { Result, rest }`,
`a ~ b0` and `c ~ b1` (`crates/voltaic-lattice/vlt/unify.vlt.md`, `unify_applied`). The applied
arguments fill the constructor's **first** type arguments, in order, which is doc 103 §2.1's
convention extended by one. So the one place arity one was enforced was the kind check,
`crates/voltaic-lattice/vlt/kind.vlt.md`, and that is the place this plan changes.

**A class's kind is the number of arguments its members apply its parameter to.** `kind::class_arity`
collects every applied use of the parameter across the members' written signatures:

- every use applies it to one argument: `* -> *`, as before;
- every use applies it to two: `* -> * -> *`;
- every use applies it to three or more: refused, `VLT0129` *"`P` is applied to more than two
  arguments, and a constructor variable takes one argument or two"* — the kinds ruling 1
  keeps declined;
- the members disagree: **undecided**, `VLT0129` *"the kind of `P` is not settled: it is applied
  to one argument in one place and to two in another, and a use that settles it writes the
  same number everywhere"*.

A template's constructor variable takes its kind from the class that bounds it. Two bounds of
different kinds on one variable (`Monad m, Bifunctor m =>`) are the same undecided case, raised
at the signature. A use inside the template at another arity is `VLT0129` naming the expected
kind: the existing *"of one argument, and is applied here to more than one"* for `* -> *`,
unchanged so every existing `.stderr` keeps its text, and *"of two arguments, and is applied
here to another number"* for `* -> * -> *`.

This is complete for the admitted fragment without annotations, which is what ruling 2 asks:
a class parameter is higher-kinded only when some member applies it (doc 103 §2.2), so every
higher-kinded parameter has at least one applied use, and the only way not to know its arity is
for the uses to disagree — and that is the undecided diagnostic, never a guess. No new syntax is
added, so the generation-2 seed parses everything here unchanged and slice 1 needs no seed
refresh.

## 3. `* -> * -> *`: a class whose instances are copied, not read

A `* -> *` class is a **lowering oracle** (doc 103 §4): its instance's `bind` and `pure` say how
a `do` is written, and its other members are refused. That cannot carry over. A bifunctor has
no `do`, no `bind` and no `pure`; `bimap` is the whole class, and its body is the only thing that
says what it does.

So an instance of a `* -> * -> *` class is read as **bodies to copy**. `lowering::oracles` gives
it `Lowering::Copied`, needs no `#[voltaic::lowering]` attribute, and refuses a member the
class does not declare (`VLT0131`). Every member of every such instance becomes a template of
its own, fixed at that instance's constructor (`lowering::copied_members`, read by `specialise::templates_of`): its signature is
the class member's, already substituted at the instance by `annotate`'s `at_instance` exactly as
a `* -> *` instance's members are, and its clauses are the instance's.

A call of a member is then a pair like any template call, and the worklist copies it:

```
class Bifunctor p
  bimap : (a -> b) -> (c -> d) -> p a c -> p b d

instance Bifunctor Result
  bimap f _g (Ok a) = Ok $ f a
  bimap _f g (Err e) = Err $ g e
```

```rust
fn __vlt_bimap_result<A, B, C, D>(f: impl Fn(A) -> B, _g: impl Fn(C) -> D, __vlt_a2: Result<A, C>) -> Result<B, D> {
    match (f, _g, __vlt_a2) {
        (f, _g, Ok(a)) => Ok(f(a)),
        (_f, g, Err(e)) => Err(g(e)),
    }
}
```

A template over the class (`widened : Bifunctor p => p u8 u8 -> p u16 u16`) is copied per
constructor as doc 103 §3 already does, and the `bimap` inside the copy resolves through the
class bound, so `__vlt_widened_result` calls `__vlt_bimap_result`. An instance's remaining
arguments — `t` in `instance Bifunctor (Tagged t)` — stay generics of every copy, as `e` in
`Monad (Result e)` does. The class, its instances and its templates are erased; the copies are
placed after the instance they came from, so the instance's comments move onto the first copy
(doc 103 §3.4).

Copies are named `__vlt_<member>_<constructor>`, the template naming of doc 103 §3.3, and
checked injective by N1's `collisions` like every other copy. They are private helpers no reader
calls by name, which is why ruling 4's readable names apply to structs (§5.2) and not to them.

A `do` at a constructor whose only instance is a `* -> * -> *` one is `VLT0130`: that class has
no bind to write it with. A `* -> * -> *` class may declare a member named `bind` or `pure`, and
it is copied like any other member, but a `do` is never resolved through one.

**The zero-cost claim.** `benchmarks/pairs/specialised_bifunctor` asserts identical optimised IR
between `widened r = bimap (\a -> …) (\e -> e.len ()) r` and the hand-written copy, and
`benchmarks/flat/specialised_bifunctor.rs`, which is `r.map(…).map_err(…)` with no helper at all,
is gated to identical **machine code** (`zero_cost.rs`, #84's gate). Against the flat twin the IR
differs only by the inliner's alias-scope metadata and an inlined block's label, as doc 103 §10.2
found for `specialised_try`; the comparison was not weakened to admit it.

## 4. Termination

Ruling 3: `VLT0132`'s bound is reused unchanged. Every copy is made at a ground constructor and
the worklist stops at `MAX_PAIRS` (64) pairs from one root, so polymorphic recursion over a
`* -> * -> *` variable — a template that calls itself at `p (p a c) c` — is refused exactly as it
is over `m`. A member copy is a pair like any other, so a member that calls itself at another
constructor is bounded by the same count. For higher-kinded data (§5) the wrappers a type is
instantiated at are the ones the program writes down, a finite set, and every specialisation of
the type is a pair in the same worklist, so the same bound covers it with no second number to
explain.

## 5. `(* -> *) -> *`: higher-kinded data (slice 2)

Designed before slice 1 and implemented by slice 2 as written, except where §9 says otherwise.

### 5.1 What is admitted

```
data User
  name  (f String)
  email (f String)
```

A `data` declaration's type parameters are the type variables of its fields (`data T a b` would
declare tuple fields, not parameters), so `f` is `User`'s one parameter. Applied in a field
(`f String`) it has kind `* -> *`, so `User` has kind
`(* -> *) -> *`. Doc 103 §2.4 refuses this today as `VLT0129` *"a field cannot hold the type
constructor"* (`KindFault::FieldEscape`), and slice 2 lifts exactly that refusal for a parameter
every use of which applies it to one argument. Kind inference is §2's: the fields are the uses,
and a parameter applied to one argument in one field and used bare or at two in another is the
undecided case.

### 5.2 Naming, and the clash diagnostic

A use `User Option` is one plain struct per wrapper, named by joining the type's name and the
wrapper's: `UserOption`, `UserVec`, with `name: Option<String>`. Ruling 4 chose readable names
because the `.vrs` is a human-facing artifact and a struct's name appears in rustc's errors and
in rustdoc. A joined name that is already a type of the file, or that two different
instantiations would both spell, is refused at the use that made the second one, as N1 is for
function copies; the fixtures are `tests/ui/` cases in slice 2. The refusal is `VLT0166`
rather than `VLT0129`, because a name clash is not a kind fault (§9).

### 5.3 The identity wrapper

There is no built-in `Id` (doc 86 §7.4: no prelude). An author writes `type Id a = a`, a synonym
may stand in a constructor position, and the specialiser expands it, so `User Id` is
`UserId { name: String, … }` — the draft/final case with no wrapper at all. The owner chose
`UserId` over reusing `User` itself, so every instantiation is named the same way.

### 5.4 What slice 2 carries

The parser already reads `f String` as a field type, and Lattice reads it as an application under
its bound, so the surface may need no new syntax; if it does, the PR brings its own
`seed/voltaic-g2.wasm` refresh. #83's copy-size report (`docs/COPY_SIZE.md`) gains a row per
specialised struct. A draft/final fixture with goldens is the acceptance test.

## 6. What stays declined

Every kind but `*`, `* -> *`, `* -> * -> *` and `(* -> *) -> *`: a variable applied to three
arguments, a constructor taking a two-argument constructor, a constructor variable inside a
constructor variable. Each is `VLT0129`. Higher rank is untouched: a template is still copied
only in call position, and naming one as a value is still `VLT0130` (doc 103 §2.4). `docs/DECLINED.md`
records the amended row and the lift.

## 7. Slices

| Slice | PR | Contents | Gate |
|---|---|---|---|
| 1 | this one | this document; `DECLINED.md`; kind inference (`kind.vlt`); copied instances and member copies (`lowering.vlt`, `specialise.vlt`); the run, driver, lattice and `ui/` fixtures; the `Bifunctor` bench pair and flat twin | `moon run :check :lint :test` in CI; the bench pair |
| 2 | next | higher-kinded data (§5): the field-escape lift, struct specialisation and naming, `type Id a = a`, the clash diagnostic, #83's copy-size entry, the draft/final goldens, a seed refresh if needed | the same, plus the goldens and `COPY_SIZE.md` |

## 8. Result of slice 1

`bimap` over `Result` and over a user type with a remaining argument, called directly and
through a template that calls a template, runs and prints what the hand-written Rust prints
(`crates/voltaic-cli/tests/run/specialised_bifunctor.vlt.md`). The bench pair holds at the IR and
machine-code levels. A class whose members disagree on its parameter's arity, a parameter
applied to three arguments, and a template whose variable is bounded by classes of two kinds are
each `VLT0129` with the new messages (`tests/ui/kind_undecided`, `tests/ui/kind_beyond`), and
polymorphic recursion over a two-argument constructor is `VLT0132`
(`tests/ui/polymorphic_recursion_two`). `docs/COPY_SIZE.md` (#83) counts each member of a
`* -> * -> *` instance as a template, so `bimap`'s copies are measured beside `widened`'s; the
specialised-struct entry is slice 2's. No existing `.stderr`, golden or run expectation
changed, apart from `VLT0129`'s help text, which now names both admitted arities.

Two limits found along the way, neither new and neither fixed here:

- A data type's generics are inferred from its fields in order of first appearance, so the
  first-arguments convention of doc 103 §2.1 constrains how a `* -> * -> *` instance's type is
  declared: `data Tagged = Value a | Failed b | Note t` is `Tagged<A, B, T>`, while
  `= Value a t | Failed b t` is `Tagged<A, T, B>`, and its copy would fill `T` where `B` was
  meant — rustc's type error, never a different program. (`data T a b = …` is not a parameter
  list: it declares `T`'s tuple fields as well as its variants.)
- A remaining argument that is a reference, as in `Result u8 &str` or `Tagged u8 u8 &str`,
  leaves the call's constructor unresolved, so it is `VLT0130`. That is true at
  `instance Monad (Result e)` on `main` too, so it is Lattice's reading of a reference argument
  and not this plan's; the fixtures use owned types.

## 9. Result of slice 2

`examples/wrapped_data.vlt.md` is the draft/final case: `data User` with `name (f String)` fields,
`finalise : User Option -> Option (User Id)` and `entries : User Vec -> usize`. It emits three
plain structs, `UserOption`, `UserId` and `UserVec`, and no trait, no generic over a
constructor and no `Id` (`tests/golden/wrapped_data.vrs`). `crates/voltaic-cli/tests/run/wrapped_data_positions.vlt.md`
adds a data type that keeps a second parameter (`Row Vec u8` is `RowVec<u8>`), a synonym whose
body wraps its parameter (`type Twice a = (a, a)`), and a record built as a call's argument and
as a return value.

**What was built.**

- **The kind check** (`kind.vlt`, `check_fields`) admits a parameter of a one-constructor record
  whose every use in the fields applies it to one argument. A bare use beside an applied one is
  `VLT0129` *"is a type constructor, not a type, and needs its argument"*, a use at two arguments
  beside one at one is the undecided message, and every other data shape keeps doc 103 §2.4's
  *"a field cannot hold the type constructor"* — an enum over a constructor would emit one enum
  per wrapper whose variants collide under doc 18 §2.4's `use <Enum>::*`, so it stays declined.
- **A synonym with parameters**, `type Id a = a`, is new surface: the parser reads lowercase
  names after the alias's name, the emitter writes `type Id<A> = A;`, and the formatter keeps
  the spelling. The generation-2 seed is not affected, because no `.vlt` of the compiler uses
  the form. The tree-sitter grammar reads it, and reads a field `name (f String)`, which looked
  exactly like a receiver pattern and failed the examples sweep until the field took that node
  (`tree-sitter-voltaic/test/corpus/wrapped_data.txt`).
- **Lattice** records each record literal's type (`Store::records`), types a field read through
  the receiver's arguments for a data type over a constructor (`Declarations::field_at`, so
  `draft.name` is `Option<String>` when `draft` is `User<Option>`), expands a synonym with
  parameters, and types the prelude constructors in a file that declares such a data type, so
  `Some $ User { name, email }` takes its wrapper from the function's return. A field's own
  value does **not** fix the wrapper: `(n, n)` against `f u8` would otherwise bind `f` to the
  tuple constructor, which is right for `(,)` and wrong for `Twice`, so a literal's wrapper
  comes from what is expected of it — an ascription, a parameter, a return.
- **The driver's `wrapped` pass** runs after `specialise`. It respells every written type
  `User<X, …>` as `UserX<…>` (signatures, fields, aliases, constants, bindings, ascriptions,
  casts and lambda parameters), renames each record literal's head from Lattice's answer, and
  replaces the declaration with one struct per wrapper, in the order of first use. A wrapper
  that is a synonym is expanded into the fields, and a synonym only used as a wrapper is
  erased, its comments moved onto the next item. The first struct keeps the declaration's
  comments; the others keep its attributes.

**Diagnostics.** `VLT0166` is a struct-name clash: a joined name that is already a type of the
file (`tests/ui/wrapped_name_clash.vlt`), or one two wrappers both spell, as `User Option` and
`User option::Option` do (`tests/ui/wrapped_two_spellings.vlt`). `VLT0167` is a record whose
wrapper nothing fixes (`tests/ui/wrapped_unresolved.vlt`). A type given where the wrapper
belongs, `User u8`, and the mixed field uses above are `VLT0129`
(`tests/ui/wrapped_kind_mixed.vlt`). The two new codes are separate from `VLT0129` because
neither is a fault in a kind, and `VLT0129`'s help now says a field may hold a constructor
variable applied to one argument.

**Code size.** `docs/COPY_SIZE.md` gains a *Specialised structs* table, one row per data type
over a constructor in the run and law corpora, with its structs' lines and bytes.

**Limits, none of them silent.**

- A **pattern** that names the type, `User { name, .. }`, is respelled as the copy its
  scrutinee has (#577). Lattice's `bind_pattern` unifies the scrutinee with the record's
  instantiated shape in a file that declares such a data type, and records the shape under the
  pattern's span in `Store::records`, beside the record literals; the `wrapped` pass renames a
  pattern's head from it in `match` arms, `let` bindings, `if`/ladder conditions. A function
  parameter pattern is still not reached, and a scrutinee whose wrapper nothing fixes keeps its
  head, which is rustc's `E0422`. `tests/run/wrapped_data_pattern.vlt` covers an arm and a `let`.
- A copy is named for the **last segment** of its wrapper's path, so two paths ending in the
  same name clash (`VLT0166`) rather than being told apart.
- The structs are specialised **per file**, like templates before #79: a `User Option` written
  in another file names a `UserOption` that file must declare itself.
- A wrapper that only a field's value could fix is `VLT0167`; writing the type is the fix.

# Voltaic reference: 1.2 Items

Section `items` of the Voltaic language reference, `docs/GRAMMAR.md` §1.2 Items. `voltaic_reference` with no `section` lists every section. Generated from `docs/GRAMMAR.md` §1, `examples/` and the diagnostic code table by `crates/voltaic-mcp/tests/reference.rs`; do not edit it by hand. Regenerate with `VOLTAIC_UPDATE=1 cargo test -p voltaic-mcp --test reference`.

A grade of `PASSTHROUGH` means the Rust construct is written unchanged; `SUGARED` means it is reached through a different spelling, given in the note.

## Constructs that work

| Construct | Grade | Evidence and note |
|---|---|---|
| Functions | `SUGARED` | `examples/hello.vlt.md`, `examples/inferred.vlt.md` — one or more equations, not `fn name(a: T)`. The signature line above them is **optional** since row 99 wave 1: without one, Lattice infers the signature and the emitter writes it into the Rust (`examples/inferred.vlt.md`); with one, it pins what is written. A `main` (or any function) whose body ends in a statement needs no signature and no closing `()` line: the block is `()` (#508, doc 139 §5; `crates/voltaic-cli/tests/run/statement_tail.vlt.md`) |
| `const fn` | `SUGARED` | **Batch 10 retires** the written `const` marker, wherever the inference writes it back (#521), as `VLT0118`. `examples/constants.vlt.md` — marker inside the `::` run |
| `const fn` inferred | `SUGARED` | `crates/voltaic-cli/tests/run/const_fn_inferred.vlt.md` — #521, doc 140 §10. A private free function whose row is empty, whose parameters and result are written primitive types and whose body is const-evaluable is emitted `const fn`; a published one is not (`crates/voltaic-cli/tests/run/const_fn_published.vlt.md`, doc 140 Q-F), nor one that fails the rule (`crates/voltaic-cli/tests/run/const_fn_ineligible.vlt.md`). The `migrate4/const` rewrite deletes a written `const` the inference restores |
| `async fn` | `SUGARED` | **Batch 10 retires** the written `async` marker, wherever the inference writes it back (#520), as `VLT0118`; `@async` marks what it cannot infer. `examples/async.vlt.md` — likewise; plan 39 |
| `async` inferred, `@async` | `SUGARED` | `crates/voltaic-cli/tests/run/async_inferred.vlt.md`, `crates/voltaic-cli/tests/run/async_block_deferred.vlt.md` — #520, doc 140 §9. A free function that awaits a call to an async function of its file is emitted `async fn`; `@async` above a signature marks one that awaits nothing, and above a binding a block that is a future value. The `migrate4/async` rewrite deletes a written `async` the inference restores |
| `extern "C" fn` (export) | `SUGARED` | `examples/extern_export.vlt.md`, `examples/extern_export_v4.vlt.md` — issue #44, regraded from `UNREACHABLE`. **Kept in Voltaic 4** as a contextual marker, read only when a string literal follows it (doc 141 §13 Q8, ruled), so an exported function keeps its Voltaic body; `unsafe extern "C"` moves to a `rust` block with the other `unsafe` rows (#524). `extern "C"` is a marker inside the `::` run, after `const`, `async` and `unsafe` in Rust's qualifier order: `callme : extern "C" i32 -> i32` emits `extern "C" fn callme(…)`. The ABI is any string and is copied through. `#[unsafe(no_mangle)]` above the signature keeps the symbol's name, as for any attribute. Plan 45 had shipped only the *import* direction, the `extern` block |
| Structs (braced) | `SUGARED` | `examples/data.vlt.md` — one constructor named for the type is a `struct` (doc 18 §2.4) |
| Tuple structs | `SUGARED` | **Batch 10 retires** `newtype` (#522), as `VLT0118`. `examples/data.vlt.md`, `crates/voltaic-cli/tests/migrate4/newtype/declarations.migrated.vlt.md` — `newtype`, and a constructor with positional fields. 4.0 (#522, doc 141 §3): `newtype` merges into `data`, and a one-field `data` under `@repr transparent` makes the layout promise `newtype` made; `newtype` still builds in the window and `migrate4/newtype` respells it |
| Unit structs | `SUGARED` | `examples/data.vlt.md` — `data Marker = Marker` |
| Enums, variants, discriminants | `SUGARED` | `examples/data.vlt.md` — anything other than one self-named constructor is an `enum` |
| Typestate: state-indexed types | `SUGARED` | `examples/typestate.vlt.md` — #142, on the owner's rulings of 2026-12-12. `@states data DoorState = Open \| Closed` declares the states: one zero-sized `struct` per constructor, carrying the declaration's derives, and a **sealed** trait `DoorState` that they implement, so no other crate can add a state. `data DoorState s => Door s` is a record indexed by the state: `struct Door<S: DoorState>` with a private `__vlt_s: std::marker::PhantomData<S>` field, which the emitter adds to every `Door { … }` literal and every `Door { … }` pattern (as `..`) in the file, so the author never writes it. The use-site spelling is `Door Open` (#321 row 11d). A member under the type is generic over the state, `impl<S: DoorState> Door<S>`; a block headed `Door Open` holds the members of that state, `impl Door<Open>` (#320's members, one block per state). Every `impl` of `Door` with a variable state gets the bound. Voltaic adds no state check: a call in the wrong state is rustc's `E0599`, reported against the `.vlt` with help naming the block the member is written under (`crates/voltaic-cli/tests/check/wrong_state.vlt.md`). A constructor of a `@states` declaration with fields, a field under a state block, and a state-indexed type that is not one record are each `VLT0142` (`crates/voltaic-cli/tests/ui/typestate_field.vlt.md` and its two `typestate_` neighbours). The literal and pattern fill-in is per file: a `Door` built in another file must go through a function of this one |
| Open records | `SUGARED` | `crates/voltaic-cli/tests/run/open_record_lowerings.vlt.md` — #143. `&{ name String .. }` takes any record with those fields, through a generated trait, or copied per record when a field moves out. A missing field is `VLT0311` |
| Ranged integers | `SUGARED` | `examples/ranged.vlt.md` — #156, on the owner's rulings of 2026-12-09 (the spelling) and 2026-12-12. `data Percent = 0..=100` declares a `#[repr(transparent)]` newtype over the smallest integer that holds the range, unsigned when the lower bound is at least 0 (`0..=100` is `u8`, `-1..=1` is `i8`); a type after the range picks it instead, as in `data Port = 1..=65535 u16`. The field is private. The type gets `const fn new(value: u8) -> Option<Percent>`, which matches the value against the range, `const fn get(self) -> u8`, and `From<Percent> for u8`, and no operators: arithmetic is on `get`, and the result comes back through `new`. A literal Lattice infers to be a `Percent` is compared with the bounds where it is written, without a solver, and becomes `const { Percent::new(50).unwrap() }`, so rustc checks it again; one outside the range is `VLT0805`. An empty range, a bound that is not a decimal integer, and a written type that is not an integer type or cannot hold the range are `VLT0156`. The bounds are a refinement hypothesis about a `Percent` parameter `p`, read as `p.get ()` or `p.0`, and about the binder on the `Some` branch of `Percent::new` (`tests/refine/ranged_percent.vlt.md`); the sidecar publishes `Percent refines it.0 >= 0 and it.0 <= 100 by Percent::new`. Literals are checked only for a ranged type declared in the same file, and only where Lattice reaches them; anywhere else the literal stays an integer and rustc reports `E0308` |
| Type aliases | `PASSTHROUGH` | `examples/generic.vlt.md` — `type` and the type verbatim. A top-level alias may take lowercase parameters, `type Id a = a` (`examples/wrapped_data.vlt.md`, #136): it emits `type Id<A> = A;`, and one used only as a data type's wrapper is expanded into the fields and erased (doc 115 §5.3) |
| Generic type aliases | `SUGARED` | `crates/voltaic-cli/tests/run/generic_alias.vlt.md` — #20 Q1, ruled by the owner: the parameters follow the name, `type Thunk v = Box (dyn Fn() -> v)`, and it emits `type Thunk<V> = Box<dyn Fn() -> V>;`. Rust's `type Thunk<V>` is `VLT0118` like every other `<…>` argument list (#313). The Voltaic-style arrow inside a `dyn Fn` (`Fn (Wrap v) -> v`) is still `VLT0136`; write the Rust form `Fn(..)` |
| A prefix operator after a callee | `SUGARED` | `crates/voltaic-cli/tests/lint/prefix_after_callee.vlt.md` — #15 Q1, ruled by the owner: `callee -b` and `callee *b` keep the **binary** reading, because reading them as a call would be type-directed and the parser has no types. `VLT1005` warns when the left operand is a function declared in the file that takes an argument, or a method of the file that does, or one of a short list of std methods that take one (`push`, `max`, `pow`, …), and the help says `did you mean `(*b)`?`. It is a token-level check: a callee it cannot recognise stays silent and rustc answers |
| A bare nullary name is a call | `SUGARED` | `crates/voltaic-driver/tests/nullary_imported/vlt/caller.vlt.md` — #20 Q2, ruled by the owner (doc 93 §10.7): a mention of a function that takes no arguments is its call, `twice modules` is `twice(modules())`. In one file the emitter knows the arity; across files the driver reads it from the sibling `.vlt.sig` (or a workspace crate's) with the reader #558 added, so an imported nullary name is a call too. A name whose arity is not published stays a value, an `@lazy` binding keeps its own read, and an all-capitals name is a constant. An explicit `modules ()` is unchanged |
| A list after a leading-dot method | `SUGARED` | `crates/voltaic-cli/tests/run/leading_dot_list_argument.vlt`, `tree-sitter-voltaic/test/corpus/leading_dot_list_argument.txt` — #15 Q2, ruled by the owner: after a head that begins with `.`, a spaced `[` opens a list argument, `.extend [1, 2, 3] v` is `v.extend([1, 2, 3])`. A spaced list of two or more items after `recv.method` is that method's argument too (#638, `crates/voltaic-cli/tests/run/method_list_argument.vlt.md`): `s.trim_start_matches ['&', '*']`, on one line or on a chain's continuation line, which was `VLT0101` at the comma. Every other head keeps indexing, and so does one bracketed expression after a field, so `v [0]` and `p.xs [0]` are `v[0]` and `p.xs[0]`. The test is syntactic and needs no types. **`voltaic fmt` writes one spelling for all of them: receiver first, the list in parentheses, `v.extend ([1, 2, 3])`** (#668, `crates/voltaic-fmt/tests/fmt/rewrites/list_argument.vlt`). The bare list is accepted on input; the parenthesised form is canonical because it is the only one that reads the same for a one-item list. After a leading-dot method the receiver is the last argument, so a spaced `()` there is refused as `VLT0115`: `.f [a, b] s.trim ()` would make `()` the receiver (`crates/voltaic-cli/tests/ui/unit_receiver.vlt.md`). Tree-sitter reads a juxtaposition run flat, so the grammar needed no change |
| Data over a type constructor | `SUGARED` | `examples/wrapped_data.vlt.md`, `crates/voltaic-cli/tests/run/wrapped_data_positions.vlt.md` — #136, doc 115 §5 and §9. **Rust has no higher-kinded type**, so `data User` with `name (f String)` fields, kind `(* -> *) -> *`, is never emitted: each use is one plain struct named by joining the names, `User Option` as `UserOption` with `name: Option<String>`, `User Vec` as `UserVec`, and `User Id` as `UserId` with plain `String` fields through a user's `type Id a = a`. Remaining parameters stay generics, `Row Vec u8` as `RowVec<u8>`. A record literal takes its struct from what Lattice expects of it. One-constructor records only. A joined name already taken, or spelled by two wrappers, is `VLT0166`; a record whose wrapper nothing fixes is `VLT0167`; a field using the parameter bare or at another arity, or a type given as the wrapper, is `VLT0129`. A pattern naming the type is not respelled and reaches rustc |
| `const` items | `SUGARED` | `examples/constants.vlt.md`; `examples/const_eval.vlt.md` — #150: a comprehension or fold in the value lowers to index loops in a block, for rustc to evaluate; what a `const fn` cannot run is `VLT0145` |
| A module-scope value `NAME : T = v` | `SUGARED` | `crates/voltaic-cli/tests/run/const_value.vlt.md` — #521, doc 140 §10.1. Type and value on one line with no `const`, emitted `const` (`pub const` when published). A value whose row is not empty is `VLT0150` (`crates/voltaic-cli/tests/ui/module_value_not_const.vlt.md`), and an interior-mutable type is refused rather than made a fresh value per use (`crates/voltaic-cli/tests/ui/module_value_interior.vlt.md`) |
| Traits | `SUGARED` | `examples/class.vlt.md` — `class`, with default bodies, associated types and consts, supertraits |
| Generic traits | `SUGARED` | `examples/receiver.vlt.md` — `class Scale t` is `trait Scale<T>`, plan 67 leaf 2. Unreachable until then: the head's one slot named the *implementing* type, so a second lowercase name became a **method** generic and rustc answered `E0049` (plan 67 §1.4). `crates/voltaic-cli/tests/check/generic_class.vlt.md` is the program that used to |
| Impls, inherent and trait | `SUGARED` | **Batch 10 retires** the `instance` header, for a type the file declares and as the head of a top-level block (#523, #530), as `VLT0118`; the keyword itself stays (doc 138 Q20). `examples/class.vlt.md`, `crates/voltaic-cli/tests/run/class_block_foreign.vlt.md`, `crates/voltaic-cli/tests/run/self_block_attribute.vlt.md` — 4.0 (#523, doc 141 §4, same-file case): an instance is a class block under its type, which may name a foreign class (`std.fmt.Display`) or be a `Self` block carrying an attribute for the inherent impl; a top-level class block for a type the file declares is `VLT0148`, and for a type declared elsewhere (another file or crate, a foreign type, a type constructor) it is the instance, `instance` with the word deleted (#530, `crates/voltaic-cli/tests/cross_file_features.rs`); `instance` still builds in the window (`migrate4/headers` moves a same-file one under its type). In 3.x: **receiver patterns** for a class declared in Voltaic and for an inherent impl: `area (it Square) = …` is a member of `Square`'s impl of the class above that requires `area`, or of its inherent impl when no class does (the row *Receiver patterns*). Plan 98 deleted the `instance` header for those two (#31, regraded 2026-12-07); a remaining one is `VLT0118`. The header stays for a foreign trait (`instance std::fmt::Display Square` in the same file), a multi-parameter or `* -> *` class, an `unsafe` impl, and a constrained or attributed block |
| Two impls of one trait for one type | `SUGARED` | **Batch 10 retires** `instance Scale f64 Meters` (#523), as `VLT0118`. `examples/receiver.vlt.md`, `crates/voltaic-cli/tests/run/class_block_multi.vlt.md` — 4.0 (#523): `Scale f64` and `Scale u32` blocks under `data Meters`, the 3.x head without its last name. In 3.x: `instance Scale f64 Meters` and `instance Scale u32 Meters`, which is `impl From<T>`'s shape. The **last** name in the head is the implementing type (plan 67 §9 decision 3), so the head reads in the same order as the `impl Scale<f64> for Meters` it becomes |
| Blanket impls | `SUGARED` | **Batch 10 retires** `instance given <T: …> C T` (#523), as `VLT0118`; its 4.0 spelling is open, #782. `examples/binder.vlt.md` — two spellings since plan 98 leaf 4: a class-constraint receiver, `describe (s impl Display) = …`, is `impl<S: Display> Describe for S` (`crates/voltaic-cli/tests/run/receiver_blanket.vlt.md`), and the header form keeps the verbatim binder: `instance given <T: Display> Describe T` emits `impl<T: Display> Describe for T`, plan 84 leaf 4. Closed 2026-11-11. Through `=>` it is still unreachable and the cause is plan 67 leaf 3's: `instance Display t => Describe t` emits `impl Describe for t`, with a lowercase target rustc rejects, because `TypeApp::vars` reads the *arguments* and a bare variable is the head — so the generic list comes out empty and the bound goes with it. That is a **synthesis** failure rather than a type one, which is why writing the list verbatim is the whole fix and `TypeApp` needed no change |
| Higher-kinded classes | `SUGARED` | `crates/voltaic-cli/tests/run/specialised_option.vlt.md`, `crates/voltaic-cli/tests/run/template_positions.vlt.md` — plan 105, doc 103. **Rust has no higher-kinded type**: a trait can quantify over `Option<T>` and never over `Option` itself. A `class` whose one parameter is applied in its members (`pure : a -> m a`) is therefore a **shape** and emits no trait, and a function bounded by it (`both : Monad m => m<a> -> m<b> -> m<(a, b)>`) is a **template**: copied once per constructor it is called at, as `__vlt_both_option` or `__vlt_both_result`, with the template itself erased. What rustc sees is ordinary monomorphic functions, checked as written. A copy is solved again, so a template it calls is copied at the same constructor, and a call may sit in a binding's value, a macro argument, a lambda or a pattern row. Only `* -> *` and `* -> * -> *` are admitted, read from how the members apply the parameter, and the applied arguments fill the constructor's first type arguments; any other application of a class parameter, or members that disagree on its arity, is `VLT0129`, a call whose constructor Lattice cannot compute is `VLT0130`, and polymorphic recursion over `m` is `VLT0132`. A class over `* -> * -> *` constructors (`class Bifunctor p` with `p a c`, doc 115, `crates/voltaic-cli/tests/run/specialised_bifunctor.vlt.md`) is not a lowering oracle: each member of each instance is copied once per constructor it is called at, as `__vlt_bimap_result`, and the instance needs no `voltaic::lowering` attribute. Templates crossed files at #79 (doc 103 §6.6): an `import crate::a::both` copies `a.vlt`'s published template in the caller (`crates/voltaic-cli/tests/cross_file_template.rs`), and a template naming an unpublished item of its home file is `VLT0135`; across crates is still to come. An instance over `Iterator` (`crates/voltaic-cli/tests/run/iterator_instance.vlt.md`, doc 103 §6.4) writes `m<x>` as `impl Iterator<Item = X>`, and under `closure, repeated` a row whose source is a name bound outside the closure that runs it is `VLT0134`. A `parameter` instance (`crates/voltaic-cli/tests/run/parameter_state.vlt.md`, doc 103 §6.3) is never a Rust type: a function returning it takes the state as its last parameter, and a stateful value outside a `do` row, a tail or a call given the state is `VLT0133`. Under `closure, static` (`crates/voltaic-cli/tests/run/effect_instance.vlt.md`, doc 103 §6.5, for id_effect's `Effect`) a written non-`'static` borrow used after the first row is `VLT0134` too, and no template is copied. An instance over `Future` (`crates/voltaic-cli/tests/run/future_instance.vlt.md`, doc 103 §6.7) makes a tail `do` an `async fn` and any other `do` an `async move` block |
| Instances over a type constructor, `instance C (T a)` | `SUGARED` | **Batch 10 retires** the `instance` word (#530), as `VLT0118`; a constructor instance for a type the same file declares has no 4.0 home yet, #779. `crates/voltaic-cli/tests/run/specialised_result.vlt.md` — `instance Monad (Result e)`, plan 105. The parenthesised target is a constructor and its **remaining** arguments, so `m x` means `Result<x, e>` and `e` stays a Rust generic on each copy: the call at `Result<_, String>` and the one at `Result<_, ParseIntError>` share one `__vlt_both_result`. `instance Monad Option` is the case with none. The instance emits no `impl` — its `bind` and `pure` are the lowering, read and inlined — so it is erased, and its comments move to the next item kept (`crates/voltaic-cli/tests/run/erased_comments.vlt`). An instance argument named like a template's type variable is `VLT0129` |
| Receiver patterns | `SUGARED` | `crates/voltaic-cli/tests/run/receiver_patterns.vlt.md`, `crates/voltaic-cli/tests/run/receiver_blanket.vlt.md` — plan 98 leaves 2 and 4 (Industrial/voltaic#31). `area (s Square) = s.side * s.side` names the receiver's type in a parameter and is a member of `Square`: of the class declared above it (or published in a sidecar) that requires `area`, otherwise of the inherent impl. Constants are `SIDES Square = 4` (a class's) and `const CORNERS Square : u32 = 4` (inherent), associated types `type Item Square = f64`, and a member with no receiver `Square::unit : Self` then `Square::unit = …`. A receiver may carry lifetimes and type variables, as in `(r Reader<'a>)`. `(s impl Display)` is the blanket `impl<S: Display> K for S`. The emitted Rust is what the `instance` header writes, byte for byte (`crates/voltaic-driver/tests/attach.rs`). A type missing a required member is `VLT0310`; an argument that is itself a type expression is `VLT0104` |
| Modules, inline and nested | `SUGARED` | `examples/module.vlt.md` — `module` |
| Items in a function body | `SUGARED` | **Batch 10 retires** the `errors`, `instance` and `const` elements (#522, #523, #521), as `VLT0118`. `examples/local.vlt.md` — plan 55 leaf 5. A `data`, `errors`, `class`, `instance`, `import`, `const` or `type` is a block element and lowers to the nested Rust item. `test` is refused (`VLT0112`: rustc does not collect a nested `#[test]`) and `module` is out of scope, a bodiless one loading a file |
| `use` declarations, groups, globs, aliases | `SUGARED` | `examples/module.vlt.md` — `import`; its deletion is declined for 3.0 (`docs/DECLINED.md`, #350); `voltaic migrate --imports` removes the imports the resolver proves |
| Nested `fn` items | `SUGARED` | `examples/wheres.vlt.md` — plan 61 leaf 0. A `where` entry may be a **function**, declared exactly as at module scope: a signature line and one or more equation rows, which emit as a nested `fn`. Mutual recursion among them needs no ordering, because Rust items are order-independent inside a block. Voltaic's `where` had no graded row at all until this one — which is why plan 61's criterion 8 was free, and why it should not have been |
| Visibility modifiers | `SUGARED` | **Batch 10 retires** `::` inside `pub(in path::to)` (#512), as `VLT0118`. `examples/visibility.vlt.md` — **added 2026-11-14** by row 104 leaf 1, which found this had no row at all. `pub` is `pub`, `pub(crate)` is `pub(crate)`, and `pub(in path::to)` is `pub(in path::to)` (`export` was the spelling until #348 and is VLT0118 now); `Visibility` in `crates/voltaic-ast/vlt/item.vlt.md` carries all five forms including `super`. Private is the default and unspelled, as it is in Rust. The construct was reachable and exampled for a whole generation and simply ungraded, which is the gap a completeness pass exists to catch: neither `grammar_inventory` nor `construct_coverage` can notice a row that is **absent**, because both start from this document's rows |
| Attributes, inner and outer | `PASSTHROUGH` | `examples/attributes.vlt.md` — Rust's own `#[…]`, plan 36. **Two exceptions:** plan 53's `#[voltaic::allow(unwrap)]` is *consumed* by the emitter, and plan 105's `#[voltaic::lowering(…)]` by the driver's erasure (the row below), and neither reaches the `.vrs`, because an un-consumed `voltaic::` attribute is rustc's `E0433` — a hard error, not an unknown lint. **Placement** (leaf v5): on imports, items, statements, pattern rows (`examples/case.vlt.md`), equations that become `match` arms (`examples/guards.vlt.md`) and class `type`/`const` members; above the only equation of a function that binds every parameter it is `VLT0103` (`crates/voltaic-cli/tests/ui/equation_attribute.vlt.md`). An attributed parameterless binding is a function, never a `const`. Doc 87 §11 has the table |
| The `voltaic::export` attribute | `SUGARED` | `crates/voltaic-driver/tests/export/scorer.vlt.md` — row 121, doc 119 §2 (#159). The third `voltaic::` attribute the compiler **consumes**: `@voltaic::export <crate>` above a `pub` function becomes `#[<crate>::pyfunction]`, and `@!voltaic::export <crate> module = <name>` once in the crate root writes `#[<crate>::pymodule] #[pyo3(name = "<name>")] mod __vlt_python { #[pymodule_export] use super::f; }`. The author names the crate. Types are checked on the solved judgement: `VLT0903`, `VLT0904`, `VLT0905` |
| The `voltaic::lowering` attribute | `SUGARED` | `crates/voltaic-cli/tests/run/specialised_option.vlt.md` (`statement`), `crates/voltaic-cli/tests/run/specialised_closure.vlt.md` (`closure`) — plan 105, doc 103 §4. The second `voltaic::` attribute the compiler **consumes**: it sits on a higher-kinded instance, picks how that instance's `do` is written, and is dropped with the instance it labels. `statement` requires `bind m f = f m?`, and a `do` at a function body's tail whose declared return is the constructor becomes `let p = e?;` rows in that body, anywhere else a `try` block. `closure` requires `bind m f = .method f m`, and the `do` becomes exactly the nested `move` closures `do .method` writes — `run.rs` asserts the `.and_then(move \|` text against `tests/golden/bind.vrs`. `statement lift = <path>` (`crates/voltaic-cli/tests/run/lift_instance.vlt.md`, #51, doc 103 §6.8) requires `bind m f = f m.await` and makes every `do` at the type one block, `<path>(async move { let p = e.await; … })`, the path being the author's: a final `pure x` row is the block's value `x`, any other final row is awaited, a function body is lifted rather than made `async`, and a template is not copied at such an instance. `resumable derives = "<traits>"` (`crates/voltaic-cli/tests/run/resumable_do.vlt.md`, #54, doc 125) requires `bind m f = f m` and makes the `do` that is the whole body of the one function returning the type a `pub enum` of that name, one `__vlt_at<N>` variant per bind holding the values live there plus `Done(a)`, with a `step(self) -> Self` method, the listed derives and a `__VLT_SHAPE` constant from the definition hash; binds may sit in an `if` branch or a cursor loop over a named collection, a bind in a bare `loop` is `VLT0187`, one elsewhere is `VLT0186`, an unsolved live value `VLT0188` and a live borrow `VLT0134`. A missing, repeated or unknown attribute, or a `bind` or `pure` outside those shapes, is `VLT0131` |
| The `voltaic::provide` attribute | `SUGARED` | `crates/voltaic-cli/tests/provide/app.vlt.md` — **added 2026-12-20** (#149, doc 124), on the owner's rulings of 2026-12-12. A type provider: `@voltaic::provide "app.sql"` above an inline `module db` fills the module with one `pub data` per `CREATE TABLE` and `CREATE TYPE … AS ENUM` of a PostgreSQL DDL subset, before Lattice runs, so the generated types are ordinary declarations. The attribute is **consumed**, and a `@derive` on the module moves to every generated type. Table and enum names become PascalCase with no singularising (`users` is `Users`), labels become variants the same way, columns keep their names (`type` is `r#type`), a nullable column is `Option`, and `bigint`/`text`/`double precision`/… map to `std` types; any other SQL type is mapped on the attribute, as in `uuid = uuid::Uuid`, or refused. The path is relative to the `.vlt` and must stay inside the repository; its content joins the `compile_dir` cache key and `watch` rebuilds on it. The attribute off an inline module, or an unknown format, is `VLT0180`; a bad path `VLT0181`; a statement or clause outside the subset `VLT0182`, naming its line; an unmapped type `VLT0183`; a name clash `VLT0184` (the `provide_*` UI cases, as in `crates/voltaic-cli/tests/ui/provide_unmapped.vlt.md`). Built in, with a closed table of formats: no hook runs user code **Widened 2026-12-21** (#149, doc 124 §8 to §10): the path may also name a directory of `.sql` migrations, applied in name order (`crates/voltaic-cli/tests/provide/ledger.vlt.md`), or a JSON Schema `.json` file (`crates/voltaic-cli/tests/provide/events.vlt.md`). No new syntax: the attribute is the one the seed already parses. |
| The `lazy` attribute | `SUGARED` | `examples/lazy.vlt.md` (a local), `examples/lazy_static.vlt.md` (module scope) — #137, doc 116. `@lazy` on the line above a binding defers its value to the first use and keeps it. A local `x = e` becomes `let x = std::cell::LazyCell::new(move \|\| e);`, with `LazyCell<T, _>` when the binding is ascribed; a parameterless module-scope binding becomes `static name: std::sync::LazyLock<T> = std::sync::LazyLock::new(\|\| e);`, keeping the author's name with `#[allow(non_upper_case_globals)]` when it is not upper case. Every value use of the name reads `*name`, and a receiver reads `name.method()` through `Deref`; Lattice sees `T`, and `voltaic sig` and the inlay hints show `@lazy T`. Moving a non-`Copy` value out is rustc's `E0507`, and a captured borrow that does not live long enough is rustc's too. The attribute is consumed and never reaches the `.vrs`. `@lazy` on anything that is not a binding is `VLT0160`, and on a binding of the wrong shape (parameters, more than one equation, no signature at module scope, generic, `const`/`async`/`unsafe`/`extern`, `mut`, a destructuring pattern, an `else` fallback) `VLT0161`. Laziness **by default** is declined (`docs/DECLINED.md`). No keyword is added, and the generation-2 seed already parses the attribute |
| The `voltaic::edition` attribute | `SUGARED` | `crates/voltaic-cli/tests/edition/migrated.vlt.md`, `crates/voltaic-cli/tests/edition/older.vlt.md` — **added 2026-12-28** (#532, doc 143 §3). `@!voltaic.edition "4.0"` (or `@!voltaic::edition`) before a file's first item states the edition it is read in; `[package.metadata.voltaic] edition = "…"` in the crate's `Cargo.toml` is the default for its files, and the file wins; neither means `4.0`. The attribute is **consumed** and never reaches the `.vrs`. An edition this voltaic does not read, a marker after the first item, or a second one is `VLT0152` (`crates/voltaic-cli/tests/ui/edition_unknown.vlt.md`, `crates/voltaic-cli/tests/ui/edition_after_item.vlt.md`). Editions differ only on the two registered `edition.vlt.md` pages; `docs/STABILITY.md` is the policy. The test-only edition `test`, read under `VOLTAIC_TEST_EDITION=1`, reserves `probe` |

## Constructs a program cannot write

- `unsafe fn` (`HATCHED`)
- Unions (`HATCHED`)
- `static` items (`HATCHED`)
- `unsafe trait` (`HATCHED`)
- `unsafe impl` (`HATCHED`)
- `extern` blocks (`HATCHED`)
- Macro definitions (`UNREACHABLE`)
- deriving templates (`UNREACHABLE`)

## Examples

One program per construct, as cited by the rows above first.

### `examples/constants.vlt.md`

```voltaic
const MAX : usize = 1024

static GREETING : &'static str = "hello"

pub const LIMIT : usize = 8

pub(crate) const SCALE : u32 = 3

square : const u32 -> u32
square n = n * n

scaled : const u32 -> u32
scaled n = n * SCALE

main : ()
main =
  println! \-> "{MAX}"
  println! \-> "{GREETING}"
  println! \-> "{LIMIT}"
  println! \-> "{(square 7)}"
  println! \-> "{(scaled 4)}"
  ()
```

### `examples/async.vlt.md`

```voltaic
import core::future::Future
import core::task::{Context, Poll, Waker}

block_on : Future f => f -> f::Output
block_on fut =
  mut boxed = Box::pin fut
  waker     = Waker::noop ()
  mut cx    = Context::from_waker waker
  loop
    | boxed.as_mut ().poll (&mut cx) is Poll::Ready v =
      break v

double : async i32 -> i32
double n = n * 2

quadruple : async i32 -> i32
quadruple n =
  once <- double n
  twice <- double once
  twice

noop : async ()
noop = ()

announce : async ()
announce =
  <- noop ()
  println! \-> "announced"
  ()

combined : async i32
combined =
  a <- double 3
  b <- quadruple 5
  a + b

deferred : async i32
deferred =
  work = async
    n <- double 7
    n + 1
  n <- work
  n

owned_len : String -> impl Future<Output = usize> + Send + 'static
owned_len s = async move
  trimmed = s.trim ()
  trimmed.len ()

main : ()
main =
  println! \-> "{(block_on (double 21))}"
  println! \-> "{(block_on (quadruple 2))}"
  println! \-> "{(block_on (combined ()))}"
  println! \-> "{(block_on (deferred ()))}"
  block_on $ announce ()
  name = String::from "voltaic"
  println! \-> "{(block_on (owned_len name))}"
  ()
```

### `examples/extern_export.vlt.md`

```voltaic
@unsafe no_mangle
pub voltaic_increment : extern "C" i32 -> i32
voltaic_increment n = n + 1

halve : unsafe extern "C" u32 -> u32
halve n = n / 2

main : ()
main =
  println! \-> "{(voltaic_increment 41)}"
  h = unsafe
    halve 84
  println! \-> "{h}"
  ()
```

### `examples/data.vlt.md`

```voltaic
@derive Debug
data Event
  = Click
  | Close

newtype Meters = Meters f64

data Celsius f64

data Marker = Marker

type Depth = f64

describe : Event -> &'static str
describe Close = "close"
describe _     = "click"

depth : Meters -> Depth
depth m = m.0

warmer : Celsius -> f64
warmer c = c.0 + 1.0

label : Marker -> &'static str
label _ = "marker"

main : ()
main =
  println! \-> "{(describe Close)}"
  println! \-> "{(describe Click)}"
  println! \-> "{(depth (Meters 5.0))}"
  println! \-> "{(depth (Meters 1.5))}"
  println! \-> "{(warmer (Celsius 20.0))}"
  println! \-> "{(label Marker)}"
  ()
```

### `examples/typestate.vlt.md`

```voltaic
@states
data DoorState
  = Open
  | Closed

@derive Debug
data DoorState s => Door s
  name   String
  opened u32

  label : String
  label = name.clone ()

  Door Closed
    open : Self -> Door Open
    open = Door {
      name = it.name,
      opened = it.opened + 1,
    }

  Door Open
    close : Self -> Door Closed
    close = Door {
      name = it.name,
      opened = it.opened,
    }

shut : String -> Door Closed
shut name = Door {
  name,
  opened = 0,
}

times : DoorState s => &Door s -> u32
times (Door { opened }) = *opened

main : ()
main =
  door = shut $ "front".to_string ()
  println! \-> "{door.label ()} is closed"
  opened = door.open ()
  println! \-> "{opened.label ()} is open"
  closed = opened.close ()
  println! \-> "{closed.label ()} opened {(times (&closed))} time"
  bare = (String::new (), 0u32)
  println! \-> "{(std::mem::size_of_val (&closed) == std::mem::size_of_val (&bare))}"
  ()
```

### `examples/ranged.vlt.md`

```voltaic
data Percent = 0..=100

pub data Port = 1..=65535 u16

data Offset = -12..=14

progress : Percent -> String
progress p = format! \-> "{(p.get ())}%"

main : ()
main =
  done : Percent = 100
  println! \-> "{(progress done)}"
  half = Percent::new 50
  println! \-> "{(half.is_some ())}"
  beyond = Percent::new 101
  println! \-> "{(beyond.is_none ())}"
  http : Port = 8080
  println! \-> "{(u16::from http)}"
  zone : Offset = -5
  println! \-> "{(zone.get ())}"
  ()
```

### `examples/generic.vlt.md`

```voltaic
@voltaic::allow unwrap
largest : Ord t => Option t -> t
largest xs = best
  where
    best = xs.into_iter ().max ().unwrap ()

pick : t -> u -> t
pick a _ = a

first : &'a str -> &'a str
first s = s

add : i32 -> i32 -> i32
add a b = a + b

rust """
  macro_rules! pair {{
      ($t:ty) => {{
          ($t, $t)
      }};
  }}
"""

summed : pair![u8] -> u8
summed p = p.0 + p.1

adder : i32 -> impl Fn(i32) -> i32
adder n = move \x -> x + n

apply : impl Fn(i32) -> i32 -> i32 -> i32
apply f x = f x

shown : &dyn std::fmt::Display -> String
shown d = d.to_string ()

area : f64 -> f64 -> f64
area w h = scaled
  where
    base   = w * h
    scaled = base * 2.0

main : ()
main =
  println! \-> "{(add 1 2)}"
  println! \-> "{(pick 7 "ignored")}"
  println! \-> "{(first "borrowed")}"
  println! \-> "{(area 3.0 4.0)}"
  println! \-> "{(largest (Some 3))}"
  println! \-> "{(summed (3, 4))}"
  println! \-> "{(apply (adder 2) 40)}"
  println! \-> "{(shown (&99))}"
  ()
```

### `examples/wrapped_data.vlt.md`

```voltaic
data User
  name  (f String)
  email (f String)

type Id a = a

finalise : User Option -> Option (User Id)
finalise draft =
  | draft.name.clone () is Some name && draft.email.clone () is Some email = Some $ User {
    name,
    email,
  }
  | _                                                                      = None

entries : User Vec -> usize
entries many = many.name.len () + many.email.len ()

main : ()
main =
  draft : User Option = User {
    name = Some $ "Ada".to_string (),
    email = Some $ "ada@example.org".to_string (),
  }
  println! \-> "{(finalise draft) | ?}"

  partial : User Option = User {
    name = Some $ "Grace".to_string (),
    email = None,
  }
  println! \-> "{(finalise partial) | ?}"

  many : User Vec = User {
    name = ["Ada".to_string (), "Grace".to_string ()].to_vec (),
    email = Vec::new (),
  }
  println! \-> "{(entries many)}"
  ()
```

### `examples/class.vlt.md`

```voltaic
data Square
  side f64

  pub perimeter : f64
  perimeter = 4.0 * side

  Shape
    area : f64
    area = side * side

    describe : &Self -> &'static str
    describe = "a square"

  Container
    first : &Self -> Self::Item
    first = side

data Circle
  radius f64

  Shape
    area : f64
    area = 3.0 * radius * radius

class Shape
  const SIDES : u32

  area : &Self -> f64

  describe : &Self -> &'static str
  describe it = "a shape"

const SIDES Square : u32 = 4

const SIDES Circle : u32 = 0

class Container
  type Item

  type Pair<T>

  first : &Self -> Self::Item

type Item Square = f64
type Pair<T> Square = (T, T)

@doc alias "vertices"
pub const CORNERS Square : u32 = 4

instance std::fmt::Display Square
  fmt : &Self -> &mut std::fmt::Formatter<'_> -> std::fmt::Result
  fmt it f = write! \-> f \-> "square of {it.side}"

main : ()
main =
  s = Square {
    side = 2.0,
  }
  c = Circle {
    radius = 1.0,
  }
  println! \-> "{(.area s)}"
  println! \-> "{(.describe s)}"
  println! \-> "{(.perimeter s)}"
  println! \-> "{(.first s)}"
  println! \-> "{(.area c)}"
  println! \-> "{(.describe c)}"
  println! \-> "{Square::SIDES}"
  println! \-> "{Circle::SIDES}"
  println! \-> "{s}"
  println! \-> "{Square::CORNERS}"
  ()
```

### `examples/receiver.vlt.md`

```voltaic
import std::fmt::Debug

newtype Meters = Meters f64

@derive Debug
data Counter
  value u32

  Tally
    current : u32
    current = value

    bump : ()
    bump =
      value += 1
      ()

    total : Self -> u32
    total = value

    plus : u32 -> u32
    plus n = value + n

    minus : u32 -> u32
    minus n = value - n

    label : String
    label = value.to_string ()

class Debug => Tally
  current : &Self -> u32

  bump : &mut Self -> ()
  total : Self -> u32

  plus : &Self -> u32 -> u32

  minus : &Self -> u32 -> u32

  start : u32 -> Self

  label : &Self -> String

Counter::start : u32 -> Self
Counter::start n = Counter {
  value = n,
}

class Scale t
  times : &Self -> t -> f64

instance Scale f64 Meters
  times : &Self -> f64 -> f64
  times it k = it.0 * k

instance Scale u32 Meters
  times : &Self -> u32 -> f64
  times it k = it.0 * f64::from k

main : ()
main =
  mut c = Counter::start 3
  println! \-> "{(.current c)}"
  c.bump ()
  println! \-> "{(.current c)}"
  println! \-> "{(.plus 10 c)}"
  println! \-> "{(.minus 1 c)}"
  println! \-> "{(.label (&c))}"
  println! \-> "{(.total c)}"
  m = Meters 4.0
  wide = 1.5 : f64
  println! \-> "{(.times wide m)}"
  narrow = 2 : u32
  println! \-> "{(.times narrow m)}"
  ()
```

### `examples/binder.vlt.md`

```voltaic
import std::fmt::Display

first_of : given <const N: usize> [u8; N] -> u8
first_of xs = xs[0]

shout : given <T: Into<String>> T -> String
shout x = x.into ()

total : given <I: IntoIterator<Item = u64>> I -> u64 where I::IntoIter: Clone
total xs = xs.into_iter ().sum ()

width : given <T: ?Sized> &T -> usize
width _ = 4

widen : given <U: From<T>, T> T -> U
widen x = x.into ()

longer : given <'a, 'b: 'a> &'a str -> &'b str -> usize
longer a b = a.len () + b.len ()

trimmed : given <F> F -> String where for<'a> F: Fn(&'a str) -> &'a str
trimmed f = (f "  x  ").to_string ()

class Describe
  describe : &Self -> String

instance given <T: Display> Describe T
  describe : &Self -> String
  describe it = format! \-> "<{it}>"

main : ()
main =
  bytes   = [7u8; 3]
  n : u64 = widen 5u32
  nums = [1u64, 2u64, 3u64]
  println! \-> "{(first_of bytes)}"
  println! \-> "{(shout "hi")}"
  println! \-> "{(total nums)}"
  println! \-> "{(width "abcd")}"
  println! \-> "{n}"
  println! \-> "{(longer "ab" "cde")}"
  println! \-> "{(trimmed str::trim)}"
  println! \-> "{(.describe (&9))}"
  ()
```

### `examples/module.vlt.md`

```voltaic
import std::collections::BTreeMap as Sorted

import std::fmt::{self, Write}

module inner
  pub hello : &'static str
  hello = "hi"

  pub module deeper
    pub deep : u32
    deep = 1

  test "inner sees its own module"
    assert! \-> hello () == "hi"

sizes : usize
sizes = a.len () + b.len ()
  where
    a = HashMap::new () : HashMap String u32
    b = Sorted::new () : Sorted String u32

write_ok : &mut String -> fmt::Result
write_ok s = s.write_str "ok"

main : ()
main =
  println! \-> "{sizes}"
  println! \-> "{inner::hello}"
  println! \-> "{inner::deeper::deep}"
  mut buffer = String::new () : String
  println! \-> "{(.is_ok (write_ok (&mut buffer)))}"
  ()

test "the file has its own test module"
  assert! \-> sizes == 0
```

### `examples/local.vlt.md`

```voltaic
describe : i32 -> String
describe n =
  import std::cmp::max

  @derive Debug
  data Shade
    = Pale
    | Deep

  errors Bad
    Negative u32  "negative: {0}"

  class Named
    name : &Self -> &'static str

  instance Named Shade
    name : &Self -> &'static str
    name Deep = "deep"
    name _    = "pale"

  const LIMIT : i32 = 5

  type Level = i32

  lifted : Level = max n LIMIT

  shade =
    | lifted > LIMIT = Deep
    | _              = Pale

  "{.name shade} {LIMIT} {Negative 2} {shade | ?}"

main : ()
main =
  println! \-> "{(describe 9)}"
  println! \-> "{(describe 1)}"
  ()
```

### `examples/wheres.vlt.md`

```voltaic
area : f64 -> f64
area w = scaled
  where
    scaled = base * 2.0
    base   = w * w

chain : u64 -> u64
chain n = c
  where
    c = b + 1
    b = a + 1
    a = n * 2

parity : u64 -> bool
parity n = even n
  where
    even : u64 -> bool
    even 0 = true
    even k = odd $ k - 1
    odd : u64 -> bool
    odd 0 = false
    odd k = even $ k - 1

mixed : u64 -> u64
mixed n = trebled
  where
    doubled = half n * 2
    half : u64 -> u64
    half k = k / 2
    trebled = doubled * 3

const OFFSET : u64 = 10

offsets : u64 -> u64
offsets n = total
  where
    total   = shifted + OFFSET
    shifted = n + OFFSET

clamped : u64 -> u64
clamped n =
  | n > ceiling =
    return ceiling
  n + margin
  where
    ceiling = 100
    margin  = 1

main : ()
main =
  println! \-> "{(area 3.0)}"
  println! \-> "{(chain 5)}"
  println! \-> "{(parity 4)}"
  println! \-> "{(parity 5)}"
  println! \-> "{(mixed 10)}"
  println! \-> "{(offsets 1)}"
  println! \-> "{(clamped 7)} {(clamped 500)}"
  ()
```

### `examples/visibility.vlt.md`

```voltaic
@derive Debug
pub data Point
  pub x f64
  y     f64

pub newtype Qid = Qid (pub u64)
pub newtype Label = Label (Box<str>)

pub(crate) type Depth = f64

pub(crate) area : &Point -> Depth
area p = p.x * p.y

double : Depth -> Depth
double d = d * 2.0

main : ()
main =
  p = Point {
    x = 3.0,
    y = 4.0,
  }
  println! \-> "{p.x}"
  println! \-> "{(area (&p))}"
  println! \-> "{(double (area (&p)))}"
  q = Qid 7
  l = Label $ Box::from "seven"
  println! \-> "{q.0} {l.0}"
  ()
```

### `examples/attributes.vlt.md`

```voltaic
@!allow clippy::needless_return

@derive Debug Clone
data Point
  x f64
  y f64

@derive Debug Clone PartialEq
newtype Tally = Tally u32

@inline
magnitude : &Point -> f64
magnitude p = p.x * p.x + p.y * p.y

@allow non_upper_case_globals
const threshold : f64 = 2.0

counted : u32 -> String
counted n = "{Tally n == Tally 7} {.clone (Tally n) | ?}"

@must_use "a magnitude is worth looking at"
scaled : &Point -> f64
scaled p = magnitude p * threshold

@voltaic::opaque
pub across : f64 -> f64 -> f64
across x y = x + y

main : ()
main =
  p = Point {
    x = 3.0,
    y = 4.0,
  }
  println! \-> "{(magnitude (&p))}"
  println! \-> "{(scaled (&p))}"
  println! \-> "{(counted 7)}"
  println! \-> "{(counted 3)}"
  println! \-> "{(across p.x p.y)}"
  ()
```

### `examples/lazy.vlt.md`

```voltaic
expensive : u64 -> u64
expensive n =
  println! \-> "computing {n} squared"
  n * n

main : ()
main =
  @lazy
  answer = expensive 7
  println! \-> "nothing computed yet"
  println! \-> "first use: {answer}"
  println! \-> "second use: {answer + 1}"
  doubled = answer * 2
  println! \-> "third use: {doubled}"
  @lazy
  shout = "lazy".to_uppercase ()
  println! \-> "{(shout.len ())} letters in {(&shout)}"
  ()
```

Also cited above, and shown in the section that cites it first: `examples/hello.vlt.md` (section `lexical-structure`).

# Voltaic reference: 1.2 Items

Section `items` of the Voltaic language reference, `docs/GRAMMAR.md` §1.2 Items. `voltaic_reference` with no `section` lists every section. Generated from `docs/GRAMMAR.md` §1, `examples/` and the diagnostic code table by `crates/voltaic-mcp/tests/reference.rs`; do not edit it by hand. Regenerate with `VOLTAIC_UPDATE=1 cargo test -p voltaic-mcp --test reference`.

A grade of `PASSTHROUGH` means the Rust construct is written unchanged; `SUGARED` means it is reached through a different spelling, given in the note.

## Constructs that work

| Construct | Grade | Evidence and note |
|---|---|---|
| Functions | `SUGARED` | `examples/hello.vlt.md`, `examples/inferred.vlt.md` — one or more equations, not `fn name(a: T)`. The signature line above them is **optional** since row 99 wave 1: without one, Lattice infers the signature and the emitter writes it into the Rust (`examples/inferred.vlt.md`); with one, it pins what is written. A `main` (or any function) whose body ends in a statement needs no signature and no closing `()` line: the block is `()` (#508, doc 139 §5; `crates/voltaic-cli/tests/run/statement_tail.vlt.md`) |
| `const fn` | `SUGARED` | **Batch 10 retires** the written `const` marker after the signature's `:` (#521), as `VLT0118` since 2027-01-01 (`crates/voltaic-cli/tests/ui/retired_const_marker.vlt.md`). The 4.0 spelling is no marker: the row below infers it, and `migrate4/const` deletes a marker it restores. A published `const fn` has no Voltaic spelling and is written in a `rust` block (doc 140 Q15, §10.8) |
| `const fn` inferred | `SUGARED` | `crates/voltaic-cli/tests/run/const_fn_inferred.vlt.md` — #521, doc 140 §10. A private free function whose row is empty, whose parameters and result are written primitive types and whose body is const-evaluable is emitted `const fn`; a published one is not (`crates/voltaic-cli/tests/run/const_fn_published.vlt.md`, doc 140 Q-F), nor one that fails the rule (`crates/voltaic-cli/tests/run/const_fn_ineligible.vlt.md`). Pattern rows over primitives are const-evaluable since the owner's ruling of 2027-01-01 (`crates/voltaic-cli/tests/run/const_fn_pattern_rows.vlt.md`, `examples/const_eval.vlt.md`'s `parity`). The `migrate4/const` rewrite deletes a written `const` the inference restores |
| `async fn` | `SUGARED` | **Batch 10 retires** the written `async` marker after the signature's `:` (#520), as `VLT0118` since 2027-01-01 (`crates/voltaic-cli/tests/ui/retired_async_marker.vlt.md`). `examples/async.vlt.md` — plan 39; the 4.0 spelling is the row below: inferred from what the function awaits, and `@async` where it awaits nothing |
| `async` inferred, `@async` | `SUGARED` | `crates/voltaic-cli/tests/run/async_inferred.vlt.md`, `crates/voltaic-cli/tests/run/async_block_deferred.vlt.md` — #520, doc 140 §9. A free function that awaits a call to an async function of its file is emitted `async fn`; `@async` above a signature marks one that awaits nothing, and above a binding a block that is a future value. The `migrate4/async` rewrite deletes a written `async` the inference restores |
| `extern "C" fn` (export) | `SUGARED` | `examples/extern_export.vlt.md` — issue #44, regraded from `UNREACHABLE`. **Kept in Voltaic 4** as a contextual marker, read only when a string literal follows it (doc 141 §13 Q8, ruled), so an exported function keeps its Voltaic body; `unsafe extern "C"` moves to a `rust` block with the other `unsafe` rows (#524, finished: refused with `VLT0118`, moved by `migrate4/hatch`). Anywhere else `extern` is a name, so `scaled extern unsafe` is a call (`crates/voltaic-cli/tests/run/keyword_freed.vlt.md`). `extern "C"` is a marker after the signature's `:`, in Rust's qualifier order: `callme : extern "C" i32 -> i32` emits `extern "C" fn callme(…)`. The ABI is any string and is copied through. `@unsafe no_mangle` above the signature keeps the symbol's name, as for any attribute. Plan 45 had shipped only the *import* direction, the `extern` block |
| Structs (braced) | `SUGARED` | `examples/data.vlt.md` — one constructor named for the type is a `struct` (doc 18 §2.4) |
| Tuple structs | `SUGARED` | `examples/data.vlt.md`, `crates/voltaic-cli/tests/migrate4/newtype/declarations.migrated.vlt.md` — a constructor with positional fields. A one-field `data` under `@repr transparent` makes the layout promise the retired `newtype` made (#522, doc 141 §3); `migrate4/newtype` respells a 3.x one |
| Unit structs | `SUGARED` | `examples/data.vlt.md` — `data Marker = Marker` |
| Enums, variants, discriminants | `SUGARED` | `examples/data.vlt.md` — anything other than one self-named constructor is an `enum` |
| Typestate: state-indexed types | `SUGARED` | `examples/typestate.vlt.md` — #142, on the owner's rulings of 2026-12-12. `@states data DoorState = Open \| Closed` declares the states: one zero-sized `struct` per constructor, carrying the declaration's derives, and a **sealed** trait `DoorState` that they implement, so no other crate can add a state. `data DoorState s => Door s` is a record indexed by the state: `struct Door<S: DoorState>` with a private `__vlt_s: std::marker::PhantomData<S>` field, which the emitter adds to every `Door { … }` literal and every `Door { … }` pattern (as `..`) in the file, so the author never writes it. The use-site spelling is `Door Open` (#321 row 11d). A member under the type is generic over the state, `impl<S: DoorState> Door<S>`; a block headed `Door Open` holds the members of that state, `impl Door<Open>` (#320's members, one block per state). Every `impl` of `Door` with a variable state gets the bound. Voltaic adds no state check: a call in the wrong state is rustc's `E0599`, reported against the `.vlt` with help naming the block the member is written under (`crates/voltaic-cli/tests/check/wrong_state.vlt.md`). A constructor of a `@states` declaration with fields, a field under a state block, and a state-indexed type that is not one record are each `VLT0142` (`crates/voltaic-cli/tests/ui/typestate_field.vlt.md` and its two `typestate_` neighbours). The literal and pattern fill-in is per file: a `Door` built in another file must go through a function of this one |
| Open records | `SUGARED` | `crates/voltaic-cli/tests/run/open_record_lowerings.vlt.md` — #143. `&{ name String .. }` takes any record with those fields, through a generated trait, or copied per record when a field moves out. A missing field is `VLT0311` |
| Ranged integers | `SUGARED` | `examples/ranged.vlt.md` — #156, on the owner's rulings of 2026-12-09 (the spelling) and 2026-12-12. `data Percent = 0..=100` declares a `#[repr(transparent)]` newtype over the smallest integer that holds the range, unsigned when the lower bound is at least 0 (`0..=100` is `u8`, `-1..=1` is `i8`); a type after the range picks it instead, as in `data Port = 1..=65535 u16`. The field is private. The type gets `const fn new(value: u8) -> Option<Percent>`, which matches the value against the range, `const fn get(self) -> u8`, and `From<Percent> for u8`, and no operators: arithmetic is on `get`, and the result comes back through `new`. A literal Lattice infers to be a `Percent` is compared with the bounds where it is written, without a solver, and becomes `const { Percent::new(50).unwrap() }`, so rustc checks it again; one outside the range is `VLT0805`. An empty range, a bound that is not a decimal integer, and a written type that is not an integer type or cannot hold the range are `VLT0156`. The bounds are a refinement hypothesis about a `Percent` parameter `p`, read as `p.get!` or `p.0`, and about the binder on the `Some` branch of `Percent.new` (`tests/refine/ranged_percent.vlt.md`); the sidecar publishes `Percent refines it.0 >= 0 and it.0 <= 100 by Percent::new`. Literals are checked only for a ranged type declared in the same file, and only where Lattice reaches them; anywhere else the literal stays an integer and rustc reports `E0308` |
| Type aliases | `PASSTHROUGH` | `examples/generic.vlt.md` — `type` and the type verbatim. A top-level alias may take lowercase parameters, `type Id a = a` (`examples/wrapped_data.vlt.md`, #136): it emits `type Id<A> = A;`, and one used only as a data type's wrapper is expanded into the fields and erased (doc 115 §5.3) |
| Generic type aliases | `SUGARED` | `crates/voltaic-cli/tests/run/generic_alias.vlt.md` — #20 Q1, ruled by the owner: the parameters follow the name, `type Thunk v = Box (dyn (() -> v))`, and it emits `type Thunk<V> = Box<dyn Fn() -> V>;`. Rust's `type Thunk<V>` is `VLT0118` like every other `<…>` argument list (#313). A Rust-style `dyn Fn(…)` is retired (`VLT0118`, #525); an alias whose whole type is an arrow, `type Step = (u8 -> u8)`, is the `fn` pointer (`crates/voltaic-cli/tests/run/arrow_ascription.vlt.md`) |
| A prefix operator after a callee | `SUGARED` | `crates/voltaic-cli/tests/lint/prefix_after_callee.vlt.md` — #15 Q1, ruled by the owner: `callee -b` and `callee *b` keep the **binary** reading, because reading them as a call would be type-directed and the parser has no types. `VLT1005` warns when the left operand is a function declared in the file that takes an argument, or a method of the file that does, or one of a short list of std methods that take one (`push`, `max`, `pow`, …), and the help says `did you mean `(*b)`?`. It is a token-level check: a callee it cannot recognise stays silent and rustc answers |
| A bare nullary name is a call | `SUGARED` | `crates/voltaic-driver/tests/nullary_imported/vlt/caller.vlt.md` — #20 Q2, ruled by the owner (doc 93 §10.7): a mention of a function that takes no arguments is its call, `twice modules` is `twice(modules())`. In one file the emitter knows the arity; across files the driver reads it from the sibling `.vlt.sig` (or a workspace crate's) with the reader #558 added, so an imported nullary name is a call too. A name whose arity is not published stays a value, an `@lazy` binding keeps its own read, and an all-capitals name is a constant. An explicit `modules ()` is unchanged |
| A list after a leading-dot method | `SUGARED` | `crates/voltaic-cli/tests/run/leading_dot_list_argument.vlt`, `tree-sitter-voltaic/test/corpus/leading_dot_list_argument.txt` — #15 Q2, ruled by the owner: after a head that begins with `.`, a spaced `[` opens a list argument, `.extend [1, 2, 3] v` is `v.extend([1, 2, 3])`. A spaced list of two or more items after `recv.method` is that method's argument too (#638, `crates/voltaic-cli/tests/run/method_list_argument.vlt.md`): `s.trim_start_matches ['&', '*']`, on one line or on a chain's continuation line, which was `VLT0101` at the comma. Every other head keeps indexing, and so does one bracketed expression after a field, so `v [0]` and `p.xs [0]` are `v[0]` and `p.xs[0]`. The test is syntactic and needs no types. **`voltaic fmt` writes one spelling for all of them: receiver first, the list in parentheses, `v.extend ([1, 2, 3])`** (#668, `crates/voltaic-fmt/tests/fmt/rewrites/list_argument.vlt`). The bare list is accepted on input; the parenthesised form is canonical because it is the only one that reads the same for a one-item list. After a leading-dot method the receiver is the last argument, so a spaced `()` there is refused as `VLT0115`: `.f [a, b] g ()` would make `()` the receiver (`crates/voltaic-cli/tests/ui/unit_receiver.vlt.md`). Tree-sitter reads a juxtaposition run flat, so the grammar needed no change |
| Data over a type constructor | `SUGARED` | `examples/wrapped_data.vlt.md`, `crates/voltaic-cli/tests/run/wrapped_data_positions.vlt.md` — #136, doc 115 §5 and §9. **Rust has no higher-kinded type**, so `data User` with `name (f String)` fields, kind `(* -> *) -> *`, is never emitted: each use is one plain struct named by joining the names, `User Option` as `UserOption` with `name: Option<String>`, `User Vec` as `UserVec`, and `User Id` as `UserId` with plain `String` fields through a user's `type Id a = a`. Remaining parameters stay generics, `Row Vec u8` as `RowVec<u8>`. A record literal takes its struct from what Lattice expects of it. One-constructor records only. A joined name already taken, or spelled by two wrappers, is `VLT0166`; a record whose wrapper nothing fixes is `VLT0167`; a field using the parameter bare or at another arity, or a type given as the wrapper, is `VLT0129`. A pattern naming the type is not respelled and reaches rustc |
| `const` items | `SUGARED` | `examples/constants.vlt.md`; `examples/const_eval.vlt.md` — #150: a comprehension or fold in the value lowers to index loops in a block, for rustc to evaluate; what a `const fn` cannot run is `VLT0150` at module scope (`VLT0145` until the owner's ruling of 2027-01-02, which retired it). **Batch 10 retires** the written `const` on a module-scope value, as `VLT0118` since 2027-01-02 (`crates/voltaic-cli/tests/ui/retired_module_const.vlt.md`): the 4.0 spelling is `NAME : T = v`. A local `const` item and an associated `const` keep the keyword, by the owner's ruling of 2027-01-01 (doc 140 §10.8, §10.9) |
| A module-scope value `NAME : T = v` | `SUGARED` | `crates/voltaic-cli/tests/run/const_value.vlt.md` — #521, doc 140 §10.1. Type and value on one line with no `const`, emitted `const` (`pub const` when published). A value whose row is not empty is `VLT0150` (`crates/voltaic-cli/tests/ui/module_value_not_const.vlt.md`), and an interior-mutable type is refused rather than made a fresh value per use (`crates/voltaic-cli/tests/ui/module_value_interior.vlt.md`) |
| Traits | `SUGARED` | `examples/class.vlt.md` — `class`, with default bodies, associated types and consts, supertraits |
| Generic traits | `SUGARED` | `examples/receiver.vlt.md` — `class Scale t` is `trait Scale<T>`, plan 67 leaf 2. Unreachable until then: the head's one slot named the *implementing* type, so a second lowercase name became a **method** generic and rustc answered `E0049` (plan 67 §1.4). `crates/voltaic-cli/tests/check/generic_class.vlt.md` is the program that used to |
| Impls, inherent and trait | `SUGARED` | `examples/class.vlt.md`, `crates/voltaic-cli/tests/run/class_block_foreign.vlt.md`, `crates/voltaic-cli/tests/run/self_block_attribute.vlt.md`, `crates/voltaic-cli/tests/run/class_block_memberless.vlt.md`, `crates/voltaic-cli/tests/run/class_block_own_type.vlt.md` — 4.0 (#523, doc 141 §4, same-file case): an instance is a class block under its type, which may name a foreign class (`std.fmt.Display`), be a `Self` block carrying an attribute for the inherent impl, or have no members, `Error` alone under `data Failure`, the empty `impl`; a top-level class block is the instance, `instance` with the word deleted, whether its type is declared anywhere in this file (the owner's ruling of 2027-01-01, doc 141 §4.6) or elsewhere (another file or crate, a foreign type, a type constructor; #530, `crates/voltaic-cli/tests/cross_file_features.rs`), and it too may have no members, `Error Failure`; an attributed block of a class this file declares under its type is `VLT0148`, since the `impl` would not carry the attribute (`crates/voltaic-cli/tests/ui/class_block_attributed.vlt.md`); the 3.x `instance` header still builds until #527 retires it (doc 138 Q20), and `migrate4/headers` deletes the word where the header stands. A **receiver pattern**, `area (it Square) = …`, is also a member of `Square`'s impl of the class above that requires `area`, or of its inherent impl when no class does (the row *Receiver patterns*) |
| Two impls of one trait for one type | `SUGARED` | `examples/receiver.vlt.md`, `crates/voltaic-cli/tests/run/class_block_multi.vlt.md` — #523: `Scale f64` and `Scale u32` blocks under `data Meters`, which is `impl From<T>`'s shape; the blocks are `impl Scale<f64> for Meters` and `impl Scale<u32> for Meters`. The 3.x header `instance Scale f64 Meters` still builds until #527 |
| Blanket impls | `SUGARED` | `crates/voltaic-cli/tests/run/blanket_instance.vlt.md`, `examples/binder.vlt.md` — 4.0 (#782): a top-level class block whose type is a bare variable its clause binds, `Display t => Describe t`, is `impl<T: Display> Describe for T`. A class-constraint receiver, `describe (s impl Display) = …`, is the same impl (`crates/voltaic-cli/tests/run/receiver_blanket.vlt.md`, plan 98 leaf 4). The 3.x header with the verbatim binder, `instance given <T: Display> Describe T` (plan 84 leaf 4), still builds until #523 and #527 retire `given` and `instance`; the crossing of #523 moved `examples/binder.vlt.md` off it. Until #782 the `=>` form emitted `impl Describe for t` with the bound dropped |
| Higher-kinded classes | `SUGARED` | `crates/voltaic-cli/tests/run/specialised_option.vlt.md`, `crates/voltaic-cli/tests/run/template_positions.vlt.md` — plan 105, doc 103. **Rust has no higher-kinded type**: a trait can quantify over `Option<T>` and never over `Option` itself. A `class` whose one parameter is applied in its members (`pure : a -> m a`) is therefore a **shape** and emits no trait, and a function bounded by it (`both : Monad m => m<a> -> m<b> -> m<(a, b)>`) is a **template**: copied once per constructor it is called at, as `__vlt_both_option` or `__vlt_both_result`, with the template itself erased. What rustc sees is ordinary monomorphic functions, checked as written. A copy is solved again, so a template it calls is copied at the same constructor, and a call may sit in a binding's value, a macro argument, a lambda or a pattern row. Only `* -> *` and `* -> * -> *` are admitted, read from how the members apply the parameter, and the applied arguments fill the constructor's first type arguments; any other application of a class parameter, or members that disagree on its arity, is `VLT0129`, a call whose constructor Lattice cannot compute is `VLT0130`, and polymorphic recursion over `m` is `VLT0132`. A class over `* -> * -> *` constructors (`class Bifunctor p` with `p a c`, doc 115, `crates/voltaic-cli/tests/run/specialised_bifunctor.vlt.md`) is not a lowering oracle: each member of each instance is copied once per constructor it is called at, as `__vlt_bimap_result`, and the instance needs no `voltaic::lowering` attribute. Templates crossed files at #79 (doc 103 §6.6): an `import crate.a.both` copies `a.vlt`'s published template in the caller (`crates/voltaic-cli/tests/cross_file_template.rs`), and a template naming an unpublished item of its home file is `VLT0135`; across crates is still to come. An instance over `Iterator` (`crates/voltaic-cli/tests/run/iterator_instance.vlt.md`, doc 103 §6.4) writes `m<x>` as `impl Iterator<Item = X>`, and under `closure, repeated` a row whose source is a name bound outside the closure that runs it is `VLT0134`. A `parameter` instance (`crates/voltaic-cli/tests/run/parameter_state.vlt.md`, doc 103 §6.3) is never a Rust type: a function returning it takes the state as its last parameter, and a stateful value outside a `do` row, a tail or a call given the state is `VLT0133`. Under `closure, static` (`crates/voltaic-cli/tests/run/effect_instance.vlt.md`, doc 103 §6.5, for id_effect's `Effect`) a written non-`'static` borrow used after the first row is `VLT0134` too, and no template is copied. An instance over `Future` (`crates/voltaic-cli/tests/run/future_instance.vlt.md`, doc 103 §6.7) makes a tail `do` an `async fn` and any other `do` an `async move` block |
| Instances over a type constructor, `instance C (T a)` | `SUGARED` | `crates/voltaic-cli/tests/run/specialised_result.vlt.md`, `crates/voltaic-cli/tests/run/constructor_class_block.vlt.md` — plan 105. In 4.0 an instance over a type constructor is a top-level class block, the header with `instance` deleted (#530): `Monad (Result e)` for a foreign type, and `Monad Parser` for a type the same file declares, which a block under `data Parser` could not say (#779), bare or partly applied, `Bifunctor (Tagged t)` (#523, `crates/voltaic-cli/tests/migrate4/headers/applied.migrated.vlt.md`). The 3.x `instance` header still builds until #527. The parenthesised target is a constructor and its **remaining** arguments, so `m x` means `Result<x, e>` and `e` stays a Rust generic on each copy: the call at `Result<_, String>` and the one at `Result<_, ParseIntError>` share one `__vlt_both_result`. `Monad Option` is the case with none. The instance emits no `impl` — its `bind` and `pure` are the lowering, read and inlined — so it is erased, and its comments move to the next item kept (`crates/voltaic-cli/tests/run/erased_comments.vlt`). An instance argument named like a template's type variable is `VLT0129` |
| Receiver patterns | `SUGARED` | `crates/voltaic-cli/tests/run/receiver_patterns.vlt.md`, `crates/voltaic-cli/tests/run/receiver_blanket.vlt.md` — plan 98 leaves 2 and 4 (Industrial/voltaic#31). `area (s Square) = s.side * s.side` names the receiver's type in a parameter and is a member of `Square`: of the class declared above it (or published in a sidecar) that requires `area`, otherwise of the inherent impl. Constants are `SIDES Square = 4` (a class's) and `const CORNERS Square : u32 = 4` (inherent), associated types `type Item Square = f64`, and a member with no receiver `Square.unit : Self` then `Square.unit = …`. A receiver may carry lifetimes and type variables, as in `(r Reader<'a>)`. `(s impl Display)` is the blanket `impl<S: Display> K for S`. The emitted Rust is what the `instance` header writes, byte for byte (`crates/voltaic-driver/tests/attach.rs`). A type missing a required member is `VLT0310`; an argument that is itself a type expression is `VLT0104` |
| Modules, inline and nested | `SUGARED` | `examples/module.vlt.md` — `module` |
| Items in a function body | `SUGARED` | `examples/local.vlt.md` — plan 55 leaf 5. A `data`, `class`, class block, `import`, `const` or `type` is a block element and lowers to the nested Rust item. `test` is refused (`VLT0112`: rustc does not collect a nested `#[test]`) and `module` is out of scope, a bodiless one loading a file |
| `use` declarations, groups, globs, aliases | `SUGARED` | `examples/module.vlt.md` — `import`; its deletion is declined for 3.0 (`docs/DECLINED.md`, #350); `voltaic migrate --imports` removes the imports the resolver proves |
| Nested `fn` items | `SUGARED` | `examples/wheres.vlt.md` — plan 61 leaf 0. A `where` entry may be a **function**, declared exactly as at module scope: a signature line and one or more equation rows, which emit as a nested `fn`. Mutual recursion among them needs no ordering, because Rust items are order-independent inside a block. Voltaic's `where` had no graded row at all until this one — which is why plan 61's criterion 8 was free, and why it should not have been |
| Visibility modifiers | `SUGARED` | `examples/visibility.vlt.md` — **added 2026-11-14** by row 104 leaf 1, which found this had no row at all. `pub` is `pub`, `pub(crate)` is `pub(crate)`, and `pub(in path.to)` is `pub(in path::to)` (`export` was the spelling until #348 and is VLT0118 now); `Visibility` in `crates/voltaic-ast/vlt/item.vlt.md` carries all five forms including `super`. Private is the default and unspelled, as it is in Rust. The construct was reachable and exampled for a whole generation and simply ungraded, which is the gap a completeness pass exists to catch: neither `grammar_inventory` nor `construct_coverage` can notice a row that is **absent**, because both start from this document's rows |
| Attributes, inner and outer | `PASSTHROUGH` | `examples/attributes.vlt.md` — Rust's own `#[…]`, plan 36. **Two exceptions:** plan 53's `#[voltaic::allow(unwrap)]` is *consumed* by the emitter, and plan 105's `#[voltaic::lowering(…)]` by the driver's erasure (the row below), and neither reaches the `.vrs`, because an un-consumed `voltaic::` attribute is rustc's `E0433` — a hard error, not an unknown lint. **Placement** (leaf v5): on imports, items, statements, pattern rows (`examples/case.vlt.md`), equations that become `match` arms (`examples/guards.vlt.md`) and class `type`/`const` members; above the only equation of a function that binds every parameter it is `VLT0103` (`crates/voltaic-cli/tests/ui/equation_attribute.vlt.md`). An attributed parameterless binding is a function, never a `const`. Doc 87 §11 has the table |
| The `voltaic::export` attribute | `SUGARED` | `crates/voltaic-driver/tests/export/scorer.vlt.md` — row 121, doc 119 §2 (#159). The third `voltaic::` attribute the compiler **consumes**: `@voltaic::export <crate>` above a `pub` function becomes `#[<crate>::pyfunction]`, and `@!voltaic::export <crate> module = <name>` once in the crate root writes `#[<crate>::pymodule] #[pyo3(name = "<name>")] mod __vlt_python { #[pymodule_export] use super::f; }`. The author names the crate. Types are checked on the solved judgement: `VLT0903`, `VLT0904`, `VLT0905` |
| The `voltaic::lowering` attribute | `SUGARED` | `crates/voltaic-cli/tests/run/specialised_option.vlt.md` (`statement`), `crates/voltaic-cli/tests/run/specialised_closure.vlt.md` (`closure`) — plan 105, doc 103 §4. The second `voltaic::` attribute the compiler **consumes**: it sits on a higher-kinded instance, picks how that instance's `do` is written, and is dropped with the instance it labels. `statement` requires `bind m f = f m?`, and a `do` at a function body's tail whose declared return is the constructor becomes `let p = e?;` rows in that body, anywhere else a `try` block. `closure` requires `bind m f = .method f m`, and the `do` becomes exactly the nested `move` closures `do .method` writes — `run.rs` asserts the `.and_then(move \|` text against `tests/golden/bind.vrs`. `statement lift = <path>` (`crates/voltaic-cli/tests/run/lift_instance.vlt.md`, #51, doc 103 §6.8) requires `bind m f = f m.await` and makes every `do` at the type one block, `<path>(async move { let p = e.await; … })`, the path being the author's: a final `pure x` row is the block's value `x`, any other final row is awaited, a function body is lifted rather than made `async`, and a template is not copied at such an instance. `resumable derives = "<traits>"` (`crates/voltaic-cli/tests/run/resumable_do.vlt.md`, #54, doc 125) requires `bind m f = f m` and makes the `do` that is the whole body of the one function returning the type a `pub enum` of that name, one `__vlt_at<N>` variant per bind holding the values live there plus `Done(a)`, with a `step(self) -> Self` method, the listed derives and a `__VLT_SHAPE` constant from the definition hash; binds may sit in an `if` branch or a cursor loop over a named collection, a bind in a bare `loop` is `VLT0187`, one elsewhere is `VLT0186`, an unsolved live value `VLT0188` and a live borrow `VLT0134`. A missing, repeated or unknown attribute, or a `bind` or `pure` outside those shapes, is `VLT0131` |
| The `voltaic::provide` attribute | `SUGARED` | `crates/voltaic-cli/tests/provide/app.vlt.md` — **added 2026-12-20** (#149, doc 124), on the owner's rulings of 2026-12-12. A type provider: `@voltaic::provide "app.sql"` above an inline `module db` fills the module with one `pub data` per `CREATE TABLE` and `CREATE TYPE … AS ENUM` of a PostgreSQL DDL subset, before Lattice runs, so the generated types are ordinary declarations. The attribute is **consumed**, and a `@derive` on the module moves to every generated type. Table and enum names become PascalCase with no singularising (`users` is `Users`), labels become variants the same way, columns keep their names (`type` is `r#type`), a nullable column is `Option`, and `bigint`/`text`/`double precision`/… map to `std` types; any other SQL type is mapped on the attribute, as in `uuid = uuid::Uuid`, or refused. The path is relative to the `.vlt` and must stay inside the repository; its content joins the `compile_dir` cache key and `watch` rebuilds on it. The attribute off an inline module, or an unknown format, is `VLT0180`; a bad path `VLT0181`; a statement or clause outside the subset `VLT0182`, naming its line; an unmapped type `VLT0183`; a name clash `VLT0184` (the `provide_*` UI cases, as in `crates/voltaic-cli/tests/ui/provide_unmapped.vlt.md`). Built in, with a closed table of formats: no hook runs user code **Widened 2026-12-21** (#149, doc 124 §8 to §10): the path may also name a directory of `.sql` migrations, applied in name order (`crates/voltaic-cli/tests/provide/ledger.vlt.md`), or a JSON Schema `.json` file (`crates/voltaic-cli/tests/provide/events.vlt.md`). No new syntax: the attribute is the one the seed already parses. |
| The `lazy` attribute | `SUGARED` | `examples/lazy.vlt.md` (a local), `examples/lazy_static.vlt.md` (module scope) — #137, doc 116. `@lazy` on the line above a binding defers its value to the first use and keeps it. A local `x = e` becomes `let x = std::cell::LazyCell::new(move \|\| e);`, with `LazyCell<T, _>` when the binding is ascribed; a parameterless module-scope binding becomes `static name: std::sync::LazyLock<T> = std::sync::LazyLock::new(\|\| e);`, keeping the author's name with `#[allow(non_upper_case_globals)]` when it is not upper case. Every value use of the name reads `*name`, and a receiver reads `name.method()` through `Deref`; Lattice sees `T`, and `voltaic sig` and the inlay hints show `@lazy T`. Moving a non-`Copy` value out is rustc's `E0507`, and a captured borrow that does not live long enough is rustc's too. The attribute is consumed and never reaches the `.vrs`. `@lazy` on anything that is not a binding is `VLT0160`, and on a binding of the wrong shape (parameters, more than one equation, no signature at module scope, generic, `const`/`async`, `mut`, a destructuring pattern, an `else` fallback) `VLT0161`. Laziness **by default** is declined (`docs/DECLINED.md`). No keyword is added, and the generation-2 seed already parses the attribute |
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

### `examples/const_eval.vlt.md`

```voltaic
step : u32 -> u32
step c =
  | c & 1 == 1 = 0xEDB88320 ^ c >> 1
  | _          = c >> 1

CRC_TABLE : [u32; 256] = [(0..8).fold (i as u32) (c _ -> step c) | i in 0..256]
MESSAGE : &[u8; 9] = b"123456789"

CHECK : u32 = MESSAGE.fold 0xFFFFFFFF (c b -> CRC_TABLE[((c ^ b as u32) & 0xFF) as usize] ^ c >> 8) ^ 0xFFFFFFFF
PRIMES : [u32; 5] = [2, 3, 5, 7, 11]

SQUARES : [u32; 5] = [p * p | p in PRIMES]

GRID : [u32; 6] = [r * 10 + c | r in 0..2, c in 0..3]

TRIANGLE : u32 = (1..=10).fold 0 (total n -> total + n)

parity : u32 -> u8
parity n =
  | n % 2 is 0 = 0
  | _          = 1

PARITIES : [u8; 5] = [parity p | p in PRIMES]

main =
  print "{(CRC_TABLE[1]) | 08x}"
  print "{(CRC_TABLE[255]) | 08x}"
  print "{CHECK | 08x}"
  print "{SQUARES | ?}"
  print "{GRID | ?}"
  print "{TRIANGLE}"
  print "{PARITIES | ?}"
```

### `examples/async.vlt.md`

```voltaic
import core.future.Future
import core.task.{Context, Poll, Waker}

block_on : Future f => f -> f.Output
block_on fut =
  boxed = Box.pin fut
  waker = Waker.noop!
  cx    = Context.from_waker waker
  loop
    | boxed.as_mut!.poll (&mut cx) is Poll.Ready v =
      break v

@async
double : i32 -> i32
double n = n * 2

quadruple : i32 -> i32
quadruple n =
  once <- double n
  twice <- double once
  twice

@async
noop : ()
noop = ()

announce : ()
announce =
  <- noop!
  print "announced"

combined : i32
combined =
  a <- double 3
  b <- quadruple 5
  a + b

deferred : i32
deferred =
  @async
  work =
    n <- double 7
    n + 1
  n <- work
  n

owned_len : String -> impl Future<Output = usize> + Send + 'static
owned_len s = async move
  trimmed = s.trim!
  trimmed.len!

main =
  print "{(block_on (double 21))}"
  print "{(block_on (quadruple 2))}"
  print "{(block_on (combined!))}"
  print "{(block_on (deferred!))}"
  block_on $ announce!
  name = String.from "voltaic"
  print "{(block_on (owned_len name))}"
```

### `examples/extern_export.vlt.md`

```voltaic
@unsafe no_mangle
pub voltaic_increment : extern "C" i32 -> i32
voltaic_increment n = n + 1

rust """
  unsafe extern "C" fn halve(n: u32) -> u32 {{
      n / 2
  }}
"""

main =
  print "{(voltaic_increment 41)}"
  h = rust
    unsafe { halve(84) }
  print "{h}"
```

### `examples/data.vlt.md`

```voltaic
@derive Debug
data Event
  = Click
  | Close

@repr transparent
data Meters f64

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

main =
  print "{(describe Close)}"
  print "{(describe Click)}"
  print "{(depth (Meters 5.0))}"
  print "{(depth (Meters 1.5))}"
  print "{(warmer (Celsius 20.0))}"
  print "{(label Marker)}"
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
  label = name.clone!

  Door Closed
    open : Self -> Door Open
    open = Door
      name: it.name
      opened: it.opened + 1

  Door Open
    close : Self -> Door Closed
    close = Door name: it.name opened: it.opened

shut : String -> Door Closed
shut name = Door name: name opened: 0

times : DoorState s => &Door s -> u32
times (Door { opened }) = *opened

main =
  door = shut $ "front".to_string!
  print "{door.label!} is closed"
  opened = door.open!
  print "{opened.label!} is open"
  closed = opened.close!
  print "{closed.label!} opened {(times (&closed))} time"
  bare = (String.new!, 0u32)
  print "{(std.mem.size_of_val (&closed) == std.mem.size_of_val (&bare))}"
```

### `examples/ranged.vlt.md`

```voltaic
data Percent = 0..=100

pub data Port = 1..=65535 u16

data Offset = -12..=14

progress : Percent -> String
progress p = format "{(p.get!)}%"

main =
  done : Percent = 100
  print "{(progress done)}"
  half = Percent.new 50
  print "{(half.is_some!)}"
  beyond = Percent.new 101
  print "{(beyond.is_none!)}"
  http : Port = 8080
  print "{(u16.from http)}"
  zone : Offset = -5
  print "{(zone.get!)}"
```

### `examples/generic.vlt.md`

```voltaic
@voltaic::allow unwrap
largest : Ord t => Option t -> t
largest xs = best
  where
    best = xs.into_iter!.max!.unwrap!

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

adder : i32 -> (i32 -> i32)
adder n = x -> x + n

apply : (i32 -> i32) -> i32 -> i32
apply f x = f x

shown : &dyn std.fmt.Display -> String
shown d = d.to_string!

area : f64 -> f64 -> f64
area w h = scaled
  where
    base   = w * h
    scaled = base * 2.0

main =
  print "{(add 1 2)}"
  print "{(pick 7 "ignored")}"
  print "{(first "borrowed")}"
  print "{(area 3.0 4.0)}"
  print "{(largest (Some 3))}"
  print "{(summed (3, 4))}"
  print "{(apply (adder 2) 40)}"
  print "{(shown (&99))}"
```

### `examples/wrapped_data.vlt.md`

```voltaic
data User
  name  (f String)
  email (f String)

type Id a = a

finalise : User Option -> Option (User Id)
finalise draft =
  | draft.name.clone! is Some name and draft.email.clone! is Some email = Some $ User name: name email: email
  | _                                                                   = None

entries : User Vec -> usize
entries many = many.name.len! + many.email.len!

main =
  draft : User Option = User
    name: Some $ "Ada".to_string!
    email: Some $ "ada@example.org".to_string!
  print "{(finalise draft) | ?}"

  partial : User Option = User
    name: Some $ "Grace".to_string!
    email: None
  print "{(finalise partial) | ?}"

  many : User Vec = User name: (["Ada".to_string!, "Grace".to_string!].to_vec!) email: Vec.new!
  print "{(entries many)}"
```

### `examples/constants.vlt.md`

```voltaic
MAX : usize = 1024

rust """
  static GREETING: &'static str = "hello";
"""

pub LIMIT : usize = 8

pub(crate) SCALE : u32 = 3

square : u32 -> u32
square n = n * n

scaled : u32 -> u32
scaled n = n * SCALE

main =
  print "{MAX}"
  print "{GREETING}"
  print "{LIMIT}"
  print "{(square 7)}"
  print "{(scaled 4)}"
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
    first : &Self -> Self.Item
    first = side

  std.fmt.Display
    fmt : &Self -> &mut std.fmt.Formatter<'_> -> std.fmt.Result
    fmt it f = write f "square of {it.side}"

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

SIDES Square = 4

SIDES Circle = 0

class Container
  type Item

  type Pair<T>

  first : &Self -> Self.Item

type Item Square = f64
type Pair<T> Square = (T, T)

@doc alias "vertices"
pub const CORNERS Square : u32 = 4

main =
  s = Square side: 2.0
  c = Circle radius: 1.0
  print "{(.area s)}"
  print "{(.describe s)}"
  print "{(.perimeter s)}"
  print "{(.first s)}"
  print "{(.area c)}"
  print "{(.describe c)}"
  print "{Square.SIDES}"
  print "{Circle.SIDES}"
  print "{s}"
  print "{Square.CORNERS}"
```

### `examples/receiver.vlt.md`

```voltaic
import std.fmt.Debug

@derive Debug
data Counter
  value u32

  Tally
    current : u32
    current = value

    bump : ()
    bump =
      value += 1

    total : Self -> u32
    total = value

    plus : u32 -> u32
    plus n = value + n

    minus : u32 -> u32
    minus n = value - n

    label : String
    label = value.to_string!

class Debug => Tally
  current : &Self -> u32

  bump : &mut Self -> ()
  total : Self -> u32

  plus : &Self -> u32 -> u32

  minus : &Self -> u32 -> u32

  start : u32 -> Self

  label : &Self -> String

Counter.start : u32 -> Self
Counter.start n = Counter value: n

class Scale t
  times : &Self -> t -> f64

@repr transparent
data Meters f64

  Scale f64
    times : &Self -> f64 -> f64
    times k = it.0 * k

  Scale u32
    times : &Self -> u32 -> f64
    times k = it.0 * f64.from k

main =
  c = Counter.start 3
  print "{(.current c)}"
  c.bump!
  print "{(.current c)}"
  print "{(.plus 10 c)}"
  print "{(.minus 1 c)}"
  print "{(.label (&c))}"
  print "{(.total c)}"
  m = Meters 4.0
  wide = 1.5 : f64
  print "{(.times wide m)}"
  narrow = 2 : u32
  print "{(.times narrow m)}"
```

### `examples/binder.vlt.md`

```voltaic
import std.fmt.Display

first_of : [u8; N] -> u8
first_of xs = xs[0]

shout : Into String t => t -> String
shout x = x.into!

total : IntoIterator (Item = u64) i => i -> u64 where i.IntoIter: Clone
total xs = xs.into_iter!.sum!

width : ?Sized t => &t -> usize
width _ = 4

widen : From t u => t -> u
widen x = x.into!

longer : &'a str -> &'b str -> usize where 'b: 'a
longer a b = a.len! + b.len!

trimmed : f -> String where for<'a> f: Fn(&'a str) -> &'a str
trimmed f = (f "  x  ").to_string!

class Describe
  describe : &Self -> String

Display t => Describe t
  describe : &Self -> String
  describe it = format "<{it}>"

main =
  bytes   = [7u8; 3]
  n : u64 = widen 5u32
  nums = [1u64, 2u64, 3u64]
  print "{(first_of bytes)}"
  print "{(shout "hi")}"
  print "{(total nums)}"
  print "{(width "abcd")}"
  print "{n}"
  print "{(longer "ab" "cde")}"
  print "{(trimmed str.trim)}"
  print "{(.describe (&9))}"
```

### `examples/module.vlt.md`

```voltaic
import std.collections.BTreeMap as Sorted

import std.fmt.{self, Write}

module inner
  pub hello : &'static str
  hello = "hi"

  pub module deeper
    pub deep : u32
    deep = 1

  test "inner sees its own module"
    assert $ hello! == "hi"

sizes : usize
sizes = a.len! + b.len!
  where
    a = HashMap.new! : HashMap String u32
    b = Sorted.new! : Sorted String u32

write_ok : &mut String -> fmt.Result
write_ok s = s.write_str "ok"

main =
  print "{sizes}"
  print "{inner.hello}"
  print "{inner.deeper.deep}"
  buffer = String.new! : String
  print "{(.is_ok (write_ok buffer))}"

test "the file has its own test module"
  assert $ sizes == 0
```

### `examples/local.vlt.md`

```voltaic
describe : i32 -> String
describe n =
  import std.cmp.max

  class Named
    name : &Self -> &'static str

  @derive Debug
  data Shade
    = Pale
    | Deep

    Named
      name : &Self -> &'static str
      name =
        | it is Deep = "deep"
        | it is Pale = "pale"

  data Bad
    = Negative u32 "negative: {0}"

  const LIMIT : i32 = 5

  type Level = i32

  lifted : Level = max n LIMIT

  shade =
    | lifted > LIMIT = Deep
    | _              = Pale

  "{.name shade} {LIMIT} {Negative 2} {shade | ?}"

main =
  print "{(describe 9)}"
  print "{(describe 1)}"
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

OFFSET : u64 = 10

offsets : u64 -> u64
offsets n = total
  where
    total   = shifted + OFFSET
    shifted = n + OFFSET

clamped : u64 -> u64
clamped n =
  | n > ceiling = ceiling
  | _           = n + margin
  where
    ceiling = 100
    margin  = 1

main =
  print "{(area 3.0)}"
  print "{(chain 5)}"
  print "{(parity 4)}"
  print "{(parity 5)}"
  print "{(mixed 10)}"
  print "{(offsets 1)}"
  print "{(clamped 7)} {(clamped 500)}"
```

### `examples/visibility.vlt.md`

```voltaic
@derive Debug
pub data Point
  pub x f64
  y     f64

@repr transparent
pub data Qid (pub u64)

@repr transparent
pub data Label (Box<str>)

pub(crate) type Depth = f64

pub(crate) area : &Point -> Depth
area p = p.x * p.y

double : Depth -> Depth
double d = d * 2.0

main =
  p = Point x: 3.0 y: 4.0
  print "{p.x}"
  print "{(area p)}"
  print "{(double (area p))}"
  q = Qid 7
  l = Label $ Box.from "seven"
  print "{q.0} {l.0}"
```

### `examples/attributes.vlt.md`

```voltaic
@!allow clippy::needless_return

@derive Debug Clone
data Point
  x f64
  y f64

@derive Debug Clone PartialEq
@repr transparent
data Tally u32

@inline
magnitude : &Point -> f64
magnitude p = p.x * p.x + p.y * p.y

@allow non_upper_case_globals
threshold : f64 = 2.0

counted : u32 -> String
counted n = "{Tally n == Tally 7} {.clone (Tally n) | ?}"

@must_use "a magnitude is worth looking at"
scaled : &Point -> f64
scaled p = magnitude p * threshold

@voltaic::opaque
pub across : f64 -> f64 -> f64
across x y = x + y

main =
  p = Point x: 3.0 y: 4.0
  print "{(magnitude p)}"
  print "{(scaled p)}"
  print "{(counted 7)}"
  print "{(counted 3)}"
  print "{(across p.x p.y)}"
```

### `examples/lazy.vlt.md`

```voltaic
expensive : u64 -> u64
expensive n =
  print "computing {n} squared"
  n * n

main =
  @lazy
  answer = expensive 7
  print "nothing computed yet"
  print "first use: {answer}"
  print "second use: {answer + 1}"
  doubled = answer * 2
  print "third use: {doubled}"
  @lazy
  shout = "lazy".to_uppercase!
  print "{(shout.len!)} letters in {(&shout)}"
```

Also cited above, and shown in the section that cites it first: `examples/hello.vlt.md` (section `lexical-structure`).

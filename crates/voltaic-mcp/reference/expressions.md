# Voltaic reference: 1.4 Expressions

Section `expressions` of the Voltaic language reference, `docs/GRAMMAR.md` §1.4 Expressions. `voltaic_reference` with no `section` lists every section. Generated from `docs/GRAMMAR.md` §1, `examples/` and the diagnostic code table by `crates/voltaic-mcp/tests/reference.rs`; do not edit it by hand. Regenerate with `VOLTAIC_UPDATE=1 cargo test -p voltaic-mcp --test reference`.

A grade of `PASSTHROUGH` means the Rust construct is written unchanged; `SUGARED` means it is reached through a different spelling, given in the note.

## Constructs that work

| Construct | Grade | Evidence and note |
|---|---|---|
| Operators and precedence | `PASSTHROUGH` | `examples/expressions.vlt.md` — `and`, `or` and `not` stand at the rungs of `&&`, `\|\|` and `!` (#506; the row *Boolean words* below) |
| Boolean words `and` `or` `not` | `SUGARED` | `crates/voltaic-cli/tests/run/not_precedence.vlt.md` — #506, doc 139 §3. The 4.0 spellings of `&&`, `\|\|` and `!`, at the same rungs and building the same nodes, so the Rust is byte-identical. `or` is a keyword; `and` and `not` are still names in the window and read as operators only where an operand follows. `not` is also bitwise not. Both spellings parse until batch 10 (`crates/voltaic-parser/tests/both_spellings/words_40.vlt.md`) |
| Chained comparisons | `SUGARED` | `crates/voltaic-cli/tests/run/chained_comparison.vlt.md` — #147. `0 <= i < n` is `0 <= i && i < n`, as in Python. A chain runs one way: `<` and `<=` together, or `>` and `>=` together. A mixed chain (`a < b > c`) and any chain through `==` or `!=` is `VLT0125` (`crates/voltaic-cli/tests/ui/chained_comparison_direction.vlt.md`), whose help spells the `&&`. A middle operand that is a name, a path or a literal is written twice; any other middle is bound once to a `__vlt_m` reference in a block, so a call in the middle runs once, and an operand after a failed comparison is not evaluated. `(a < b) < c` keeps comparing a `bool`, so rustc still judges it. Rust rejects every chained comparison, so no program that compiled before changes |
| Broadcasting `.+ .- .* ./` | `SUGARED` | `examples/broadcast.vlt.md` — #146, reinstating doc 03 §10.2's operators against doc 18 §7's deletion, on the owner's rulings of 2026-12-12. Each is one token and binds like its scalar operator. **Lattice picks the lowering from both operands' inferred types**, which is doc 90–92's licence to compute what the emitter writes: two slices or `Vec`s (or a mix with an array) become `a.iter().zip(b.iter()).map(…)` after one `assert_eq!` on the lengths, so a function holding one gains `panic` in its row and `voltaic sig --deny panic` sees it; two arrays become `std::array::from_fn::<_, N, _>(…)` with both bound in one `[&a, &b]`, so a length mismatch is rustc's `E0308` against the `.vlt` (`crates/voltaic-cli/tests/check/broadcast_unequal_arrays.vlt.md`); a number on exactly one side maps over the other. Operands are evaluated once, in a `match`. The result of a zip or a map is an iterator, which the caller collects. A broadcast whose operand type Lattice cannot tell is refused, never guessed (`crates/voltaic-cli/tests/ui/broadcast_unknown.vlt.md`), and so are an iterator, whose length cannot be checked (`crates/voltaic-cli/tests/ui/broadcast_stream.vlt.md`), a broadcast over another broadcast (`crates/voltaic-cli/tests/ui/broadcast_nested.vlt.md`), two numbers (`crates/voltaic-cli/tests/ui/broadcast_scalars.vlt.md`), any other type (`crates/voltaic-cli/tests/ui/broadcast_foreign.vlt.md`) and a section such as `(.* 2)` (`crates/voltaic-cli/tests/ui/broadcast_section.vlt.md`), each `VLT0139` |
| Parallel comprehension `par [...]` | `SUGARED` | `examples/parallel.vlt.md` — #154, on the owner's rulings of 2026-12-12. `par [square n \| n in xs]` runs the body on several threads and returns the list the sequential comprehension would, **in the same order**. It lowers to `std::thread::scope`: the first generator's source is collected on the calling thread, cut into one chunk per `available_parallelism ()` (falling back to 1, no minimum chunk size, no override), and each chunk runs the sequential comprehension on its own worker, guards and later generators included; the workers are joined in order. Nothing outside `std` is named, and `docs/DECLINED.md` records that this is not an executor: OS threads only, no `async` in the body. **The body's row may hold only `panic`**: `io`, `mut`, `async`, `fail`, `none` and `diverge` are `VLT0154`, as is a body calling a function parameter, whose row is its caller's. A local assignment inside a called function counts as `mut`, and since #153 numeric recursion as `diverge`, so both are refused. `Send` and `Sync` are rustc's. A worker's panic is re-raised with `std::panic::resume_unwind` and its own payload, and the expression's row gains `panic`. A nested `par` is allowed and oversubscribes. `par` is a **contextual word**, the construct only directly before `[`; a list literal there is `VLT0154`, and a function named `par` is applied to a list with `$`. Set and map comprehensions take no `par` in v1 (`docs/108 - 110 - Safe Data Parallelism.md`). The compiler never writes `par`; since #528 the language server offers it, as the lint `VLT1007` (`allow` by default) and a code action, on a sequential list comprehension whose body `par` admits, whose types are known-sendable and whose body is not trivial (`crates/voltaic-cli/tests/lint/par_eligible.vlt.md`, doc 141 §8) |
| Borrow, mutable borrow and clone at a use | `SUGARED` | `crates/voltaic-cli/tests/run/mode_ascription.vlt.md`. Plan 96 leaf 5, doc 86 §6.5. A mode name glued to an operand with `@` ascribes that mode: `a@clone` is `a.clone()`, `a@shared` is `&a`, `a@unique` is `&mut a`, and `a@owned` is `a`, pinned. `@clone` is the only way a `.clone()` reaches the output. A spaced `x @ p` is still the binding pattern, a bare `@name` is still `self.name`, and the four names are contextual, not keywords. The `&` and `&mut` prefixes still parse, and row 99 wave 8 (#289, done) infers the borrow of a non-receiver argument, and the `&` operator is kept for signed callees by decision (#344) |
| Borrows and `mut` inferred | `SUGARED` | `crates/voltaic-cli/tests/run/borrow_inferred_same_file.vlt.md`, `crates/voltaic-cli/tests/run/mut_inferred_assign.vlt.md` — #514, doc 141 §6, and #518, doc 141 §4. An argument written bare to a parameter typed `&T` or `&mut T` is emitted `&x` / `&mut x`, across files and methods through the sidecars; a binding, parameter or pattern binder written without `mut` is emitted `mut` when Lattice finds a use that mutates it (an assignment, a `&mut` borrow, a `&mut self` method, a called `FnMut` closure). A local named in a `rust` block is taken as possibly mutated. What Voltaic cannot see stays rustc's verdict, mapped back with a help (`crates/voltaic-cli/tests/check/borrow_unknown_callee.vlt.md`, `crates/voltaic-cli/tests/check/mut_unknown_receiver.vlt.md`); a move is never cloned (`crates/voltaic-cli/tests/check/borrow_moved_then_used.vlt.md`). The `migrate4/borrow` and `migrate4/mut` rewrites delete what the inference restores |
| Functional update through a path | `SUGARED` | `examples/optic.vlt.md`'s `over` — plan 88 leaf 3. `over (.addr.zip.code) doubled target` is `target.addr.zip.code = doubled(target.addr.zip.code)`: the path is said **once** in the source and twice in the output, because Rust has no other spelling for *apply through a place*. That is the construct's whole argument — two spellings of one path that must agree is the shape of a typo that type-checks, and `target.addr.zip.code := doubled target.addr.zip.town` compiles whenever both fields are the same type. The lowering is an **assignment through the place**, so nothing is moved, nothing is cloned and rustc judges the borrow; the emitted Rust is byte-identical to the `:=` form. The function is read as an *atom*, which is what lets it be a bare method reference — `over (.addr.city) .to_uppercase u` — because the place is a separate atom rather than the method's receiver. `over` is Voltaic's **fourth contextual keyword**, settled by three tokens: the word, `(`, then `.`. `VLT0127` refuses a selector that is not a path; an operator section cannot reach it, because the dispatch requires `(.` |
| Operator declaration | `SUGARED` | `examples/operator.vlt.md` — plan 90. **Rust has no custom operator at all**, and `docs/DECLINED.md` refused this for that reason — *"no Rust lowering target exists"* — which plan 90 §1.1 corrected: the surface already carries six operators Rust has no counterpart for, and every one lowers to an ordinary expression. `infixl 6 <+> = merge` gives an **existing** function a spelling and a fixity and emits no item, so `a <+> b` is `merge(a, b)`: nothing is declared, nothing renamed, and go-to-definition has somewhere real to go. A Haskell-style *definition* stays out of reach, because no Rust function can be named `<+>` and inventing one is the fabricated API doc 03 §8.7 refuses. The spelling set is **closed** — twelve `<` · *char* · `>` forms — which is what kept the lexer static where §1.3 priced a permanent pre-pass over raw source; an undeclared use is `VLT0123` from the parser, where declaration order is already known. Precedence is Haskell's 0-9, mapped to the even binding powers between `.` and `+` (`|>` was deleted by row 99 wave 3, #289, and is `VLT0118`), so every user operator binds looser than arithmetic. `infix` is non-associative by **diagnostic** (`VLT0125`), because a Pratt loop's powers can only group one way. `infix`/`infixl`/`infixr` are contextual, settled by a three-token lookahead |
| Method calls, field access | `SUGARED` | `examples/receiver_first.vlt.md`, `examples/comprehension.vlt.md`, `examples/application.vlt.md`. **Regraded by row 104 leaf 1**, and the row gained a citation rather than a grade: it cited only the last two, and **neither witnesses the receiver-first form** — the spelling row 103 wrote the whole compiler in, 8,479 call sites. `examples/receiver_first.vlt.md` does witness it and was simply not cited, which is a weaker defect than an unwitnessed row and a real one: the gate resolves a row's evidence and cannot tell that a *better* witness exists.<br><br>**Three forms, and position decides which.** `recv.name` with nothing after it is a **field read**. `recv.name args` is a **method call, receiver first**. `recv.name ()` is a method call taking **no** arguments — the parentheses are the whole difference from the field read, since `h.items.len` would select a field called `len`. A `.` in *head* position is still a call with the receiver **last**, so `.len xs` and `.insert k v m` both remain live; doc 97 §1.3 deletion 4 retires receiver-last from the compiler's own source, not from the language. `(.age)` is the selector because a `)` follows the name.<br><br>**Chaining needs no parentheses between zero-argument links** — `h.items.len ().count_ones ()` — on two type-free parser rules: no postfix is meaningful on a unit literal, so the `()` stays the empty argument list rather than becoming an argument; and an application continues its own postfix chain, without which the `?` in `x.ok ()?` would dangle. A link that **carries arguments** does need its receiver bracketed — `((h.items.iter ()).map (\n -> *n * 2)).collect ()` — because `(g x).y` is a legitimate expression and there is nothing type-free to decline.<br><br>A method whose name is a Voltaic keyword was **unspellable** until heimdall gap G19, which is what plan 55 leaf 7 bought back for one: `Ordering::then` was `VLT0103` while `then` was reserved, and `examples/control.vlt.md`'s `ordered` now writes it. Now **any keyword but `await` is a name after `.` and after `::`**, because only a name can stand there: `first.or fallback`, `.or fallback None`, `Option::or None fallback` (`examples/keyword_members.vlt.md`), and `e.catch ()`, `e.with ()`, `e.union ()` against a library's own methods (`crates/voltaic-cli/tests/run/keyword_members.vlt.md`). The emitter writes a member or path segment that Rust reserves as its raw identifier, so `e.type ()` is `e.r#type()`; `union`, only contextual in Rust, stays bare. A keyword as a *bare* identifier — a binder named `loop` or `is` — is still refused (`guard`, `case` and `of` were the examples here until row 99 wave 2 deleted them, #189 and #32; they are ordinary names now).<br><br>**A parenthesised field read is a value, and applying it calls the value**: `(m.f) x` emits `(m.f)(x)`, where `m.f x` is the method call `m.f(x)`. Until issue #20 both emitted `m.f(x)`, which rustc refuses as `E0599` when `f` is a field holding a function; `examples/function_pointer.vlt.md`. A deeper line that begins with `.name` continues the **whole chain**, also after a link that took arguments (#667, `crates/voltaic-cli/tests/run/chain_after_arguments.vlt.md`, `tree-sitter-voltaic/test/corpus/dot_chain_lines.txt`): `s`, then `.replace "a" "b"`, then `.to_uppercase ()` is `s.replace("a", "b").to_uppercase()`. It used to attach to the last argument. On one line a `.name` after an argument still belongs to that argument **4.0 (#509):** `recv.name!` is the no-argument call `recv.name ()`, and `(m.f)!` calls a field holding a function; both lower to the same node as the `()` spelling, which keeps working in the window (`crates/voltaic-cli/tests/run/bang_call.vlt.md`) |
| Function calls | `SUGARED` | `examples/hello.vlt.md` — parenless application, Haskell's rule (doc 18 §2.1). **4.0 (#509):** `f!` glued after a name, path, `.member` or `)` is the call with no arguments, `f ()`; an argument juxtaposed after it is `VLT0172` (`crates/voltaic-cli/tests/ui/bang_apply.vlt.md`) |
| Dotted paths `std.fs.read_to_string` | `SUGARED` | `crates/voltaic-cli/tests/run/dotted_paths.vlt.md` — #512, doc 141 §1. `.` separates modules, types and associated items as well as fields and methods; a chain whose head is a bare name is read by doc 141 §1.3's order (a value in scope, a module, a type, then letter case) by the driver pass `dotted`, into the `Path` the `::` spelling builds, so the Rust is byte-identical. `VLT0502` names an ambiguous head (`crates/voltaic-cli/tests/ui/dotted_ambiguous.vlt.md`), `VLT0503` an unknown one (`crates/voltaic-cli/tests/ui/dotted_unknown.vlt.md`). `::` still parses in the window; `migrate4/dotted` respells it |
| Argument labels | `SUGARED` | `crates/voltaic-cli/tests/run/argument_labels.vlt.md` — #148, reinstating doc 03 §8.2 against doc 18 §7's deletion. An argument may carry its parameter's name glued to a `:`, as in `transfer from: a to: b amount: 10`; the spaced `e : T` is still ascription, and inside `{ … }` (a map key, a record) a glued `k:` is never a label. **A string hole is not one of those since #648**: `"{clamp_to low: 0 high: 10 value: 15}"` labels its arguments like the same call outside the string and is checked the same way (`crates/voltaic-cli/tests/run/label_in_hole.vlt.md`, `crates/voltaic-cli/tests/ui/label_in_hole_wrong.vlt.md`); it used to read the first `:` as an ascription and emit a `let` rustc rejected. Each label is checked against the name the callee binds at that position and then **erased**: the Rust is the plain positional call `transfer(a, b, 10)`. Labels follow the declared order and never move an argument, so evaluation order is the order written and a labelled partial application (`scaled factor: 3`) is still a prefix. Any subset may be labelled. A position has a name only when every equation binds it with the same plain identifier. A wrong label (`crates/voltaic-cli/tests/ui/argument_label_wrong.vlt.md`), an out-of-order one (`crates/voltaic-cli/tests/ui/argument_label_order.vlt.md`), one on a position with no name (`crates/voltaic-cli/tests/ui/argument_label_unnamed.vlt.md`) and one on a callee Voltaic cannot see — not one function of that name in the file, or a method, macro, path or computed callee (`crates/voltaic-cli/tests/ui/argument_label_foreign.vlt.md`) — are each `VLT0137` |
| Indexing | `PASSTHROUGH` | `examples/arrays.vlt.md` |
| Tuple indexing `.0` | `PASSTHROUGH` | `examples/destructuring.vlt.md` |
| Ranges | `PASSTHROUGH` | `examples/control.vlt.md` |
| Struct and record literals | `SUGARED` | `examples/record.vlt.md` — braces with `=` for values. **4.0 (#515, doc 141 §2):** built like a labelled call, `Point x: 1 y: 2` on one line or the constructor alone with one `label: value` per indented line beneath it, `x: x` the shorthand; the same `Expr::Record`, so the Rust is unchanged (`crates/voltaic-cli/tests/run/record_labelled.vlt.md`). A positional or tuple-labelled construction is `VLT0146` (`crates/voltaic-cli/tests/ui/record_positional.vlt.md`). Patterns keep their braces |
| Record update with a base | `SUGARED` | `crates/voltaic-cli/tests/run/record_labelled.vlt.md` — #515, doc 141 §2.2. `Point y: 7 ...q` lowers to `Point { y: 7, ..q }`, the spread last; the braced `q { y = 7 }` keeps working in the window |
| Array literals and repeats | `SUGARED` | `examples/arrays.vlt.md` — `[v; n]`, and `:: Vec<T>` for the growable form (plan 29) |
| Closures | `SUGARED` | `examples/expressions.vlt.md` — `\x -> e`; **4.0 (#507, doc 139 §4):** `x -> e` with no backslash at the start of an expression slot (after `(`, `[`, `,`, `=`, `$`, `->`, `else` or `move`), found by a scan to the `->`; a typed parameter is bracketed, `(c : char) -> …`. A bare lambda as a juxtaposed argument, or an unbracketed typed parameter, is `VLT0171` (`crates/voltaic-cli/tests/run/bare_lambda_positions.vlt.md`, `crates/voltaic-cli/tests/ui/lambda_bare_argument.vlt.md`) |
| The composed selector, `(.a.b.c)` | `SUGARED` | `examples/optic.vlt.md` — plan 88. `(.name)` selected **one** field; this selects a path, at any depth, and is what a sort key or a `map` actually wants. Graded here because leaf 0 found the old reading was not *absent* but **wrong**: `(.addr.city)` parsed as a selector of `addr` followed by a *method call* on the closure it produced, emitting `(\|__vlt_1\| __vlt_1.addr()).city(o)` — not Rust, no Voltaic diagnostic, and `E0282` from rustc. Milestone 9's worst class, found by writing the second dot. The **functional** setter is a different matter and is declined rather than missing: see `docs/DECLINED.md` |
| The application hole, `_` | `SUGARED` | `examples/hole.vlt.md` — plan 85. `_` in an **argument** position is a closure parameter, so *n* holes make an *n*-parameter closure and the callee is never consulted. It reaches what currying cannot: plan 56 §11.1 proved arity is knowable only for a bare name with an in-file signature, so a Rust path (`String::from _`), a method (`.insert "a" _ m`) and an imported name (`max _ 0`) were all uncurryable. It also abstracts over **any** position where currying takes a suffix. **`_` now has four jobs and position decides** — the other three are a pattern's wildcard, a type's inferred `_`, and the target of `:=`, all unchanged. It was never `VLT0101`: a bare `_` already emitted verbatim, so `add _ 2` gave `add(_, 2)` and rustc's *"`_` can only be used on the left-hand side of an assignment"*, which is still the answer for a hole with no enclosing application |
| A method awaiting its receiver | `SUGARED` | `examples/hole.vlt.md`'s `trimmed` — `.map (.trim _)`. **Unwritable before plan 85**, and the README's own table was wrong about it: `(.trim)` is the *selector*, because a `.name` followed by `)` selects a field, so it emitted `\|x\| x.trim` and rustc answered `E0615`, *"attempted to take value of method"*. A hole makes the receiver the closure's parameter, which is the `\|x\| x.trim()` the README claimed all along |
| A hole in a written signature, `_` | `SUGARED` | `crates/voltaic-cli/tests/run/signature_holes.vlt.md` — Industrial/voltaic#46 split A. A `_` in a function's written parameter or result type (`twice : u32 -> (u32, _, _)`, `bumped : _ -> u32`) is a Lattice hole the body solves, and the emitter writes the solved type, because rustc refuses `_` in an `fn` signature (E0121). A hole the body cannot solve is `VLT0168` (`crates/voltaic-cli/tests/ui/hole_unsolved.vlt.md`). A function with a hole is never generalised. This is the fourth job of `_` the row above names, *a type's inferred `_`*, now reaching signatures; a `_` in a binding's ascription is unchanged |
| A typed hole, `?name` | `SUGARED` | `crates/voltaic-cli/tests/ui/hole_unfilled.vlt.md` — Industrial/voltaic#53, doc 126. A `?` glued to a name, in prefix position or as an argument (`fee + ?amount`, `label ?value`), is a hole: an expression the language server fills and a build refuses, with `VLT0726` naming the type Lattice solved for it. A `?` after a space and before a glued name is never the postfix `?`, which stays as it is. The language server's code action on the hole offers what fits, ranked: locals of exactly the type, then parameters, then this file's functions returning the type with a `?` hole per argument (`crates/voltaic-lsp/tests/holes/`). It adds no keyword, and `_` keeps its jobs |
| Assignment to `_` | `PASSTHROUGH` | `examples/hole.vlt.md`, `crates/voltaic-cli/tests/run/assign_discard.vlt.md` — in 4.0, `_ = e` (#511, doc 140 §5.1), the discard `let _ = e;`; in 3.x, `_ := e` is Rust's discard assignment, `_ = e;`, and still builds in the window. Reachable since plan 54 and **in no corpus file until plan 85**, which is why `grammar.js` still parsed it as a wildcard pattern followed by an `ERROR`; the assignment row below lists five target shapes and did not list this one |
| `move` closures | `SUGARED` | `examples/generic.vlt.md`'s `adder` — `move \x -> x + n`, returned as an `impl Fn`; without `move` it is rustc's `E0373`. 4.0 (#507): `move x -> x + n` |
| `move` inferred where a closure escapes | `SUGARED` | `crates/voltaic-cli/tests/run/move_returned.vlt.md`, `crates/voltaic-cli/tests/run/move_thread.vlt.md` — #519, doc 141 §8. A closure written without `move` is emitted `move` when it escapes (a function's result, a `thread::spawn` argument, an adaptor kept past its scope) and captures a local by reference; `crates/voltaic-cli/tests/run/move_not_needed.vlt.md` is the case that stays plain. A callee Voltaic cannot see leaves it to rustc (`crates/voltaic-cli/tests/check/move_unknown_callee.vlt.md`). The `migrate4/move` rewrite deletes a written `move` the inference restores |
| Blocks as expressions | `SUGARED` | `examples/control.vlt.md` — an **indented block**, with an optional `'label`. Spelled `do` and `do 'label` until plan 55 leaf 7 retired the keyword: a block is an expression, so nothing announces one. The word stayed reserved, and plan 105 spent it on do-notation (the plain `do` row below); `do` as a name, or `do 'label`, is `VLT0114`. The three rows below are **modifiers on this one block**, not constructs of their own |
| `async` blocks | `SUGARED` | `examples/async.vlt.md` — plan 39; `work = async` and the block indented under it. Regraded at plan 55 leaf 7: `async`, `unsafe` and `try` were three `prefix` arms of one shape and are now one arm reading an adjective and then the block above. `async move` with the block indented beneath emits `async move { … }` (doc 03 §14.3, amended 2026-11-20): `tests/probes/id_effect/async_move_block.vlt.md` and `tests/probes/id_effect/from_async_move.vlt.md` (an example waits on a seed refresh: the g2 seed cannot read `async move`); on a non-block it is the error in `crates/voltaic-cli/tests/ui/async_move_not_block.vlt.md` |
| `do .method` — the named bind | `SUGARED` | `examples/bind.vlt.md` — plan 86, and **the only decline this project has ever lifted**. `docs/DECLINED.md` refused a *"general monadic comprehension"* for having to *"choose `flat_map` versus `and_then`"*, with the sole reopening venue *"revisit only if a type-free discrimination is found"*; plan 60's block modifier already was one. The fifth construct of the modifier shape and the only one whose modifier **names a method** — so unlike `try` and `async`, which read `<-` as a *postfix* and emit a statement per row, this folds the rows **rightwards into nested closures** with `move` on each, which is what doc 03 §10.1's comprehension already does. Nothing is fabricated, the final row included: choosing between `Ok`, `Some` and `iter::once` would be the inference §2 clause 1 forbids. Since plan 105 a `do` with no `.method` is plain do-notation, the row below; `do` as a name is still `VLT0114`, and the grammar reuses the `(reserved_word)` node so the word stays globally reserved. **Kept as sugar beside plain `do`** by the owner on 2026-12-07 (#81, doc 103 §6.1): it needs no class or instance, and a `closure` instance writes exactly its text by construction, so the two cannot drift |
| Plain `do` — do-notation over a specialised class | `SUGARED` | `crates/voltaic-cli/tests/run/specialised_option.vlt.md`, `crates/voltaic-cli/tests/run/plain_do_inferred.vlt.md` — plan 105, doc 103 §5. A `do` over an indented block of `<-` rows with **no** `.method` binds through the instance of a higher-kinded class, so the bind is the instance author's rather than the call site's. Which instance, first match wins: the template's `m`, inside a copy; the enclosing function's declared return, when the `do` is the body's tail; an ascription on the binding, `half : Option<u8> = do`; Lattice's inference over the rows. None of the four is `VLT0130` (`crates/voltaic-cli/tests/ui/unresolved_do.vlt.md`), never a guess. What is emitted is the instance's lowering — `let p = e?;` rows, a `try` block, or `do .method`'s chain — so the Rust holds no trait and no `bind` call, and `pure x` is the instance's own `pure`, inlined. This is the reservation plan 55 leaf 7 kept for plan 60's do-notation, spent |
| `?` operator | `PASSTHROUGH` | `examples/fallible.vlt.md` |
| `.await` | `SUGARED` | `examples/async.vlt.md` — the draw arrow `<-` (doc 30) |
| `as` casts | `PASSTHROUGH` | `crates/voltaic-cli/tests/run/cast.vlt.md` — Industrial/voltaic#133. `n as u8` is a contextual postfix and costs no keyword: `import … as` is an item-level form, so the two never meet. It binds as in Rust, tighter than every binary operator and looser than unary and application, so `a + b as u8` is `a + (b as u8)` and `f x as u8` is `(f x) as u8`; the type is read as one atom, so `n as u64 + 1` ends the type at the `+`. Lattice types a cast as its target and leaves the operand open, and rustc refuses a non-primitive one (`E0605`). An ascription still does not cast (doc 86 §10.1's correction): `n : u8` on an `i32` is `E0308`, gated by `crates/voltaic-cli/tests/check/ascription_does_not_convert.vlt.md`. Additive: no existing program changes its generated Rust |
| A pattern test as a value, `e is P` | `SUGARED` | `crates/voltaic-cli/tests/run/is_expression.vlt.md` — Industrial/voltaic#595, doc 133. `head is Some _` is a `bool` wherever a `bool` may stand: a binding's value, a lambda's body, under `!(…)`, an operand of `&&` and `\|\|`, an argument and inside brackets. Lowers to `matches!(head, Some(_))`. `is` binds as `==` does, tighter than `&&` and looser than arithmetic, and the pattern after it is the whole run, alternatives included. Outside a ladder condition the pattern may not bind a name — `VLT0140`, `crates/voltaic-cli/tests/ui/pattern_test_binds.vlt.md` — because a `bool` has nowhere to put one; a ladder row's `\| e is Some v =` is unchanged and still binds. **4.0 (#506):** `not (e is P)`, and `and`/`or` around a test; after `is`, `or` continues the pattern, and alternatives that run on into a value are `VLT0170`, whose help brackets the test (`crates/voltaic-cli/tests/ui/or_after_is.vlt.md`) |
| Macro invocations | `SUGARED` | `examples/macros.vlt.md` — plan 64. `name! \-> e`: `!` marks the name and a nullary lambda opens each argument, so no bracket appears. Interpolation splices, so `bail! \-> "no route for {id}"` reaches Rust as two arguments. Was `UNREACHABLE` for nineteen rows — doc 18 §7 spent `!` before any row implemented it, and plan 48 priced the gap at the figure `docs/CONFORMANCE.md` carries. **4.0 (#510, doc 139 §7):** `name a b`, a macro called like a function, when the callee is a `macro_rules!` of the file, an import under `@voltaic::macro`, or one of Rust's standard macros, and nothing nearer binds the name; `print` lowers to `println!` at every arity. A name that is both a function and a `macro_rules!` of the file is `VLT0174` (`crates/voltaic-cli/tests/run/macro_as_function.vlt.md`, `crates/voltaic-cli/tests/ui/macro_ambiguous.vlt.md`) |
| Macro invocation with a non-expression argument | `PASSTHROUGH` | `examples/macro_bodies.vlt.md` — row v2, regraded 2026-11-20 from `UNREACHABLE` (plan 81). A **verbatim body** — `name! { … }`, `name! ( … )`, `name! [ … ]`, the bracket right after the `!` or after spaces, or an indented block under a bare `name!` at the end of a line — is one lexer token copied through as Rust, so `matches!`'s pattern, `thread_local!`'s item and an `rsx!` DSL are all reachable. The bracket kind is kept, the indented form becomes `name! { … }`, and each body line maps to its own `.vlt` line. Nothing inside is Voltaic: `--`, `~` and `#{…}` are Rust text, and `//` comments survive. Brackets are balanced Rust's way — strings, raw strings, chars and comments do not count, a lifetime is not a char — and an unclosed body is `VLT0012` at its opener. `name! \-> e` is unchanged beside it. 4.0 (#510): the body is glued, `name!{…}`, `name![…]`, `name!(…)` |
| Turbofish `x.parse::<T>()` | `SUGARED` | `examples/hole.vlt.md` — **added 2026-11-14**, row 104 leaf 1; no row existed. Voltaic emits no `::<>` and needs none: the **ascription** pins the type and rustc infers the rest. `(s.parse ()) : Result<u32, ParseIntError>` lowers to a typed `let` binding, and `words : Vec<&str> = (s.split …).collect ()` likewise. So the construct is reachable through a different spelling, which is what `SUGARED` means — and the turbofish's usual job, disambiguating an inferred type parameter, is the one thing Lattice already has to do anyway. Writing `::<` in an expression is `VLT0118`, whose help spells the ascription (#637, `crates/voltaic-cli/tests/ui/turbofish.vlt.md`) |
| Inline Rust | `SUGARED` | `examples/reachability.vlt.md` — doc 01 §23.1, plan 45 leaf 1. No Rust equivalent: it *is* Rust. Plan 64 leaf 4 added the **expression** position and a layout-delimited body beside the `"""` string form, because a token-stream DSL's input is not a Voltaic expression and no value-passing shape can carry it |

## Constructs a program cannot write

- Qualified paths `<T as Trait>::f` (`UNREACHABLE`)
- `unsafe` blocks (`HATCHED`)

## Examples

One program per construct, as cited by the rows above first.

### `examples/broadcast.vlt.md`

```voltaic
revenue : &[f64] -> &[f64] -> f64
revenue prices quantities = (prices .* quantities).sum ()

spread : Vec i64 -> Vec i64 -> Vec i64
spread highs lows = (highs .- lows).collect ()

discounted : &[f64] -> f64 -> Vec f64
discounted prices rate = (prices .* rate).collect ()

reciprocals : &[f64] -> Vec f64
reciprocals xs = (1.0 ./ xs).collect ()

summed : [i32; 3] -> [i32; 3] -> [i32; 3]
summed a b = a .+ b

tripled : [i32; 3] -> [i32; 3]
tripled a = a .* 3

main : ()
main =
  println! \-> "{(revenue (&[1.5, 2.0]) (&[2.0, 3.0]))}"
  println! \-> "{(spread (vec! [10, 20]) (vec! [3, 5])) | ?}"
  println! \-> "{(discounted (&[10.0, 20.0]) 0.5) | ?}"
  println! \-> "{(reciprocals (&[2.0, 4.0])) | ?}"
  a = [1, 2, 3]
  b = [10, 20, 30]
  println! \-> "{(summed a b) | ?}"
  println! \-> "{(tripled a) | ?}"
  ()
```

### `examples/parallel.vlt.md`

```voltaic
square : u64 -> u64
square n = n * n

label : u64 -> String
label n = format! \-> "{n}"

main : ()
main =
  squares = par [square n | n in 1..21]
  println! \-> "{squares | ?}"

  sequential = [square n | n in 1..21]
  println! \-> "{(squares == sequential)}"

  odd = par [n * 3 | n in 1..21, n % 2 == 1]
  println! \-> "{odd | ?}"

  pairs = par [x * y | x in 1..4, y in 1..4, x != y]
  println! \-> "{pairs | ?}"

  starts = [27, 97, 871] : Vec u64
  labels = par [label s | s in starts]
  println! \-> "{labels | ?}"
  ()
```

### `examples/optic.vlt.md`

```voltaic
@derive Debug Clone Copy
data Zip
  code u32

@derive Debug Clone Copy
data Address
  zip Zip

@derive Debug Clone Copy
data Person
  age  u32
  addr Address

ages : &[Person] -> Vec u32
ages people = (people.iter ().map (.age)).collect ()

zips : &[Person] -> Vec Zip
zips people = (people.iter ().map (.addr.zip)).collect ()

codes : &[Person] -> Vec u32
codes people = (people.iter ().map (.addr.zip.code)).collect ()

doubled : u32 -> u32
doubled n = n * 2

succ : u32 -> u32
succ n = n + 1

main : ()
main =
  one = Person {
    age = 36,
    addr = Address {
      zip = Zip {
        code = 22,
      },
    },
  }
  two = Person {
    age = 24,
    addr = Address {
      zip = Zip {
        code = 11,
      },
    },
  }
  mut all : Vec Person = [one, two].into_iter ().collect ()
  println! \-> "{(ages (&all)) | ?}"
  println! \-> "{(codes (&all)) | ?}"
  println! \-> "{(.len (zips (&all)))}"
  (&mut all).sort_by_key (.addr.zip.code)
  println! \-> "{(codes (&all)) | ?}"
  mut target = one
  over (.addr.zip.code) doubled target
  println! \-> "{target.addr.zip.code}"
  over (.age) succ target
  println! \-> "{target.age}"
  ()
```

### `examples/operator.vlt.md`

```voltaic
merge : BTreeSet u32 -> BTreeSet u32 -> BTreeSet u32
merge a b =
  mut out = a
  out.extend b
  out

diff : u32 -> u32 -> u32
diff n m = n - m

set : &[u32] -> BTreeSet u32
set xs = xs.iter ().copied ().collect ()

infixl 6 <+> = merge

infixr 2 <-> = diff

infix 4 <=> = u32::max

pub main : ()
main =
  a      = set $ &[1, 2]
  b      = set $ &[2, 3]
  c      = set $ &[9]
  joined = a <+> b <+> c
  println! \-> "{joined | ?}"
  stepped = 9 <-> 4 <-> 2
  println! \-> "{stepped}"
  mixed = 9 <-> 2 + 3
  println! \-> "{mixed}"
  larger = 7 <=> 4
  println! \-> "{larger}"
  ()
```

### `examples/receiver_first.vlt.md`

```voltaic
raised : u64 -> u64
raised n = n.max 3

clamped : u64 -> u64
clamped n = n.clamp 2 8

located : &str -> Option usize
located s = ~s.find "h"

narrowed : u64 -> u64
narrowed n = (n.max 3).min 8

bits_of : &str -> u32
bits_of s = s.len ().count_ones ()

trimmed_width : &str -> usize
trimmed_width s = (s.trim ().replacen "a" "bb" 1).len ()

bumped : u64
bumped =
  base : u64 = 10
  add        = base.wrapping_add _
  add 5

main : ()
main =
  println! \-> "{(raised 1)} {(raised 9)}"
  println! \-> "{(clamped 1)} {(clamped 5)} {(clamped 99)}"
  println! \-> "{(.unwrap_or 99 (located "high"))} {(.unwrap_or 99 (located "zzz"))}"
  println! \-> "{(narrowed 1)} {(narrowed 5)} {(narrowed 99)}"
  println! \-> "{(bits_of "abc")} {(bits_of "")}"
  println! \-> "{(trimmed_width "  a  ")} {(trimmed_width "xyz")}"
  println! \-> "{bumped}"
  ()
```

### `examples/control.vlt.md`

```voltaic
classify : i32 -> ()
classify n =
  | n > 0 = println! \-> "positive"
  | n < 0 = println! \-> "negative"
  | _     = println! \-> "zero"
  ()

tier : i32 -> &'static str
tier n =
  | n > 9 = "big"
  | _     = "small"

labelled : i32 -> &'static str
labelled n =
  out =
    | n > 9 = "big"
    | n > 4 = "middling"
    | _     = "small"
  out

bracketed : i32 -> String
bracketed n = "{tier n}"

show : &str -> ()
show s =
  println! \-> "{s}"
  ()

bracketed_block : i32 -> ()
bracketed_block n =
  shown =
    | n > 9 = "big"
    | _     = "small"
  show shown
  ()

settle : i32
settle =
  mut n = 0
  loop
    | n > 5 && n % 2 == 0 =
      break
    n += 1
  n

countdown : i32 -> i32
countdown start =
  mut n     = start
  mut steps = 0
  loop
    | !(n > 0) =
      break
    n -= 2
    steps += 1
  steps

count_up : ()
count_up =
  mut it = (1..4).into_iter ()
  loop
    Some c = it.next () else break
    println! \-> "{c}"
  ()

nested : i32
nested =
  mut seen = 0
  'outer loop
    mut it = (1..9).into_iter ()
    loop
      Some d = it.next () else break
      seen += 1
      | d > 2 =
        break 'outer
  seen

first_square_over : i32 -> i32
first_square_over limit =
  found = 'search
    mut it = (1..20).into_iter ()
    loop
      Some c = it.next () else break
      | c * c > limit =
        break 'search c
    0
  found

first_divisor : i32 -> i32
first_divisor n =
  mut it = (2..20).into_iter ()
  loop
    Some d = it.next () else break
    | n % d == 0 =
      return d
  n

odd_sum : i32
odd_sum =
  mut total = 0
  mut it = (1..10).into_iter ()
  loop
    Some c = it.next () else break
    | c % 2 == 0 =
      continue
    total += c
  total

swapped : String
swapped =
  mut a = 1
  mut b = 2
  (a, b) := (b, a)
  "{a}{b}"

label : i32 -> &'static str
label n =
  mut out = "small"
  | n > 10 =
    out := "big"
  out

places : i32
places =
  mut v = [1, 2, 3].to_vec ()
  v[0] := 9
  mut n = 0
  r     = &mut n
  *r := 4
  v[0] + n

compounded : i32
compounded =
  mut n = 20
  n += 5
  n -= 3
  n *= 4
  n /= 2
  n %= 7
  n

masked : i32
masked =
  mut n = 12
  n ^= 5
  n &= 13
  n |= 2
  n <<= 2
  n >>= 1
  n

shadowed : i32
shadowed =
  n = 1
  inner =
    n_inner = 2
    n_inner * 10
  n + inner

ordered : String
ordered =
  mut rows = [(3, 2), (1, 2), (2, 9)] : Vec (i32, i32)
  rows.sort_by (\a b -> (b.1.cmp (&a.1)).then (a.0.cmp (&b.0)))
  "{rows[1].0}{rows[2].0}"

main : ()
main =
  classify 3
  classify $ 0 - 3
  classify 0
  println! \-> "{(tier 4)}"
  println! \-> "{(tier 40)}"
  println! \-> "{(labelled 20)}"
  println! \-> "{(labelled 7)}"
  println! \-> "{(labelled 1)}"
  println! \-> "{(bracketed 20)}"
  bracketed_block 20
  bracketed_block 1
  println! \-> "{(settle ())}"
  println! \-> "{(countdown 7)}"
  count_up ()
  println! \-> "{(nested ())}"
  println! \-> "{(first_square_over 30)}"
  println! \-> "{(first_divisor 91)}"
  println! \-> "{(odd_sum ())}"
  println! \-> "{(swapped ())}"
  println! \-> "{(label 50)}"
  println! \-> "{(label 1)}"
  println! \-> "{(places ())}"
  println! \-> "{(compounded ())}"
  println! \-> "{(masked ())}"
  println! \-> "{(shadowed ())}"
  println! \-> "{(ordered ())}"
  ()
```

### `examples/record.vlt.md`

```voltaic
@derive Debug Clone PartialEq
data Point
  x i32
  y i32

main : ()
main =
  p = Point {
    x = 10,
    y = 20,
  }
  println! \-> "{p.x}"
  println! \-> "{p.y}"

  x = 1
  y = 2
  q = Point {
    x,
    y,
  }
  println! \-> "{q.x}"
  println! \-> "{q.y}"

  r = p {
    x = 99,
  }
  println! \-> "{r.x}"
  println! \-> "{r.y}"

  s = Point {
    y = 7,
    ...q
  }
  println! \-> "{s.x} {s.y}"
  ()
```

### `examples/hole.vlt.md`

```voltaic
import std::cmp::max

add : i32 -> i32 -> i32
add a b = a + b

twice : impl Fn(i32) -> i32 -> i32 -> i32
twice f x = f $ f x

pick : i32 -> i32 -> i32
pick a _ = a

main : ()
main =
  borrowed = ["a", "bb"]
  made = borrowed.into_iter ().map (String::from _)
  owned : Vec String = made.collect ()

  trimmed : Vec (&str) = (owned.iter ().map (.trim _)).collect ()

  mut counts : HashMap (&str) i32 = HashMap::new ()
  mut set_a = .insert "a" _ (&mut counts)
  set_a 10

  both = add _ _

  shifted = twice (add _ 1) 5

  floor = max _ 0

  _ := pick 1 2

  println! \-> "{(.len owned)} {trimmed | ?} {(.get (&"a") (&counts)) | ?} {(both 3 4)} {shifted} {(floor (-3))}"
  ()
```

### `examples/bind.vlt.md`

```voltaic
import std::iter::once

first_word : &str -> Option (&str)
first_word s = do .and_then
  t <- Some $ s.trim ()
  w <- ~t.split_whitespace ().next ()
  Some w

grid : Vec (u64, u64)
grid = pairs.collect ()
  where
    pairs = do .flat_map
      x <- 1u64..3
      y <- 1u64..3
      once (x, y)

@derive Debug Clone Copy
data Tally
  value u64

  and_then : Self -> impl Fn(u64) -> Tally -> Tally
  and_then f = f value

doubled : Tally
doubled = do .and_then
  n <- Tally {
    value = 5,
  }
  Tally {
    value = n * 2,
  }

checked : Option u64
checked = do .and_then
  Some 1
  n <- Some 7
  Some $ n + 1

lone : Option u64
lone = do .and_then
  Some 3

main : ()
main =
  println! \-> "{(first_word "  hello world  ") | ?}"
  println! \-> "{(.len grid)}"
  println! \-> "{doubled.value}"
  println! \-> "{checked | ?}"
  println! \-> "{lone | ?}"
  ()
```

### `examples/fallible.vlt.md`

```voltaic
@!voltaic::propagate

newtype Tag = Tag String

data Profile
  name     String
  tag      Tag
  nickname (Option String)

data User
  profile (Option Profile)

parse_it : &str -> Result i32 String
parse_it s =
  n = ~s.parse () : Result i32 core::num::ParseIntError
  ~n.map_err (\e -> e.to_string ())

fallback : &str -> i32
fallback s = (parse_it s else 0)

reason : &str -> String
reason s = (parse_text s else e -> e)

parse_text : &str -> Result String String
parse_text s = (parse_it s).map (\n -> n.to_string ())

first_name : &Option User -> Option (&String)
first_name u =
  profile = &u.as_ref ()? .profile
  Some $ &profile.as_ref ()? .name

first_tag : &Option User -> Option (&Tag)
first_tag u =
  profile = &u.as_ref ()? .profile
  Some $ &profile.as_ref ()? .tag

nickname_of : &Option User -> Option (&Option String)
nickname_of u =
  profile = &u.as_ref ()? .profile
  Some $ &profile.as_ref ()? .nickname

attempt : &str -> &str -> Result i32 String
attempt x y =
  a = parse_it x
  b = parse_it y
  Ok $ a + b

print_outcome : Result i32 String -> ()
print_outcome r = println! \-> "{(.is_ok r)}"

failed_parse : Result i32 String
failed_parse =
  a = (parse_it "no")?
  Ok a

after_a_failed_try : &'static str
after_a_failed_try =
  print_outcome failed_parse
  "reached"

describe_tag : &Tag -> &String
describe_tag t = &t.0

main : ()
main =
  println! \-> "{(fallback "12")}"
  println! \-> "{(fallback "no")}"
  println! \-> "{(reason "7")}"
  println! \-> "{(reason "no")}"

  u = Some (User {
    profile = Some (Profile {
      name = "ada".to_string (),
      tag = Tag $ "t1".to_string (),
      nickname = None,
    }),
  })
  empty = None : Option User

  println! \-> "{(.is_some (first_name (&u)))}"
  println! \-> "{(.is_some (first_name (&empty)))}"
  @voltaic::allow unwrap
  println! \-> "{(describe_tag (.unwrap (first_tag (&u))))}"
  @voltaic::allow unwrap
  println! \-> "{(.is_none (.unwrap (nickname_of (&u))))}"

  @voltaic::allow unwrap
  println! \-> "{(.unwrap (attempt "1" "2"))}"
  println! \-> "{(.is_err (attempt "1" "no"))}"
  println! \-> "{(after_a_failed_try ())}"
  ()
```

### `examples/macros.vlt.md`

```voltaic
rust """
  macro_rules! loud {{
      ($e:expr) => {{{{
          let __v = $e;
          __v + 1
      }}}};
  }}
"""

main : ()
main =
  a = 1
  b = 2

  println! \-> "{a} {b}"

  eprintln! \-> "to stderr: {a}"

  println! \-> "a literal {{}} brace"

  assert! \-> a + 1 == b
  assert! \-> a < b

  joined = format! \-> "{a}-{b}"
  println! \-> "{joined}"

  guarded =
    | a > b = unreachable!
    | _     = a + b
  println! \-> "{guarded}"

  sum = loud! \->
    first  = a * 10
    second = b * 10
    first + second
  println! \-> "{sum}"

  hatched = rust
    [1, 2, 3].iter().copied().max().unwrap_or(0)
  println! \-> "{hatched}"
  ()
```

### `examples/macro_bodies.vlt.md`

```voltaic
main : ()
main =
  sizes = vec![1, 2, 3]
  ready  = matches!(Some(3), Some(n) if n > 2)
  braced = format! { "{}{}", 4, 5 }
  n      = sizes.len ()
  m      = braced.len ()
  println! \-> "{n} {ready} {m}"

  thread_local! { static MODE: std::cell::Cell<u8> = const { std::cell::Cell::new(7) }; }
  mode = MODE.get ()
  println! \-> "{mode}"

  indented = format!
    // a Rust comment inside the body
    "{}-{}",
    6,
    7
  k = indented.len ()
  println! \-> "{k}"
  ()
```

Also cited above, and shown in the section that cites it first: `examples/expressions.vlt.md` (section `lexical-structure`), `examples/hello.vlt.md` (section `lexical-structure`), `examples/arrays.vlt.md` (section `types`), `examples/destructuring.vlt.md` (section `types`), `examples/generic.vlt.md` (section `items`), `examples/async.vlt.md` (section `items`), `examples/reachability.vlt.md` (section `lexical-structure`).

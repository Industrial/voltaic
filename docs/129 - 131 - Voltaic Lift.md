# 129 — Plan 131: `voltaic lift`, Rust into Voltaic

Industrial/voltaic#57. Doc 89 row 131. Written 2026-12-20.

`voltaic lift <file.rs>` writes Voltaic for a Rust file. What it cannot express is kept
verbatim in a `rust` block and reported with its line and column. The lifted file is then
built in process, and each item's generated Rust is compared with the input's. An item or
statement that differs is put back into a `rust` block. The lift therefore never changes
what the program means: the output either builds to the same Rust as the input, or the
command says it does not.

This document records the rulings, the fragment, the round trip, the census and what
remains. Milestone 1 (2026-12-20) lifted functions, types, inherent impls and
expressions, literally. Milestone 2 (2026-12-21) added trait impls and generics,
statement-level narrowing of build failures, `--idiomatic` (§8) and the book page
(`www/src/reference/lift.md`). §3, §4, §6 and §7 describe the state after milestone 2.

## 1. Rulings this plan implements

The owner accepted all five recommendations of the 2026-12-12 triage update on #57, with
one change (Q4).

| Q | Ruling | Where |
|---|---|---|
| 1 | The front end is `syn` 3, in a new crate `crates/voltaic-lift` written in `.vlt`, as `voltaic lift`. No `rustc_private`, no rust-analyzer | §2 |
| 2 | The round trip is #329's comparison, applied to `build(lift(x))` against `x` | §4 |
| 3 | Milestone 1 lifts **literally**. An `--idiomatic` pass is a later ticket. The coordinator assigned it to #57 itself in batch 3, so it is §8 here | §3, §8 |
| 4 | AC 2's outside file is a Rust file from this repository, not a nixos-dotfiles tool (the owner ruled those out of scope) | §5 |
| 5 | The lifter writes the 3.0 surface: `pub`, juxtaposed type arguments, `@` attributes, no `self`, members under their type with `it` | §3 |

## 2. Where it lives

`crates/voltaic-lift` is the sixteenth crate in `seed/GENERATION` (plan 131, `g2`), after
`voltaic-driver`, because it builds its own output. It depends on `syn` (`full`,
`parsing`, `printing`), `quote`, `proc-macro2` with `span-locations`, and on
`voltaic-parser`, `voltaic-driver`, `voltaic-emit` and `voltaic-fmt`. `syn` was already in
the lockfile through `voltaic-fuzz`, so the workspace downloads nothing new.

`syn` stays out of `voltaic-driver`, so the seed (`voltaic-seed` links only the driver
and `voltaic-diag`) does not grow. `voltaic-cli` depends on `voltaic-lift` for the
command. `span-locations` gives every node its byte range, which is how a construct is
copied verbatim into a `rust` block.

| File | Holds |
|---|---|
| `vlt/lift.vlt` | `lift` and `lift_with`: parse, render, build, compare, repeat |
| `vlt/item.vlt` | functions, `data` from structs and enums, members from inherent impls, `import`, `const`, `type` |
| `vlt/impls.vlt` | `instance` headers from trait impls and generic impls, the `given <…>` binder, the trailing `where`, type parameters of a `data` |
| `vlt/idiom.vlt` | the three `--idiomatic` rewrites and the `Monad` prelude they need (§8) |
| `vlt/stmt.vlt` | blocks, `let`, assignment, ladders from `if` and `match`, `loop` from `loop`, `while` and `for` |
| `vlt/expr.vlt` | expressions, literals, macro calls |
| `vlt/pat.vlt`, `vlt/ty.vlt` | patterns and types |
| `vlt/text.vlt` | the `rust` block writer, comment scanning, the `Hatch` record, the `Forced` record and the line marks of §4 |
| `vlt/verify.vlt` | the in-process build and the token comparison |

## 3. The fragment that lifts

Without `--idiomatic` the lift is literal: a `?` stays a `?`, a `for` stays a loop over a
cursor, and nothing becomes `do`, a comprehension or a pipeline.

| Rust | Voltaic |
|---|---|
| `fn f(a: A, b: B) -> R { … }` | `f : A -> B -> R` and the equation `f a b = …` |
| `pub`, `pub(crate)`, `pub(in p)` | the same words |
| `#[derive(A, B)]`, `#[x]`, `#[x(a, b)]` | `@derive A B`, `@x`, `@x a b` |
| `/// text` | `-- \| text` |
| `struct S { f: T }`, `struct S(T);`, `struct S;` | `data S` with fields, `data S T`, `data S = S` |
| `enum E { A, B(T), C { f: T } }` | `data E` with `= A`, `\| B T`, `\| C { f : T }` |
| `impl S { fn m(&self) … }` | members under `data S` (`m : &Self -> …`), or receiver equations `m (it S) …` when an associated function sits between methods; `self` becomes `it` |
| `impl S { fn new() … }` | `S::new : … -> Self` |
| `impl Trait for S { … }`, `impl Trait<A> for S` | `instance Trait S`, `instance Trait A S`, with each method as a signature and an equation that names the receiver `it`, `type Item = T` and `const N : T = e` |
| `impl<T: B> Trait for S<T>`, `impl<T> S<T> { … }` | `instance given <T: B> Trait (S T)`, `instance given <T> (S T)`: the generic list is copied verbatim |
| `unsafe impl`, `#[cfg(test)] impl S` | `unsafe instance`, `@cfg test` above `instance S` |
| `fn f<T: B>(x: T) -> U where U: C` | `f : given <T: B> T -> U where U: C`: the list and the predicates are verbatim |
| `const fn`, `async fn`, `unsafe fn` | `f : const A -> B`, `f : async A -> B`, `f : unsafe A -> B` |
| `struct S<T, U> { a: T }`, `enum E<T>`, `type G<T> = …` | `data S` with `a t`, `data E` with `\| Just t`, `type G t = …`: a plain type parameter is a lowercase name |
| `Vec<T>`, `HashMap<K, V>` | `Vec T`, `HashMap K V` |
| `impl Tr`, `dyn Tr + 'a`, `Fn(A) -> B`, `Iterator<Item = T>`, `Foo<'a>`, `_`, `!` | `impl Tr`, `dyn Tr + 'a`, `Fn(A) -> B`, `Iterator<Item = T>`, `Foo 'a`, `_`, `!`; a parameter type with an arrow of its own is parenthesised |
| `let x = e;`, `let mut x: T = e;`, `let P = e else { … };` | `x = e`, `mut x : T = e`, `P = e else …` |
| `x = e;` | `x := e` |
| `if` / `else if` / `else`, `if let` | a ladder: `\| c =`, `\| e is P =`, `\| _ =` |
| `match e { P if g => … }` | a ladder: `\| e is P && g =` |
| `loop`, `while c`, `while let P = e`, `for p in e` | `loop` with `\| !(c) = break`, `P = e else break`, or a cursor and `Some p = cursor.next () else break` |
| `f(a, b)`, `x.m(a)`, `x.m()` | `f a b`, `x.m a`, `x.m ()` |
| `\|a\| e`, `move \|a\| e` | `\a -> e`, `move \a -> e` |
| `S { f: e, g }` | `S { f = e, g }` |
| `name!(…)` on one line | the same text: Voltaic copies a macro body through verbatim (GRAMMAR, *macro invocation with a non-expression argument*) |
| a string literal | the literal, with `{` and `}` doubled, because a Voltaic string interpolates |
| `// comment` between items or statements | `-- comment` |

Everything else is kept in a `rust` block, at the smallest unit that contains it: an
item, or one statement of a function that is otherwise lifted. A kept statement is a
layout `rust` block (`rust` and the Rust indented under it), which Voltaic copies through
with nothing escaped. Each kept piece is reported as `VLT0197` with its line, column and
reason, and appears in `Lifted.hatches`.

These are kept, and the reasons say so:

- an impl whose head has a type argument that is not a single name
  (`impl Add<Vec<T>> for S`, `impl Tr for Vec<u8>`), because an `instance` head takes
  names and lifetimes only; an impl with a `where` clause; an impl for a type that is not
  a path;
- a struct or enum with a lifetime or const parameter, or a bounded type parameter. Its
  generic impls still lift, because `instance given <'a> (Named 'a)` needs no `data`;
- `extern` and variadic functions, a `mut` parameter, a receiver with a lifetime;
- modules, traits, `macro_rules!` and statics;
- a turbofish (Voltaic pins the type with an ascription instead);
- a range open at either end, which Voltaic reads as a section;
- a macro call over several lines;
- a comment inside a statement, a signature or a type, which the lifted form has nowhere to put;
- a name beginning `__vlt_`, which is reserved for generated names;
- **a struct or enum with no `#[derive]`.** Voltaic computes the derives of a `data` that
  writes none, so there is no `data` spelling for a type that derives nothing. Its
  inherent impl is then kept too, because members cannot attach to a `rust` block.

## 4. The round trip

`lift` parses the input with `syn::parse_file`, writes the `.vlt`, and builds it in process
exactly as `voltaic build` does: `voltaic_parser::parse_source`, `analyse_with`, then
`voltaic_emit::emit` under the method scope. The generated Rust is parsed again, and every
input item must equal a generated item as a `syn` token string. That is #329's comparison:
a dropped item, derive or clause is a difference. The comparison ignores layout and `//`
comments, because `syn` drops them, and `use E::*` lines, which the build adds for a lifted
enum's constructors.

When an item differs, the lifter first compares that function's (or each method's)
statements with the generated ones. If they line up, only the statements that differ go
back to Rust. Otherwise the whole item does. A trait impl is matched with its generated
impl by its whole header (generics, trait and type), so this narrowing applies inside
`instance` blocks too.

**A build failure is narrowed to a statement as well** (milestone 2). Every line a
statement lifts to carries that statement's input offset, as a mark that is stripped
when the file is rendered and kept as a table of output ranges. When the `.vlt` does
not build, the first diagnostic's offset is looked up in that table. The innermost
statement on that line goes back to a `rust` block (`its lifted form does not build`).
If the error is still there, the statement around it goes back, and only then the item.
`crates/voltaic-lift/tests/lift/narrow.rs` is the fixture: two statements of one
function are kept, one of them inside an `if`, and the other four lines are lifted.

The loop repeats until nothing changes. Each round keeps at least one more statement or
item, and a kept piece is verbatim, so the loop always ends. Once the round trip holds,
the file is run through `voltaic fmt`. The formatted file is used only if it builds to the
same Rust, byte for byte.

`VLT0198` reports a file whose round trip still does not hold. `--check` makes that an
error, and `--unverified` writes the first literal lift without building it. `VLT0199` is
input that is not Rust.

## 5. Acceptance criteria

| AC | Evidence |
|---|---|
| 1. every golden's `.vrs` lifts and builds to the same Rust | `every_golden_round_trips` in `crates/voltaic-lift/tests/lift.rs`: all **90 of 90**, as written and again with `--idiomatic` |
| 2. one real Rust file lifts, builds and passes its own tests | `a_file_from_this_repository_lifts_builds_and_passes_its_tests`: `crates/voltaic-cli/tests/line_cap.rs` is lifted, its generated Rust is compiled with `rustc --test` and its one test passes |
| 3. what is unsupported is kept verbatim and listed with its span | `tests/lift/*.hatches` beside each fixture; `crates/voltaic-cli/tests/lift/*.stderr` for the command's report |
| 4. the census is recorded here | §6 |

## 6. Census

### 6.1 After milestone 2

Measured over `tests/golden/*.vrs`, 2026-12-21: 90 files and 791 top-level items. Every
file round-trips. 45 files lift with no item kept whole, and 659 items are lifted. 132
items are kept whole, down from 343, and 128 statements inside lifted functions are kept
(more than before, because functions and impls that were kept whole are now lifted
around them). What keeps them:

| Kept | Why | Count |
|---|---|---:|
| statement | an expression form with no lifted form yet (a block, `unsafe`, `await` and others) | 59 |
| impl | a head with a type argument that is not a single name | 26 |
| fn | a name beginning `__vlt_` (the goldens are generated Rust) | 26 |
| statement | a macro call over several lines | 22 |
| statement | a name beginning `__vlt_` | 21 |
| trait | traits | 13 |
| struct | a tuple field with an attribute or a visibility | 13 |
| statement | a pattern with no lifted form | 12 |
| statement | its lifted form does not build (5), or not to the same Rust (3) | 8 |
| fn | its lifted form does not build (2), or not to the same Rust (4) | 6 |
| const | an expression with no lifted form | 6 |
| struct, enum | no `#[derive]` | 6 |
| other | modules, macros, comments between members, attributed impls and imports, the rest | 42 |

With `--idiomatic` the same 132 items are kept whole and every file still round-trips.
8 functions become `do` blocks, 3 bindings become comprehensions and 388 macro calls
take interpolated arguments. The goldens are generated Rust, which is why interpolation
dominates: the compiler wrote those positional arguments from interpolation in the
first place.

### 6.2 After milestone 1

Measured over `tests/golden/*.vrs`, 2026-12-20: 90 files and 791 top-level items. Every
file round-trips. 41 files lift with no item kept, and 448 items are lifted. 343 items are
kept whole, and 106 statements inside lifted functions are kept. What keeps them:

| Kept | Why | Count |
|---|---|---:|
| impl | a trait impl or a generic impl | 203 |
| statement | an expression form with no lifted form yet (a block, `unsafe`, `await` and others) | 38 |
| fn | a name beginning `__vlt_` (the goldens are generated Rust) | 23 |
| statement | a macro call over several lines | 22 |
| statement | a name beginning `__vlt_` | 21 |
| fn | `const`, `async`, `unsafe` or `extern` | 17 |
| struct, fn, type | generic | 32 |
| fn | a type with no lifted form (`impl Trait`, `dyn`, `fn` pointers) | 13 |
| trait | traits | 13 |
| statement | a pattern or type with no lifted form | 19 |
| fn | its lifted form does not build, or not to the same Rust | 8 |
| other | modules, macros, constants, attributes, comments, derive-less types | 40 |

Trait impls are 59% of what is kept, so lifting `instance` blocks is the next step, not a
wider expression fragment.

## 7. What remains

Milestone 2 closed four of milestone 1's five items: trait impls and generics (§3),
`--idiomatic` (§8), finer build failures (§4) and the book page. None of what is left is
an acceptance criterion of #57. Each is a wider fragment, and each is safe to leave,
because what does not lift is kept and reported:

- **Traits to `class`.** A trait stays in a `rust` block, so every lifted impl uses the
  `instance` header for a foreign trait. Lifting the trait would let its impls become
  receiver equations.
- **Impl heads with structured type arguments** (26 in the goldens). An `instance` head
  takes names and lifetimes only, so `impl Add<Meters<T>> for Meters<T>` has no header.
  That is a limit of the surface, not of the lifter.
- **A wider expression fragment**: blocks as values, `unsafe` blocks, `.await`, labelled
  loops, a turbofish, a macro call over several lines.
- **Comments inside statements** are kept by keeping the statement, and block comments
  between items by keeping them in a `rust` block. Neither is lost, but neither is lifted.
- **More idioms.** `for` loops that push into a collection are not rewritten, because
  no comprehension builds to the same Rust as a loop with `push`. A typed `?` binding
  (`let x: u32 = e?;`) stays as written, because a `do` row has no ascription.
- **An array argument to a method** (`v.extend([1, 2])`) lifts to `v.extend [1, 2]`,
  which Voltaic reads as an index, so the statement is kept. The lifter should
  parenthesise it. `narrow.rs` relies on this today as its example of a statement
  whose lifted form does not build, so fixing it needs a new example there.

## 8. `--idiomatic`

`voltaic lift --idiomatic` rewrites three Rust shapes into the form a Voltaic author
would write. Ruling 3 asked that each rewrite have its own proof that the output is
unchanged. The proof is the round trip of §4, applied per statement: an idiomatic
statement that does not build to the same Rust is lifted literally on the next round,
and only if that fails too is it kept. So `--idiomatic` can never produce a file that
means something else, and it cannot be combined with `--unverified`.

| Rust | Voltaic | Condition |
|---|---|---|
| `let x = a?; let y = b?; Ok((x, y))` as a whole function body | `f a b = do`, `x <- a`, `y <- b`, `Ok (x, y)` | the function returns `Option` or `Result`; every statement but the last is a `let`, at least one of them `let name = e?;` with a plain name; the last is the value |
| `let p: T = src.into_iter().map(\|x\| e).collect();` | `p : T = [e \| x in src]` | one closure parameter, a plain name, no `move` |
| `… .filter_map(\|x\| if g { Some(e) } else { None }).collect()` | `[e \| x in src, g]` | the same, and `g` is not an `if let` |
| `println!("{} has {:?}", a.len(), b.first())` | `println! \-> "{(a.len ())} has {(b.first ()) \| ?}"` | `format!`, `print!`, `println!`, `eprint!`, `eprintln!`, `write!`, `writeln!`; only `{}`, `{:?}` and `{name}` placeholders; no positional argument is a bare name |
| `format!("<{}>", n + 1)` | `"<{(n + 1)}>"` | the same |

A bare name is excluded because Voltaic inlines it: `"{(name)}"` builds to
`format!("{name}")`, which is not the Rust `format!("{}", name)` that was written.

**The `do` rewrite needs a class.** A `do` block binds through a `Monad` instance, so a
file that uses one gets this at its top:

```text
class Monad m
  pure : a -> m a
  bind : m a -> (a -> m b) -> m b

@voltaic::lowering statement
instance Monad Option
  pure a = Some a

  bind m f = f m?
```

and the same instance for `Result e`. A higher-kinded class is a shape and a
statement-lowered instance is erased (GRAMMAR, *Higher-kinded classes*), so these lines
emit no Rust and the round trip is unaffected. A file with no `do` block does not get
them.

`crates/voltaic-lift/tests/lift/idiomatic.rs` and its `.vlt` hold one case of each
rewrite, and two cases that are deliberately left alone: a typed `?` binding and a bare
name.

## 9. Voltaic 4 output (2026-12-31)

The tables in §3 and §8 record the 3.x spellings this plan first wrote. Since v4.0.0
refuses those (`VLT0118`, MIGRATION §3.12), `lift` writes Voltaic 4, and its round trip
builds through `voltaic_driver::parse_at`, the refusing entry point `voltaic check` uses,
so a retired spelling cannot verify. What changed, in the lifter's own source:

| 3.x, as §3 and §8 show | Voltaic 4 | where |
|---|---|---|
| `std::fmt::Display`, `use a::b::{c}` | `std.fmt.Display`, `import a.b.{c}` | `ty`, `item` |
| `x.m ()`, `f ()` | `x.m!`; `f ()` for a bare name, `f!` for a path | `expr` |
| `\x -> e`, `move \x -> e` | `x -> e` | `expr` |
| `&&`, `\|\|`, `!x` | `and`, `or`, `not x` | `expr`, `stmt` |
| `x := e` | `x = e` | `stmt` |
| `Fn(u32) -> u32` | `Fn (u32 -> u32)` | `ty` |
| `println! \-> "…"`, `write!(f, "{}", x)` | `print "…"`, `write f "{x}"` | `idiom`, in both modes |
| `instance Trait S` for a type of the file | a class block under its `data` | `impls`, `lift` |
| `instance Monad Option` | `Monad Option` | `idiom` |
| `continue`, `unsafe fn`, `unsafe impl`, `::name` | kept as Rust | `expr`, `item`, `impls` |

What depends on inference — a `?` the compiler supplies, `mut`, `main : ()` and a closing
`()`, `f!` for a function of the file, `const` and `async` markers — is left to
`voltaic migrate`'s own rewrites, run over the verified text by `verify.respelled` and kept
only when the text still builds to the same Rust. `crates/voltaic-cli/tests/lift_check.rs`
lifts every fixture with the binary and requires `voltaic check` to pass with no `VLT0118`.

Still written in a spelling Voltaic 4 retired but does not yet refuse: `given <…>` and a
trailing `where`, a top-level `instance` (an inherent impl with bounds, an impl with no
members, a trait impl for a type of another file), `const` on a function the migrator's
`const` rewrite cannot prove, and a glued `name!(…)` macro, which Voltaic 4 reads as
Rust's.

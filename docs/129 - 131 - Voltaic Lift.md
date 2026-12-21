# 129 — Plan 131: `voltaic lift`, Rust into Voltaic

Industrial/voltaic#57. Doc 89 row 131. Written 2026-12-20.

`voltaic lift <file.rs>` writes Voltaic for a Rust file. What it cannot express is kept
verbatim in a `rust` block and reported with its line and column. The lifted file is then
built in process, and each item's generated Rust is compared with the input's. An item or
statement that differs is put back into a `rust` block. The lift therefore never changes
what the program means: the output either builds to the same Rust as the input, or the
command says it does not.

This document records milestone 1: the rulings, the fragment, the round trip, the census
and what remains.

## 1. Rulings this plan implements

The owner accepted all five recommendations of the 2026-12-12 triage update on #57, with
one change (Q4).

| Q | Ruling | Where |
|---|---|---|
| 1 | The front end is `syn` 3, in a new crate `crates/voltaic-lift` written in `.vlt`, as `voltaic lift`. No `rustc_private`, no rust-analyzer | §2 |
| 2 | The round trip is #329's comparison, applied to `build(lift(x))` against `x` | §4 |
| 3 | Milestone 1 lifts **literally**. An `--idiomatic` pass is a later ticket | §3 |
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
| `vlt/stmt.vlt` | blocks, `let`, assignment, ladders from `if` and `match`, `loop` from `loop`, `while` and `for` |
| `vlt/expr.vlt` | expressions, literals, macro calls |
| `vlt/pat.vlt`, `vlt/ty.vlt` | patterns and types |
| `vlt/text.vlt` | the `rust` block writer, comment scanning, the `Hatch` record |
| `vlt/verify.vlt` | the in-process build and the token comparison |

## 3. The fragment milestone 1 lifts

The lift is literal: a `?` stays a `?`, a `for` stays a loop over a cursor, and nothing
becomes `do`, a comprehension or a pipeline.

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
| `Vec<T>`, `HashMap<K, V>` | `Vec T`, `HashMap K V` |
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

These are kept whole in milestone 1, and the reasons say so:

- trait impls and generic items, so a `Display` impl stays Rust;
- `const`, `async`, `unsafe` and `extern` functions;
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
back to Rust. Otherwise the whole item does. If the `.vlt` does not build, the item whose
lines hold the first diagnostic goes back to Rust. The loop repeats until nothing
changes. A kept item is verbatim, so the loop always ends. Once the round trip holds,
the file is run through `voltaic fmt`. The formatted file is used only if it builds to the
same Rust, byte for byte.

`VLT0198` reports a file whose round trip still does not hold. `--check` makes that an
error, and `--unverified` writes the first literal lift without building it. `VLT0199` is
input that is not Rust.

## 5. Acceptance criteria

| AC | Evidence |
|---|---|
| 1. every golden's `.vrs` lifts and builds to the same Rust | `every_golden_round_trips` in `crates/voltaic-lift/tests/lift.rs`: all **90 of 90** |
| 2. one real Rust file lifts, builds and passes its own tests | `a_file_from_this_repository_lifts_builds_and_passes_its_tests`: `crates/voltaic-cli/tests/line_cap.rs` is lifted, its generated Rust is compiled with `rustc --test` and its one test passes |
| 3. what is unsupported is kept verbatim and listed with its span | `tests/lift/*.hatches` beside each fixture; `crates/voltaic-cli/tests/lift/*.stderr` for the command's report |
| 4. the census is recorded here | §6 |

## 6. Census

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

- **Trait impls and generics**: `instance` headers for foreign traits, receiver patterns
  for classes, and `given <…>` binders. Together they are 235 of the 343 kept items.
- **`--idiomatic`** (decision 3): `?` chains to `do`, `for` loops to comprehensions,
  format strings to interpolation. Each rewrite needs its own proof that the output is
  unchanged. That is a separate ticket.
- **Comments inside statements** are kept by keeping the statement, and block comments
  between items by keeping them in a `rust` block. Neither is lost, but neither is lifted.
- **Finer build failures**: a `.vlt` that does not build sends its whole item back to
  Rust. A mismatch can be narrowed to statements, but a build error cannot yet.
- **A book page** under `www/` (the ticket's wave 3) is not written.

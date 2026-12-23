# 116 — Plan 118: Opt-in laziness

Industrial/voltaic#137: *a value the author asks to be lazy is computed once, on its first use,
and lowered to `std::cell::LazyCell` or `std::sync::LazyLock`; laziness by default is declined.*
Haskell's evaluation model and Scala's `lazy val` are where the idea comes from. The ticket was
written from the review *Voltaic: Five Things It Doesn't Have*, section *Laziness*.

## 1. The owner's rulings (2026-12-12)

The triage of 2026-12-12 was accepted as written.

| | Ruling | Where |
|---|---|---|
| 1 | The spelling is a consumed attribute on a binding, `@lazy`. No `lazy` keyword and no expression form. | §2 |
| 2 | Placement decides the cell. At module scope, `static NAME: LazyLock<T> = LazyLock::new(\|\| e)`, keeping the author's name and allowing the case lint. A local is `let x = LazyCell::new(move \|\| e)`. | §3 |
| 3 | Lattice and readers see `T`, and the emitter writes `*x` at value uses. `voltaic sig` and inlay hints show `@lazy T`. Moving a non-`Copy` value out is rustc's `E0507`, remapped to the `.vlt`. | §4 |
| 4 | A captured borrow is rustc's error; no new check. | §5 |
| 5 | `docs/DECLINED.md` gains a row for laziness by default, with the ticket's wording and no venue. | §6 |
| 6 | One example with a golden and a `.stdout` showing one evaluation across several uses, and a module-scope golden. | §7 |

## 2. The spelling: an attribute, not a keyword

`@lazy` is written on the line above a binding, as every attribute is:

```voltaic
@lazy
answer = expensive 7
```

The lexer reads an attribute as trivia when the line after it starts at the same column, so the
form needs nothing from the lexer or the parser, and the generation-2 seed already reads it.
That is the first reason for the ruling: the 38 keywords are a ceiling (#321 principle 6), and an
attribute costs none. The second is that memoising makes sense only for something with a name.
There is therefore no `lazy e` expression: a value worth computing once is worth naming.

The ruling writes the form on one line, `@lazy table = build_table ()`. An attribute line is the
whole line in this lexer (`scan_at`), so the one-line spelling would read `table = build_table ()`
as the attribute's argument. The attribute therefore sits on its own line, like `@inline` or
`@derive`. Changing that would mean an attribute whose extent depends on its name, which is what
§13.2 of doc 03 designed attributes to avoid.

`Trivia::is_lazy` (`crates/voltaic-lexer/vlt/trivia.vlt.md`) is the one predicate the emitter, the
driver and the tools share. The emitter drops the attribute in `emit_trivia`, beside
`voltaic::opaque`, so `#[lazy]` never reaches rustc.

## 3. Placement chooses the cell

There are exactly two places a binding can be, and each has one cell, so nothing is inferred.

**Module scope.** A module-scope binding needs a signature (`VLT0106`), so its type is always
written. `@lazy` above it emits a `static`:

```rust
#[allow(non_upper_case_globals)]
static primes: std::sync::LazyLock<Vec<u32>> = std::sync::LazyLock::new(|| {
    println!("sieving");
    (2..30).filter(|n| is_prime(*n)).collect()
});
```

A `static` must be `Sync`, which is why it is `LazyLock` and not `LazyCell`. The author's name is
kept; a name that is not upper case gets `#[allow(non_upper_case_globals)]` rather than a rename,
so a reader of the Rust finds the name they wrote. A body of one expression is written on the
`new(|| …)` line, and a body with statements or `where` entries becomes a block. The paths are
written in full, `std::sync::LazyLock`, so the file needs no `use` and names nothing outside `std`.

**A local.** `@lazy` above `x = e` emits

```rust
let answer = std::cell::LazyCell::new(move || expensive(7));
```

and an ascribed binding `x : T = e` writes `std::cell::LazyCell<T, _>`. The `_` is the closure's
type, which has no name; `LazyCell<T>` alone would default it to `fn() -> T`, and a closure that
captures cannot coerce to that. `move` is the ruling's: the cell owns what it captures, so it can
outlive the statement that made it.

`BindingTable` (`crates/voltaic-emit/vlt/binding.vlt.md`) gains a third kind, `Lazy`, beside
`Shared` and `Called`. A module-scope binding gets it from `classify`, and a local from
`BindingScope::declare_lazy` as its `let` is written. A later binding of the same name, lazy or
not, takes it out of the table (`BindingScope::shadow`), and every function and test body starts
from a copy of the table, so a local's laziness ends with its function.

## 4. The type is `T`, and uses read through the cell

Lattice reads the binding as written: a module-scope binding's type is its signature and a
local's is its value's, so Lattice and a reader both see `T` and nothing in Lattice changed. What
the emitter writes is what makes that true in Rust:

- a value use of the name is `*name`: `println!("{}", *answer)`, `*answer + 1`, `total(&*table)`;
- a receiver is the name alone, and `Deref` finds the method or field: `primes.len()`,
  `table[0]`, `shout.clone()`. Writing `*name` there would be `*(name.len())`.

Doc 86 principle 5 asks that what inference deletes stays visible, and here what is deleted is
the cell. `voltaic sig` prints a module-scope lazy binding as `primes : @lazy Vec<u32> ! io`, and
the language server's inlay hint for a local is `: @lazy u64`. The sidecar carries an `@lazy <name>` line (#576): it is
read back by dependents as a type, and a dependent's use of a published lazy binding is outside
this plan (§8).

Moving a non-`Copy` value out of a cell is `*name` used by value, which rustc refuses as `E0507`,
and `voltaic check` maps that back to the `.vlt` like any other rustc error. Voltaic inserts no
clone to avoid it; the author borrows, `f (&table)`, which emits `f(&*table)`.

## 5. Capturing a borrow is rustc's

A local cell captures with `move`, so a borrow it captures must outlive the cell; one that does
not is rustc's `E0597` or `E0505`. A module-scope binding has no locals to capture. Neither case
gets a Lattice check: every check rustc can make, rustc makes.

## 6. Laziness by default stays declined

`docs/DECLINED.md`, *Declined because Rust has no target for it*, gains the row: every value would
become a shared, mutable thunk, which is a runtime (doc 03 §2 clause 2) and shared ownership
without copies (clause 3), and the output would look unlike any Rust a person writes. There is
no venue.

## 7. Diagnostics, examples and the corpus

The driver's `lazy` pass (`crates/voltaic-driver/vlt/lazy.vlt.md`) checks the attribute's place and
the binding's shape before emission:

| Code | When |
|---|---|
| `VLT0160` | `@lazy` above something that is not a binding: a `data`, an instance member, a statement that binds nothing |
| `VLT0161` | `@lazy` above a binding of the wrong shape: at module scope, parameters, more than one equation, no signature, generic, `const`, `async`, `unsafe` or `extern`; as a local, `mut`, a destructuring pattern or an `else` fallback |

`VLT0162` is reserved and unused.

- `examples/lazy.vlt.md`, its golden and `examples/lazy.stdout`: `computing 7 squared` is printed
  once, after `nothing computed yet` and before three uses that all read its value.
- `examples/lazy_static.vlt.md`, its golden and `.stdout`: `sieving` is printed once, though two
  functions read the table.
- `crates/voltaic-cli/tests/ui/lazy_placement.vlt.md`, `lazy_placement_item.vlt`,
  `lazy_parameters.vlt` and `lazy_mut.vlt` cover the two codes.
- `crates/voltaic-lsp/tests/session.rs`, `inlay_hints_mark_a_lazy_binding`, covers the hint.

## 8. Limits

- **A lazy binding used from another file** is read through its cell there when the file that
  declares it has a sidecar (#576). `voltaic sig --emit` writes an `@lazy <name>` line for each
  published module-scope lazy binding, the driver reads it for an `import crate::file::name`
  (or an import from another workspace crate), and the importing file's emitter treats the
  imported name as a cell (`&*primes`, `primes.len()`). A name declared lazy in one sidecar and
  plain in another is left alone, a use through a module path (`table::primes`) is still not
  marked, and a stale sidecar without the line behaves as before. The line is not a type, so
  `--semver` ignores it. `crates/voltaic-driver/tests/lazy_imported.rs` is the fixture.
- **Scope is per function, not per block.** A lazy local declared in an inner block stays in
  the table until a binding of the same name or the end of the function, so an outer binding of
  the same name used after that block would be dereferenced. A lambda parameter that shadows a
  lazy local is the same case. Both are rustc errors, not silent changes.
- `x?` and `x.await` on a lazy local read through the receiver rule, as `x?`, which rustc
  refuses because a cell is neither; the value inside would have to be moved out anyway.

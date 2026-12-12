# Lean models

`voltaic lean` emits a Lean 4 model of the pure fragment of a `.vlt` file. A
theorem about the model is a theorem about the Voltaic source for every input,
checked by Lean before any Rust exists. Industrial/voltaic#65 built it; #59 is
the trial that showed it was worth building.

```bash
voltaic lean crates/voltaic-diag/vlt/source.vlt --out Source.lean
voltaic lean --prelude > Voltaic.lean
lean -o Voltaic.olean Voltaic.lean && LEAN_PATH=. lean Source.lean
```

The model goes to standard output, or to `--out`. A summary goes to standard
error: how many declarations were modelled, and one line with a reason for each
that was not. The same reasons are written as comments at the end of the model.

Only core Lean is needed. There is no Mathlib dependency, so a model checks in
about a second.

## What Voltaic decides and what Lean decides

The backend is a printer over the parser's syntax tree. It runs before Lattice,
so the model describes what the author wrote and not what the inference engine
made of it. It does no type checking of its own: if it emits something
ill-typed, Lean rejects it. That is the charter's rule for rustc applied to a
second checker. Voltaic never decides whether a program is correct.

## The fragment

| Voltaic | Lean |
|---|---|
| `data` with named fields | `structure` |
| `data` with one positional constructor of its own name, or none | `structure` with `field0`, `field1`, ... |
| `data` with variants | `inductive` |
| `type` alias | `abbrev` |
| `const` | `def` |
| a function, or a member of a plain `instance` | `def`, the member named `Type.member` |
| `usize`, `u8`, `u16`, `u32`, `u64` | `Voltaic.Usize`, `Voltaic.U8`, ...: bounded naturals |
| `bool`, `String`, `&str`, `char`, `()` | `Bool`, `String`, `String`, `Char`, `Unit` |
| `Option<T>`, `Vec<T>`, `[T]`, `(A, B)`, `&T`, `Box<T>` | `Option T`, `List T`, `List T`, `A × B`, `T`, `T` |
| `case` over constructors, literals, tuples and `or` | `match` |
| a function of several clauses (an equation group) | one `match` over its parameters, a clause per arm |
| `if` with an `else`, bindings, tuples, records, field access | the same in Lean |
| `deriving (PartialEq, Debug, PartialOrd)` | `deriving DecidableEq, Repr, Ord`, with `LT` and `LE` instances |

A reference is the value it refers to. `clone` is the identity.

### Arithmetic can panic, and the model says so

`+`, `-`, `*`, `/`, `%` and indexing return `Voltaic.Run`, which is a value or a
`Panic`. A function that uses any of them, or calls one that does, is emitted as
`def f ... : Voltaic.Run T := do`. A function that cannot panic has a plain
return type. The return type is therefore the first thing a model tells you.

`saturating_add`, `saturating_sub`, `checked_add` and `checked_sub` are total and
stay outside `Run`.

This is deliberate. #59's one real finding, an overflow in `map_col`, was found
only because the hand model was made to state what happens when a sum does not
fit. A model over unbounded naturals would have proved the function correct.

### `?` on `Option`

A function that returns `Option<T>` and uses `?` is emitted in Lean's `Option`
monad: each `x = (e)?` becomes `let x ← e`. A function may use `?` or arithmetic
that can panic, and not both; the second monad is not modelled yet.

## What is left out, and why it is reported

Loops, `mut`, closures, macros, string interpolation, `&mut`, generics, class
instances, `Result`, recursion, and any type or function the file does not
define itself. Each is reported with its reason.

A function that calls something left out is left out too, and says which call
stopped it, so a model never mentions a name Lean has not seen.

Two limits come from having no types to consult:

- **A method name the file and the standard library both define.** `.len x`
  could be `Vec::len` or the file's own `len`. The backend looks at how the
  receiver is written: a parameter, `self`, or a field of either has a declared
  type. Anything else is reported as ambiguous.
- **One file at a time.** A type imported from another file has no model. This
  is by far the largest reason for leaving something out (below).

## How much of the compiler it covers

Measured over all 129 `.vlt` files of the fifteen crates, at the commit that
added the backend:

| | |
|---|---|
| Declarations considered | 1,601 |
| Modelled | 153 (9.6%) |
| Files whose model Lean accepts | 129 of 129 |

Why the other 1,448 were left out, as a share of them:

| Reason | Share |
|---|---|
| A type the file does not define (mostly imports) | 60% |
| `&mut` | 12% |
| A member of a generic type | 7% |
| A method with no model | 5% |
| A member of a class instance | 4% |
| A type with two arguments (`Result`, maps) | 3% |
| Everything else | 9% |

By crate, modelled out of considered: `voltaic-lattice` 38 of 310, `voltaic-driver`
27 of 284, `voltaic-diag` 21 of 55, `voltaic-ast` 17 of 94, `voltaic-emit` 10 of 216,
`voltaic-lean` 8 of 112, `voltaic-lexer` 8 of 83, `voltaic-mcp` 8 of 24, `voltaic-cli`
7 of 82, `voltaic-parser` 6 of 211, `voltaic-bench` 3 of 19, and none in
`voltaic-fmt`, `voltaic-lsp`, `voltaic-fuzz` or `voltaic-seed`.

A compiler is close to the worst case: most of it walks a syntax tree defined
in another file and builds strings. The number says where the next work is, and
cross-file types are most of it.

## Proofs

Proofs are ordinary `.lean` files that import a model. Nothing in Voltaic's
surface states a contract; that waits until it is clear what the claims look
like in practice.

`crates/voltaic-lean/proofs/Proofs.lean` holds theorems about the fixtures in
`crates/voltaic-lean/tests/model/`. Two of them show what the bounded integers
buy:

- `next_overflow`: `Counter.next` panics exactly when its sum does not fit.
- `settle_never_panics`: `Counter.settle` subtracts in both branches and still
  cannot panic, because each subtraction is guarded by the comparison above it.

### A proof about a hand-written model: the source map round trip

`crates/voltaic-diag/proofs/` holds a proof the backend cannot yet produce a
model for (Industrial/voltaic#67). `render_map` and `parse_map` use loops,
string splitting and `Result`, all outside the fragment, so `MapModel.lean`
models them by hand, with `str::lines`, `split`, `join` and `parse` modelled
too. `MapProof.lean` proves

```lean
theorem round_trip (m : SourceMap) (h : WellFormed m) :
    parse_map (render_map m) = .ok (forgetSpans m)
```

and `MapLimits.lean` holds one counterexample for each condition of
`WellFormed`. One of them is a defect: a source path ending in `\r` reads back
with no error and a different path, because `str::lines` strips it.

Nothing ties a hand-written model to the code except the file's own tests
replayed against it and the counterexamples confirmed against the real crate.
A generated model does not have that gap, which is the argument for widening
the fragment.

## A lowering an outside verifier can read

`voltaic lean` proves things about the source. Tying a proof to the *emitted
Rust* needs a tool that reads Rust; #59 used [Aeneas](https://github.com/AeneasVerif/aeneas),
which turns Rust into Lean. Aeneas reads a subset of Rust, and two of the
things outside it are choices Voltaic's emitter makes. `voltaic build
--verifiable` makes them the other way (Industrial/voltaic#66):

| Source | Default Rust | Under `--verifiable` |
|---|---|---|
| `(e)?` in a function returning `Option` | `e?` | `match e { Some(v) => v, None => return None }` |
| `(e)?` in a function returning `Result` | `e?` | `match e { Ok(v) => v, Err(x) => return Err(From::from(x)) }` |
| `(xs.filter f).map g` collected into a `Vec` | the iterator chain | `let mut out = Vec::new(); for item in xs { .. out.push(..) }` |

It is a second lowering, opt-in, and the default output is byte-identical with
or without this feature. Both lowerings are ordinary Rust that rustc checks;
there is no verifier-specific attribute in the output.

What it leaves alone, each for a reason:

- A `?` inside a closure, a `try` block, an `async` block, a `do` block or a
  nested function. It returns from that, not from the function, and the
  function's return type says nothing about it.
- A chain whose closure leaves it (`?`, `return`), takes more than one
  parameter or a typed one, or is a function passed by name.
- A chain that is not at the top level of a function body, or is not collected
  into something the source says is a `Vec`: the function's tail with a
  `Vec<..>` return type, or a binding ascribed `Vec<..>`.

Measured on the pure functions of `crates/voltaic-diag/vlt/source.vlt`, each
extracted alone at Aeneas `c5d8af8`. An axiom is a function Aeneas emits with a
type and no body:

| Function | Axioms, default | Axioms, `--verifiable` |
|---|---|---|
| `Origin::map_col`, `SourceMap::len`, `SourceMap::is_empty` | 0 | 0 |
| `SourceMap::origin` | 3 | 1 |
| `SourceMap::resolve` | 3 | 1 |
| `SourceMap::synthetic_lines` | 5, and Lean rejects the output | 0, and Lean accepts it |
| `render_map` | 11 | 7, and Aeneas reports an internal error on the `for` over `1 ..= n` |
| `parse_map` | not extracted | not extracted |

The axiom left on `origin` and `resolve` is `Option::as_ref`, a method call the
emitter cannot tell from any other `as_ref` without types. `render_map` and
`parse_map` are strings and `format!`, which is Aeneas's to support; the loop
the flag writes for `render_map` walks an inclusive range, which Aeneas does
not handle either, so that function is no closer to a proof than before.

The run corpus is the check that the two lowerings mean the same thing:
`every_run_case_prints_the_same_under_the_verifier_lowering` builds every case
both ways and requires the recorded output from each.

## Checking

| Check | Command | Needs |
|---|---|---|
| The emitted text of each fixture | `cargo test -p voltaic-lean` | nothing extra; in the gate |
| Lean accepts the prelude, the golden models and every `crates/*/proofs/*.lean` | `moon run :lean-check` | Lean 4; in the gate |

`:lean-check` is in the push gate and in CI. The devenv shell pins `pkgs.lean4`,
and CI's `lean` job builds the same package from the nixpkgs revision in
`devenv.lock`. It fails when Lean is missing; it does not skip. Outside the
shell, with Nix:

```bash
LEAN="$(nix build nixpkgs#lean4 --no-link --print-out-paths)/bin/lean" scripts/lean-check.sh
```

`usize` is modelled at 64 bits.

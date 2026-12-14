# 109 — Plan 111: The query layer

Industrial/voltaic#39: *a fast check loop, a resident `voltaic check` that reports Lattice's
findings without calling rustc*. This document covers its first slice, the query layer. The
ticket's own triage split the work this way (Q6), because completion (#41), hole filling (#53)
and inline evaluation (#157) need the query layer and not the check loop.

## 1. The owner's rulings (2026-12-12)

The 2026-12-06 triage and its 2026-12-12 update were accepted as written.

| | Ruling | Where |
|---|---|---|
| Q1 | A `query.vlt` in `voltaic-lattice` with `type_at`, `scope_at` and `definition_of`, and no language-server types. `type_at` generalises `Store::locals ()` instead of adding a second span table, and `voltaic-lsp/vlt/inferred.vlt` moves onto it in the same PR. | This slice, §2 |
| Q2 | Lattice's findings are provisional until rustc answers. A file is never reported clean before rustc has answered. | Slice 2 |
| Q3 | The driver's cache key includes the content hashes of the upstream `.vlt.sig` sidecars, and doc 86 §8.5's bypass goes. | Slice 2 |
| Q4 | No new daemon. Residency means the long-lived `check --watch` and language-server processes keeping the driver in memory. | Slice 2 |
| Q5 | The rustc pass is debounced by about 300 ms, and a new save kills the running child. | Slice 2 |
| Q6 | Split the work, query layer first. | This document |

## 2. The interface

`Query::of program` walks a parsed program and solves it, once. Every question after that
reads the solved store and costs no further inference:

| Method | Answers |
|---|---|
| `type_at offset` | The name under the offset, with its span, its type after solving, its effect row if it names a definition, and its mode if it names a parameter. |
| `scope_at offset` | Every name visible at the offset, each with a `Scheme`. A top-level definition's scheme is its judged type generalised; a local's is monomorphic. Sorted by name. |
| `definition_of name` | The span of the top-level definition's name. |
| `lets` | The unascribed `let`-style bindings and their solved types: what inlay hints draw. |

The query holds the `Report` and the `Outcome` it was built from, both public, so a caller
that needs a definition's whole judgement (the language server's *write the inferred
signature* action) reads it from the same solve.

`Query::of` takes a program that is already settled. `voltaic_driver::settle_members` runs
before it in the language server, and stays the caller's job, because Lattice cannot depend
on the driver.

## 3. One table, generalised

`Store::locals ()` used to hold `(Span, Ty)` for every unascribed binding, and nothing else.
It now holds a `Local` for every name the walk binds or reads:

| `Site` | Recorded where |
|---|---|
| `Defined` | A function or method, at its name. |
| `Parameter` | A parameter of a function or a lambda. |
| `Let` | A binding whose pattern is a single name. `written` says whether it was ascribed. |
| `Matched` | Every other name a pattern binds: a `case` arm, `if … is`, a guard row, `for`, a comprehension's draw, `<-`. |
| `Reference` | Every identifier and path the walk looks up, with the type the lookup gave it. |

Each binder carries `visible`, the span it can be seen in: the definition for a parameter,
the enclosing block for a binding, the arm for a pattern, the lambda for a lambda parameter.
The walk's scope already knew which of these it was in; it now also carries the extent, so
recording one costs a field and not a second walk. A binding is in scope from the end of its
name to the end of its extent. A definition is in scope everywhere in its extent, so a
function can call itself and its later siblings.

The walk and its scope moved apart to make this fit: `Scope`, `bind_pattern` and `lookup`
are now `voltaic-lattice/vlt/scope.vlt`, because `generate.vlt`'s generated Rust stood at
1,484 lines, sixteen under the cap.

## 4. Known limits of this slice

- A name bound by a pattern Lattice does not model (the fall-through arm of `bind_pattern`,
  which knows the names but not their spans) is in scope for inference but not recorded, so
  `scope_at` does not list it.
- `scope_at` lists no constants: `Report::constants` has no spans and holds only published
  ones.
- An instance method is recorded and answers `type_at`, but `scope_at` and `definition_of`
  leave it out, because it is not a bare name.
- `type_at` takes the narrowest recorded span covering the offset. An offset between two
  names covers none, and the answer is `None`.

## 5. What remains of #39

Slice 2 is the check loop itself, under Q2 to Q5: the cache key with upstream sidecar hashes
and a test that a changed sidecar invalidates its dependants; `check --watch` publishing
Lattice's findings first and rustc's after, debounced and cancellable; and the latency on the
compiler's largest crate recorded in `benchmarks/REPORT.md`, reported and never asserted.
Slice 3 is the language server publishing both passes, under a protocol test.

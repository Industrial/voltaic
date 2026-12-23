# 106 — Plan 108: Total functions

Industrial/voltaic#153. A function is **total** when its effect row holds no `diverge`, and
`voltaic sig --deny diverge` is the bound that certifies it. Before this plan the bound
certified nothing: `diverge` came only from `break` and `continue`, every loop removed it
again, and recursion added nothing, so no `.vlt.sig` in the repository printed it. This plan
makes `diverge` mean what doc 86 §5.1 says it means, *this may not return*, with a
conservative rule: some total functions are refused, and the refusal says why. The idea is
Idris's and Agda's totality checking, cut down to what can be decided by looking at
patterns.

## 1. Rulings this plan implements

| Date | Ruling | Where it lands |
|---|---|---|
| 2026-12-12, triage 1 | Structural recursion on **one** argument in v1. A recursive call that is not structural is a diagnostic naming that call. Lexicographic and size-change orders come later | §2, §4 |
| 2026-12-12, triage 2 | Every `loop` counts as `diverge`; a `for` over a finite collection does not. A measure proved by #30 is a later leaf | §3 |
| 2026-12-12, triage 3 | The bound is `voltaic sig --deny diverge` (#131's mechanism). The ticket's `#[voltaic::require(total)]` is dropped: no attribute, no keyword | §4 |
| 2026-12-12, triage 4 | The extra `diverge` in existing rows and `.vlt.sig` files is accepted, regenerated in the same change and noted in `CHANGELOG.md` | §5 |

## 2. Structural recursion on one argument

`crates/voltaic-lattice/vlt/termination.vlt.md` walks every function once, before rows are
raised. For each parameter position it tracks which local names are **the argument itself**
and which are **a strict part of it**:

- a clause's pattern in position *i* binds its top-level name as the argument and every name
  nested inside a constructor, tuple, slice, record or `@` pattern as a part;
- a pattern row (`| tree is Node left value right`), a `case`-style arm, a binding
  (`Node l _ r = tree`) and a pattern condition do the same for the names they bind, when the
  value they match is the argument or a part of it;
- `x.field` of a part or of the argument is a part; `&x`, `*x`, `(x)`, `x.as_ref ()`,
  `x.clone ()`, `x.iter ()` and the other views in `VIEWS` keep what `x` was;
- the binder of a `for` over the argument or a part is a part;
- assigning to a name, or binding it again from anything else, forgets it.

A recursive call shrinks position *i* when the argument it passes there is a strict part of
parameter *i*. A function is structurally recursive when **one** position is shrunk by
**every** recursive call. Otherwise the position most calls shrink is chosen, and each call
that does not shrink it is a witness: `Cause::Unshrunk i` when some call shrinks *i*,
`Cause::Unstructured` when none shrinks anything. `countdown $ n - 1` is the plain case: `n - 1`
is smaller as a number but is not a part of `n`, and arithmetic measures are #30's.

A recursive call is a call by the function's own name (`f x`), or for a member `x.f ()`,
`Self::f` or `Owner::f`. A bare mention of the name outside a call, such as `.map f`, is a
call with no arguments, so it never shrinks anything. A call to another function that calls
back into this one, found by reachability over the file's call graph, is `Cause::Mutual`:
recursion through more than one function is not checked for structure in v1.

Every witness except a loop's makes the function's row hold `diverge`
(`crates/voltaic-lattice/vlt/raise.vlt.md`). A caller then gets `diverge` through the row it
reads from its callee, as it gets every other effect, so totality is transitive.

## 3. Loops

`Expr::Loop` now adds `diverge` to its body's row instead of removing it. The parser folds a
cursor over a collection (`mut it = xs.iter ()` then `loop` with `Some x = it.next () else
break` first) into `Expr::For`, and that form adds nothing, because the cursor walks a finite
collection. A cursor over a source that never ends (`cycle`, `repeat`, `repeat_with`,
`from_fn`, `successors`, `ENDLESS_SOURCES`) diverges. Every other `loop`, with or without a
`break`, diverges in v1.

`break` and `continue` no longer put `diverge` in a row. Their old meaning, *control leaves
this expression*, is still needed by one reader: the discharge lowering (doc 93 §10.13), which
picks a `match` over `unwrap_or_else` when an `else` fallback escapes, because a closure cannot
`break`. That reader now asks `escape_row_with`, which keeps the old rules exactly: `break` and
`continue` escape, a `for` or `loop` catches them, and a callee's `diverge` is not an escape.
So the discharge lowering, and with it the generated Rust, is unchanged.

## 4. The bound and its diagnostic

`voltaic sig --deny diverge <paths>` is the totality bound. It refuses every definition whose
row holds `diverge`, as #131 does for any effect, and under each refused definition it prints
why:

```
partial.vlt:1:1: `countdown` has diverge, which `--deny` refuses
  row  countdown ! diverge
  4:14: the recursive call `countdown $ n - 1` passes no argument that is a part of the parameter in its place, so it is not structural recursion
partial.vlt:6:1: `spins` has diverge, which `--deny` refuses
  row  spins ! mut i + diverge
  9:3: `loop` starts a loop, and a loop with no proof that it ends counts as diverging
partial.vlt:15:1: `caller` has diverge, which `--deny` refuses
  row  caller ! diverge
  it calls a definition whose row has diverge
```

The bound changes no generated Rust: it is a gate over rows, and rows reach the emitter only
through the discharge lowering of §3, which no longer reads `diverge` from them.

## 5. Churn

The sidecars gain `diverge` on 857 lines across 100 files, and no line changes its type or modes. One
line loses an effect: `docs/canonical/canonical.vlt`'s `blocks` had `diverge` from a `break 'outer` out of a labelled block, which never diverged. Most of the rest is the compiler's AST walkers: an `expr_type`
that calls `block_type` that calls `expr_type` is mutual recursion, which v1 does not check for
structure. Under `--deny diverge` two crates pass (`voltaic-fuzz`,
`voltaic-mcp`).

## 6. Not done here

- A lexicographic or size-change order, and structure checked across mutual recursion.
- A `loop` whose measure #30 proves decreasing.
- Naming the callee through which a caller diverges; the callee is refused on its own line.
- Recursion across files. The call graph is one file's, so `f` in one file calling `g` in another that calls `f` back is not seen as recursion.

## 7. Gates

- `crates/voltaic-lattice/tests/rows.rs`: `structural_recursion_keeps_a_row_free_of_diverge`,
  `recursion_that_is_not_structural_diverges`, `a_loop_and_an_endless_cursor_diverge`,
  `the_witnesses_name_each_call_that_is_not_structural`, over `tests/rows/termination.vlt`.
- `crates/voltaic-cli/tests/deny.rs`: `structural_recursion_passes_the_totality_bound` and
  `recursion_that_is_not_structural_is_refused_naming_the_call`, over
  `tests/deny/total.vlt` and `tests/deny/partial.vlt`.
- The goldens, the port and the seed fixpoint: the generated Rust is byte-identical.

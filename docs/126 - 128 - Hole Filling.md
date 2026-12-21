# 126 — Plan 128: Type-directed hole filling

Industrial/voltaic#53. A `?name` written where an expression goes is a hole. The language
server's code action on it lists the expressions in scope whose type fits what Lattice
solved for that position, ranked, and inserts the one chosen. `voltaic build` refuses a
hole, naming its type, so a hole never reaches rustc.

## 1. The owner's rulings (2026-12-12)

| | Ruling | Where it lands |
|---|---|---|
| Q1 | A hole is a new **prefix** form, `?name`, accepted only by the language server; `voltaic build` refuses it with a `VLT` code naming the solved type. It adds no keyword, and `_` keeps its jobs (doc 79's application hole, #316's short lambda) | §2 |
| Q2 | Search depth 1, with a 50 ms budget | §3 |
| Q3 | Ranking: exact-type locals, then parameters, then crate functions by the holes they leave, then dependency items | §3 |
| Q4 | In-crate names first; #45's dependency signatures exist now | §5 |
| Q5 | A code action on #220's existing provider, built on #39's query layer and #41's completion | §4 |

## 2. The surface

`crates/voltaic-parser/vlt/expr.vlt`. A `?` immediately followed by a name, with no space
between them, is a hole when it stands where an expression starts: at the start of an
operand (`fee + ?amount`) or as an argument (`label ?value`). It parses as an identifier
spelled with its `?`, so no `Expr` variant is added and every pass that walks names walks a
hole. Postfix `?` is unchanged: `x?` and `f x?` are what they were. The only input whose
reading changed is `x ?y`, a `?` after a space and glued to the name after it, which was a
postfix `?` followed by an argument and is now an argument hole; nothing in the corpus wrote
that.

Lattice types a hole as it types any name it cannot resolve: a fresh variable, which the
surrounding expression then solves. `crates/voltaic-driver/vlt/typed_hole.vlt` reads that
solution back and refuses the hole as `VLT0726`:

```
error[VLT0726]: `?amount` is a hole of type `u64`: the language server offers what fits it,
and a build refuses it
```

(`crates/voltaic-cli/tests/ui/hole_unfilled.vlt`.)

## 3. The search

`crates/voltaic-lsp/vlt/fill.vlt`. The document is parsed, its members settled and one
`Query` built, as completion does; the hole's type is `type_at` its offset, and the
candidates are `scope_at` it. Each name visible there is offered when, at **depth 1**:

| Tier | Candidate | Inserted as |
|---|---|---|
| 0 | a local whose type is exactly the hole's | `name` |
| 1 | a parameter whose type is exactly the hole's | `name` |
| 2 | a top-level function whose type is the hole's, or whose result after `n` arguments is | `name`, or `(name ?hole1 … ?holen)` |

Within a tier, fewer new holes rank first, then the nearer binder. A polymorphic
definition is not offered in this slice: matching it needs instantiation against the hole,
which is a unification the search does not do. The search loop stops at **50 ms**
(`BUDGET_MS`), after the parse and solve it shares with every other request.

Measured (`the_search_on_the_largest_file_is_measured`, 2026-12-20, debug build): the
largest `.vlt` in the workspace, `crates/voltaic-driver/vlt/specialise.vlt` (39,764 bytes
with the probe appended), parsed, solved and searched in **81 ms**, nearly all of it the
parse and solve; the search itself is far inside its budget.

## 4. The code action

The fill is offered on the existing provider, beside *write the inferred signature*: for a
hole inside the requested range, the first five candidates (`OFFERED`) are each an action,
*Fill `?amount` with `base`*, whose edit replaces the hole. A function candidate leaves new
holes, so the next request offers their fills in turn.

`crates/voltaic-lsp/tests/holes.rs` holds the evidence the ticket asks for: for each
`tests/holes/<name>.vlt` the expected expression is among the first five candidates, and
**every** candidate, inserted in place of the hole, analyses with nothing refused but the
holes a function candidate leaves.

## 5. Not in this slice

- **Dependency items** (tier 3). #45's signatures are read by Lattice, but `scope_at`
  lists only the file's own names, so a dependency function is not yet a candidate.
- **Depth 2** (a function applied to a candidate) and polymorphic definitions.
- **Editor wiring and a book page** (the ticket's wave 3): the action is a standard
  `refactor.rewrite` code action, so VS Code and Zed show it without a client change, but
  no editor test drives it, and the tree-sitter grammar does not colour `?name` yet.

# 126 — Plan 128: Type-directed hole filling

Industrial/voltaic#53. A `?name` written where an expression goes is a hole. The language
server's code action on it lists the expressions in scope whose type fits what Lattice
solved for that position, ranked, and inserts the one chosen. `voltaic build` refuses a
hole, naming its type, so a hole never reaches rustc.

## 1. The owner's rulings (2026-12-12)

| | Ruling | Where it lands |
|---|---|---|
| Q1 | A hole is a new **prefix** form, `?name`, accepted only by the language server; `voltaic build` refuses it with a `VLT` code naming the solved type. It adds no keyword, and `_` keeps its jobs (doc 79's application hole, #316's short lambda) | §2 |
| Q2 | Search depth 1, with a 50 ms budget; depth 2 (arguments) followed in the second slice | §3 |
| Q3 | Ranking: exact-type locals, then parameters, then crate functions by the holes they leave, then dependency items | §3 |
| Q4 | In-crate names first; dependency items once #45 gives them a type | §3 |
| Q5 | A code action on #220's existing provider, built on #39's query layer and #41's completion | §4 |

## 2. The surface

`crates/voltaic-parser/vlt/expr.vlt.md`. A `?` immediately followed by a name, with no space
between them, is a hole when it stands where an expression starts: at the start of an
operand (`fee + ?amount`) or as an argument (`label ?value`). It parses as an identifier
spelled with its `?`, so no `Expr` variant is added and every pass that walks names walks a
hole. Postfix `?` is unchanged: `x?` and `f x?` are what they were. The only input whose
reading changed is `x ?y`, a `?` after a space and glued to the name after it, which was a
postfix `?` followed by an argument and is now an argument hole; nothing in the corpus wrote
that.

Lattice types a hole as it types any name it cannot resolve: a fresh variable, which the
surrounding expression then solves. `crates/voltaic-driver/vlt/typed_hole.vlt.md` reads that
solution back and refuses the hole as `VLT0726`:

```
error[VLT0726]: `?amount` is a hole of type `u64`: the language server offers what fits it,
and a build refuses it
```

(`crates/voltaic-cli/tests/ui/hole_unfilled.vlt.md`.)

## 3. The search

`crates/voltaic-lsp/vlt/fill.vlt.md`. The document is parsed, its members settled and one
`Query` built over the file **and its dependencies' imported signatures**
(`Query::importing`, fed by `voltaic_driver::dependency_signatures`); the hole's type is
`type_at` its offset, and the in-file candidates are `scope_at` it.

| Tier | Candidate | Inserted as |
|---|---|---|
| 0 | a local whose type is exactly the hole's | `name` |
| 1 | a parameter whose type is exactly the hole's | `name` |
| 2 | a top-level function whose type is the hole's, or whose result after `n` arguments is | `name`, or `(name a1 … an)` |
| 3 | the same, for an item of a dependency the file imports | `(probe::parse text)` |

**Depth 2** is the application's arguments. Each argument of a tier 2 or 3 function is
filled with the nearest local or parameter whose type is exactly the argument's; a `()`
argument is written `()`; an argument nothing fits stays a new hole, `?hole<k>`. So
`(price order)` is offered where the first slice offered `(price ?cost1)`, and
`(scaled base ?sum2)` where only one of two arguments has a fit. The search goes no
deeper: an argument is never itself an application.

Within a tier, fewer new holes rank first, then the nearer binder. Not offered:

- a **polymorphic** definition, in the file or a dependency: matching it needs
  instantiation against the hole, a unification the search does not do;
- the **definition the hole is in**: applied to its own parameters it type-checks and
  never returns, and it would otherwise rank first by nearness;
- a dependency item with no imported signature, which has no type. Tier 3 reads
  `Declarations::external`, which #45 fills from `target/voltaic/sigs/`; an item is
  spelled under the shortest path the file's imports give it (`Point::new` when `Point`
  is imported, `probe::parse` otherwise).

The search loop stops at **50 ms** (`BUDGET_MS`), after the parse and solve it shares with
every other request.

Measured (`the_search_on_the_largest_file_is_measured`, 2026-12-21, debug build): the
largest `.vlt` in the workspace, `crates/voltaic-driver/vlt/specialise.vlt.md` (39,764 bytes
with the probe appended), parsed, solved and searched in **84 ms** with depth 2 and the
dependency tier in, against 81 ms before them; nearly all of it is the parse and solve.

## 4. The code action

The fill is offered on the existing provider, beside *write the inferred signature*: for a
hole inside the requested range, the first five candidates (`OFFERED`) are each an action,
*Fill `?amount` with `base`*, whose edit replaces the hole. A candidate that leaves new
holes gets their fills offered by the next request.

`crates/voltaic-lsp/tests/holes.rs` holds the evidence the ticket asks for: for each
`tests/holes/<name>.vlt` the expected expression is among the first five candidates, and
**every** candidate, inserted in place of the hole, analyses with nothing refused but the
holes a candidate leaves. `a_dependency_item_is_offered_and_analyses_when_inserted` does
the same for tier 3 in a scratch project holding `probe`'s imported signatures
(`tests/holes_dependency/`), and checks that without them nothing from `probe` is offered.

## 5. The editor surface and the book

The action is a standard `refactor.rewrite` code action answered to
`textDocument/codeAction`, which every client under `editors/` already sends, so no client
changed. `the_code_action_fills_a_hole_over_the_wire` (`tests/session.rs`) is the
editor-side test: it runs the server, opens a document, requests the actions at the hole
over the protocol, applies the first edit as a client does, and finds the hole gone. It is
a protocol-level test, not one driven inside a particular editor.

The book page is `www/src/reference/language-server.md`, *Filling a hole*; `editors/README.md`
lists the action beside completion and rename.

## 6. Not done

- **Colouring `?name`.** Neither `tree-sitter-voltaic` nor the TextMate grammar marks a
  hole; it colours as an operator and an identifier. Left out because #549 was changing
  the tree-sitter grammar at the same time, and a regenerated `parser.c` does not merge.
- **Deeper search**, and polymorphic candidates.
- **Members of a dependency's types** (`value.method`) as candidates: only free items
  and associated functions are searched.

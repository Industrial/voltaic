# 113 — Plan 115: Inline evaluation

Industrial/voltaic#157: *the language server shows the value of a closed, pure expression
beside its line, computed through the REPL from #40*. Lean's `#eval`, Quokka.js and Light
Table are where the idea comes from. This document is the first slice: top-level bindings.

## 1. The owner's rulings (2026-12-12)

The 2026-12-12 triage was accepted as written.

| | Ruling | Where |
|---|---|---|
| 1 | Evaluate automatically only parameterless top-level bindings, and only on save. Any other closed expression gets an "Evaluate" code lens. | §2; §7 for a binding inside a body |
| 2 | Auto-run only when the solved row is a subset of `{fail, none}`. Never `io`, `async`, `mut`, `panic`, `diverge`, a row with a hole, or a `rust` / `unsafe` block. | §3 |
| 3 | The server calls `voltaic eval` as a child process and never evaluates in-process. | §4 |
| 4 | An inlay hint at the end of the line, `⇒ <Debug>`, cut to 80 characters, the whole value in hover; a type without `Debug` shows only its type. | §5 |
| 5 | Cache key: the content hash of the binding's transitive definitions plus `Cargo.lock`. In memory only; a save invalidates what changed. Use #55's definition hashes if they have landed, else hash the source text. | §6: #55's hashes |
| 6 | Two seconds of wall clock per batch, configurable; at the limit the child is killed and the hint reads `⇒ timed out`. One batch at a time; a new save cancels it. | §4 |
| 7 | On by default, off in a workspace the editor marks untrusted. | §4 |

## 2. What is evaluated

A candidate is a top-level `const`, or a top-level function with no parameters in any
equation, that is not `main`, is not a member, and whose judged type is not an arrow (a
point-free `double = (* 2)` has no value to show). Module-scope bindings without `const`
are rejected by the parser, so `total : i32` / `total = …` is the ordinary spelling.

On `textDocument/didSave` every candidate that passes §3 and has no cached outcome goes into
one batch. Every candidate that fails §3 gets a code lens, *Evaluate*, whose command,
`voltaic.evaluate`, runs that one binding as a batch of its own. Clicking is the explicit
action ruling 2 asks for, so the lens does not consult the gate.

## 3. The purity gate

A binding runs on save only when all of these hold:

- **Its row is a subset of `{fail, none}`**: every effect is `fail` or `none` and there is no
  effect variable. That is `Effect::is_fallible` over Lattice's solved row. A `const` is pure
  by construction, because rustc evaluates its initialiser in a const context.
- **No `rust` or `unsafe`** in the binding or anything it reaches (§6's closure), and none in
  the file's unnamed items (instances, `extern` blocks, module-level `rust`), because a call
  into those cannot be followed by name.
- **No hole.** Lattice gives a call into a dependency an empty row, not an unknown one: `rand::random ()`
  judges as `u8` with nothing after it. So a hole is detected in the binding's closure, from
  its tokens: a name imported from anything but `std`, `core` or `alloc`, or a lowercase path
  head (`foo::bar`) that is not `std`, `core`, `alloc` or a primitive type. `crate::` and
  `super::` count, because another file's rows are not in this one's solve. Calls into `std`
  are judged by Lattice, which knows its `io` paths.

- **The file stands alone.** A file that imports from `crate`, `super` or `self` is one module
  of a crate, and `voltaic eval --load` compiles it as a crate of its own, where those paths
  do not resolve. Every binding in it gets a lens instead, so a module of a larger crate shows
  no `⇒ failed` on each save.

The token check is conservative: a local that shadows a top-level name adds that name's body
to the closure, and so can only turn a binding *off*.

## 4. Mechanism and limits

The server never evaluates. A worker thread, started with the server and joined when it
exits, takes one batch at a time and runs, per binding:

```
voltaic eval --session <root>/session --load <root>/document.vlt <name>
```

`document.vlt` is the saved text with the document's `main` cut out, since the session
supplies its own. The working directory is the document's, so `voltaic eval`'s Cargo-project
mode (#40, ruling 3) finds the project the file belongs to. `--session` keeps one session
directory for the server's lifetime, which keeps rustc's incremental cache warm. Output goes
to files, not pipes, so a large `Debug` cannot block the child.

The batch has one deadline. The worker polls the child every 10 ms; past the deadline it
kills it and marks that binding and every one after it `⇒ timed out`. A new save, or a lens
click, bumps a round counter; the worker sees it, kills the child and drops the batch. When a
batch finishes, its outcomes go into the cache and the server sends
`workspace/inlayHint/refresh` if the client said it supports it.

`initializationOptions.inlineEvaluation` configures it:

| Key | Default | |
|---|---|---|
| `enabled` | `true` | |
| `trusted` | `true` | The editor's workspace trust. `false` turns evaluation, lenses included, off. |
| `timeoutMs` | `2000` | Per batch. |
| `command` | `voltaic` beside the server's binary, else `voltaic` on `PATH` | Words to run before `eval …`. |

The VS Code extension passes `trusted: vscode.workspace.isTrusted` and restarts the server
when trust is granted, and declares limited support for untrusted workspaces.

Two seconds is less than a cold first compile: `voltaic eval` measured about 0.55 s per
expression warm (`benchmarks/REPORT.md`), and the first evaluation in a session also builds
the incremental cache. A timed-out binding is therefore not cached as timed out: the next save
tries it again.

## 5. Display

| Outcome | Hint | Tooltip and hover |
|---|---|---|
| A value | `⇒ <Debug>`, newlines flattened, cut to 80 characters with `…` | `⇒ <Debug> : <type>` |
| No `Debug` | `⇒ : <type>` | the type, and that it has no `Debug` |
| The child failed | `⇒ failed` | its stderr |
| Past the limit | `⇒ timed out` | that it did not finish |

The hint sits at the end of the binding's equation line (`total = …`), or the first line of a
`const`. Hover over the binding appends the full outcome to the declaration it already shows.
The type is `voltaic eval`'s, which is rustc's.

## 6. The cache

The key hashes the binding's name, its **#55 definition hash** (`voltaic_driver::hash_source`,
doc 112 *Content Hashes*), the text of the file's unnamed items (imports, instances, `rust`
blocks), and the nearest `Cargo.lock` above the document. #55's hash is Merkle-style over the
same-file definitions the binding names, so it already covers the transitive definitions
ruling 5 asks for, and a comment or a layout change moves nothing. #55 landed while this
slice was in review; when a file does not normalise, the key falls back to the source text of
every top-level definition the binding reaches by name. The cache is a map in memory. A save removes the keys the
document no longer produces, so editing one binding reruns it and whatever reaches it, and
nothing else.

## 7. A closed binding inside a body (slice 2)

Ruling 1's *any other closed expression gets a code lens* now reaches inside function
bodies, for the one shape with a name and a line to hang a value on: a binding statement
`x = expr` at the top level of a function's body.

**Which bindings.** One plain name (no `mut`, no `else`), a right-hand side on one line, a
type Lattice solved with no hole, and a right-hand side that is **closed**: no identifier in
it, outside a field or method position after `.`, names a local that `Query::scope_at`
lists as visible at the start of the right-hand side. Parameters, earlier bindings and
pattern names count as locals; top-level definitions do not, so `answer = base + 2` is
closed and `shifted = answer + n` is not. A `rust` or `unsafe` token rules it out, as on a
top-level binding. The AST already carried every span this needs (`Binding.value`'s and
the statement's), so none was added.

**How it runs.** The expression is hoisted into a synthetic top-level binding appended to
the evaluated copy of the document, never to the editor's text:

```
evaluated_6 : i32
evaluated_6 =
  base + 2
```

named for the statement's line and run through the same `voltaic eval --load` path as a
top-level binding (§4). The signature is Lattice's type written the way Voltaic spells it
(`Vec u64`, `Option (Vec u64)`, `&str`), because `Ty`'s `Display` writes Rust's `<…>`,
which the parser refuses (`VLT0118`). A type with no spelling here (an arrow, an applied
type variable) gets no lens, and neither does a name that collides with a top-level
definition. The synthetic name is not `__vlt_`-prefixed: user source may not contain such
names, and the hoisted binding is parsed as user source.

**What it shows.** The lens never runs on save: ruling 1 makes it an explicit action, and
§3's gate is not consulted. Its value appears at the end of the binding's line (§5), and
the cache key (§6) hashes the hoisted text, the file's unnamed items, the source of every
top-level definition it reaches and `Cargo.lock`.

**Slice 3 (2026-12-20, the remainder of #157).** Three of the four shapes this paragraph
listed as not done are done, each by a different choice of span and the same hoisting:

- **A binding in a nested block.** The statements walked are every block's, not only the
  body's: a guard's arm, an `if` / `for` / `loop` body, a ladder row and a binding's `else`
  block (`Expr::statement_blocks`, plus the ladder's rows). `Query::scope_at` already
  answered for a position inside them, so closedness needed nothing new.
- **A right-hand side over several lines.** It is hoisted with its continuation lines
  re-indented: each keeps its depth below the statement's column (or below the right-hand
  side's own column, when that starts on a later line), moved under the hoisted binding's
  two-space body.
- **The tail of a body.** The last statement of a plain body, when it is closed and is not
  a literal, a lone name or a statement form, is hoisted with the function's own return
  type: its judged type with one arrow peeled per written parameter. A function with no
  written parameter is skipped, because its tail is the whole binding and §2 already
  evaluates it.

`crates/voltaic-lsp/tests/evaluate.rs`'s
`nested_multi_line_and_tail_expressions_are_evaluated_from_their_lenses` covers all three
over `tests/evaluate/inner_shapes.vlt`.

**Slice 4 (2026-12-21, the last of #157): an argument and a branch.** Neither had a type
the query layer could give: a binding's type is its binder's (`type_at`) and a tail's is the
function's return type, but Lattice recorded no type for an arbitrary sub-expression, so a
hoisted argument had no signature to carry and `VLT0128` refuses an unsigned top-level
binding. Lattice's walk now records the type of every expression it visits
(`Store::expressions`), and `Query::type_of span` answers with it after solving (doc
109-111 §2). With that, two more shapes get a lens, by the same hoisting:

- **An argument**: each argument of a call or of a method call, at any depth inside a
  statement, with its parentheses removed.
- **A branch**: the tail of a guard's arm, of a ladder's row or of an `if` block, and the
  body of a `case` arm.

**Which are worth offering.** A literal is closed, so closedness alone would put a lens on
every `2`. The rule is the tail's: not a literal, a lone name or path, a statement form, a
block, a ladder or a `case` (`opaque`). The expression must also sit on one line, have a
type with no hole and a Voltaic spelling, and be closed as §7 defines it. An argument of a
macro is not walked, and a lambda has no solved type, so neither gets a lens.

**Naming and place.** Several can share a line, so the hoisted binding is
`evaluated_<line>_<column>`, and its value is shown at the end of the expression, not of
the line. The lens covers the line up to that point.

`closed_arguments_and_branches_are_evaluated_from_their_lenses` covers both over
`tests/evaluate/inner_parts.vlt`. Inside an inline `module` there is still no lens: the
module's own solve is not kept (doc 92-94 §12).

## 8. Tests

`crates/voltaic-lsp/tests/evaluate.rs` drives the server over the protocol, with
`tests/evaluate/voltaic.sh` standing in for `voltaic eval`: it answers by name in `eval`'s
output format and logs every name it is asked for. That proves what runs, what does not, and
when: pure bindings on save (AC 1), `io` and a dependency call never on save but on a lens
(AC 2), a timeout that kills the child while other requests are answered (AC 3), a save that
cancels a running batch, a cache that reruns only the edited binding, hover, and an untrusted
workspace. A last test runs the real `voltaic` when the workspace has built it beside the test
binary, and reports that it skipped otherwise.

`a_closed_binding_inside_a_body_is_evaluated_from_its_lens` covers §7 on
`tests/evaluate/inner.vlt`: only the closed binding gets a lens, clicking it asks for the
hoisted name, the stub refuses a name it cannot find as a top-level binding of the loaded
document, and the value appears on the binding's line.

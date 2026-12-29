# The Voltaic language server

`voltaic-lsp` answers the Language Server Protocol for `.vlt` and `.vlt.md` files. The
binary in [`main`](main.vlt.md) does the handshake and hands the connection to
[`serve`](serve.vlt.md), which reads each message and answers it. The other modules hold
one editor feature each:

- [`capabilities`](capabilities.vlt.md) is what the server tells the client it can do;
- [`checks`](checks.vlt.md) runs the rustc pass in the background after a save;
- [`complete`](complete.vlt.md) answers completion;
- [`dotted`](dotted.vlt.md) follows a dotted path under the cursor for hover and
  go-to-definition;
- [`rename`](rename.vlt.md) answers references and rename, and refuses a rename it
  cannot make whole;
- [`inferred`](inferred.vlt.md) shows inferred types as inlay hints and offers to write
  an inferred signature, and [`implicit`](implicit.vlt.md) the borrows, `mut` and `move`
  the emitter infers (#514, #518, #519);
- [`fill`](fill.vlt.md) finds typed holes and ranks what could fill them;
- [`parallel`](parallel.vlt.md) shows the `par` hint, `VLT1007`, and the action that applies
  it (#528);
- [`evaluate`](evaluate.vlt.md) chooses the expressions worth evaluating and
  [`evaluations`](evaluations.vlt.md) runs them and shows the values.

The crate re-exports the entry points, the hole search and the rename that `voltaic
refactor` shares, which the tests and the editor integrations call directly. How the
server came to be written in Voltaic is [doc 72](<../../../docs/72 - 78 - The Language Server in Voltaic.md>).

```voltaic
@!voltaic::propagate

module capabilities
module complete
module dotted
module checks
module evaluate
module evaluations
module fill
module implicit
module inferred
module parallel
module rename
module serve

pub import capabilities.capabilities
pub import fill.{BUDGET_MS, Candidate, Hole, OFFERED, candidates, candidates_at, holes_in, holes_in_at}
pub import rename.{Renaming, renaming_at}
pub import serve.{serve, serve_with}
```

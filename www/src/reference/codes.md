# Diagnostic codes

Every code Voltaic can emit, by band. A code is `VLT` and four digits.

| Band | Range | What it covers |
|---|---|---|
| Lexical | `VLT0001`–`VLT0013` | Indentation, unterminated literals, bad escapes, malformed numbers, unexpected characters, unbalanced delimiters |
| Parse and shape | `VLT0101`–`VLT0199` | Expected token, expression, name or type; module-scope bindings; reserved words; removed spellings; the shape of a declaration, an operator, a pattern, a label, a unit, a record, a binary pattern, a `do` |
| Names and records | `VLT0301`–`VLT0311` | A name beginning with `__vlt_`, the prefix reserved for names the compiler generates; a missing member; a record without a field an open-record function reads |
| Resolution | `VLT0501` | A bare name that two candidates match at the same level |
| Modes and linearity | `VLT0601`–`VLT0602` | A use no assignment of borrow modes satisfies; a `@linear` value not consumed |
| Effects, async and holes | `VLT0701`–`VLT0711`, `VLT0726` | Error rows, colourless async, user-declared effects and their handlers; an unfilled `?name` hole |
| Rename | `VLT0712`–`VLT0716` | A rename the language server refuses: not a name, a generated name, a name in scope, a use it cannot reach (see [The language server](language-server.md)); and `VLT0712`, a `voltaic refactor` whose generated Rust changed beyond the rename, so nothing was written |
| Refinements (experimental) | `VLT0801`–`VLT0812` | A predicate outside the solver's fragment, an unanswered or unproved obligation, a refined type's check, a ranged literal, the Kani export |
| Sidecars and bindings | `VLT0901`–`VLT0909` | A stale `.vlt.sig`, a rustdoc JSON it cannot read, `@voltaic::export`, an interface file of a newer version |
| Lints | `VLT1001`–`VLT1008` | `unwrap` usage, comment-form `allow` pragmas, a provisional inference conflict, a prefix operator after a callee, a Voltaic 2 `#{x}` hole, the `par` hint, a new binding nobody reads that looks like a typo |

`VLT0191`–`VLT0193` are the debugger's: a breakpoint `voltaic dap` cannot
place, or a debug adapter it cannot start (see [Debugging](debugging.md)).

The authoritative list is the `Code` enum in `crates/voltaic-diag`, and
`crates/voltaic-cli/tests/ui/` holds one fixture per code with its exact
expected output. That corpus is the specification of what each code *says*,
regenerated with `VOLTAIC_UPDATE=1` so a changed message is always reviewed
rather than absorbed into a green build.

## The ones worth knowing before you hit them

| Code | Says | What it usually means |
|---|---|---|
| `VLT0001` | tab in indentation | Voltaic indents with spaces, with no configurable width |
| `VLT0002` | match an enclosing indentation level | A dedent landed between two open columns — a half-finished refactor |
| `VLT0101` | expected `:` after the name | Very often an `instance` in a different file from its `class` |
| `VLT0103` | expected the module's name | A module named after a keyword — `test`, `data`, `class`, `type`, `errors` |
| `VLT0106` | a module-scope binding needs `const` or `static` and a type | `PI = 3.14` at the top level; write the type, `PI : f64 = 3.14`, and it is emitted `const` |
| `VLT0114` | a reserved word used as a name | `given`, `do`, `is` and the other keywords cannot be a binder or a parameter |
| `VLT0118` | a spelling that is no longer one | Source written for an earlier release: 3.x's `::`, `:=`, `&&`, `\|\|`, a prefix `!`, `\x ->`, `f ()`, `println! \-> …`, `newtype`, `errors`, `with`, `continue`, `move`, `@!voltaic::propagate` and a `?` the compiler supplies; 2.0's `self`, `export`, `#[...]`, `\|>`, `try`, braced `data`, `Vec<T>`; and 1.x's `if` and `case … of`. The message names the replacement and `voltaic migrate` writes it |
| `VLT0128` | cannot infer a signature | An unsigned definition reaches no written type anywhere; write one signature |
| `VLT0140` | a pattern test that binds a name | `x is Some n` used as a value; make it a ladder row, where `n` is in scope |
| `VLT0726` | an unfilled hole | A `?name` left in the program; the message names its type |
| `VLT1001` | `unwrap` used | Intended? `@voltaic::allow unwrap` on the line above, or `.must` |
| `VLT1008` | a new binding that is never read | `cuont = 1` inside a block where `count` is bound outside it: `=` bound a new name. Did you mean the outer one? (`VLT1003`, the 3.x shadow warning, is no longer emitted: `=` at the same depth rebinds and in an enclosing scope assigns) |
| `VLT1005` | a prefix `-` or `*` after a callee | `f -b`, with a space before the operator and none after, reads two ways; write `f (-b)` or `f - b` |
| `VLT1006` | a Voltaic 2 `#{x}` hole | In a string, `{x}` is the hole and the `#` is printed. Write `{x}`, or `#{{` for a literal `#{`; `voltaic migrate --interpolation` rewrites it |

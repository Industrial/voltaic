# Diagnostics

Every diagnostic is reported against the `.vlt` you wrote, at the line and
column of your source.

```voltaic
{{#include ../../../examples/hole.vlt}}
```

## Codes

Codes are `VLT` followed by four digits, in bands: `0001`–`0013` lexical,
`0101`–`0199` parse and declaration shape, `03xx` to `09xx` for what the
compiler works out about a program (names, modes, effects, refinements,
sidecars), and `1001`–`1005` lints. The bands are in
[Diagnostic codes](../reference/codes.md).

`VLT0118` is the one a 2.0 program meets most: it marks a spelling that was
**removed**, names the replacement, and `voltaic migrate` writes it for you.

## For tools

Every command that answers once takes `--json` and prints one
`{"schema": 1, "diagnostics": [...]}` document on stdout, with the same shape
the MCP server returns. `docs/JSON_OUTPUT.md` is the schema; see also
[For machines](../machines.md).

## Remapping

The compiler emits Rust, `rustc` judges it, and the resulting diagnostics are
**mapped back onto the `.vlt`** through a source map written beside the
generated file. So a borrow error, a type error or a missing-match-arm error
arrives pointing at your source, not at a line of generated Rust you never
wrote.

That is the mechanism that lets Voltaic have no checkers of its own without
making the error experience worse than Rust's.

## Reading a cascade

Item-boundary recovery means one real error often produces a run of
consequential ones. **Read the first diagnostic, not the longest run of them** —
a `module test` mistake reports its true cause once and then a dozen
`VLT0101`s on the following lines.

## Holes

A hole is a deliberate gap, and there are three, told apart by position.

- **`_` as an argument** is the application hole the example above shows:
  `add _ 1` is a closure of the missing argument.
- **`_` in a written signature** is a type inference fills from the body,
  `twice : u32 -> (u32, _)`; one the body does not settle is `VLT0168`. See
  [Functions](functions.md).
- **`?name` where an expression goes** is a typed hole: an expression you have
  not decided yet. `voltaic build` refuses it with `VLT0726`, naming the type it
  solved for the hole, so an unfinished program says where it is unfinished, and
  the language server offers expressions of that type to fill it with. See
  [The language server](../reference/language-server.md#filling-a-hole).

`voltaic sig` also prints `_`, for a position inference left undecided.

---

The full statement, with every decision and its reasoning, is `docs/03 - Voltaic Surface Design.md`
section 17, *Diagnostics*.

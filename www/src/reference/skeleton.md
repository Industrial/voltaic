# The program skeleton

A **skeleton** is the shape of a function as it runs: what it binds, what it
calls, where it branches and loops, and which closures it builds, each with its
place in the `.vlt`. It is written for tools — an agent, an editor view, a
review script — that want to know what a function does without reading the
generated Rust.

## Getting one

```text
$ voltaic explain main tests/skeleton/shapes.vlt.md
tests/skeleton/shapes.vlt.md: main  32:1
  bind let scaled  34:3
    value:
      call twice (direct, resolved)  34:12
  bind let shown  35:3
    value:
      closure \v  35:12
        body:
          call double (direct, resolved)  35:18
…
$ voltaic explain main src/app.vlt --json
$ voltaic explain --all src/ --json
```

`<fn>` is a function's name, `Type::method`, or the template a specialised copy
was made from, in which case every copy is printed. Paths default to `.`; a
directory is searched for `.vlt` files, and a file in it that does not parse is
skipped.

The skeleton is also a **build output**. `voltaic build` and `voltaic gen` write
`<name>.skel.json` beside each `.rs` or `.vrs` they write. It is derived and
large, so it is not committed (`*.skel.json` belongs in `.gitignore`). `gen`
keeps it in its compile cache with the Rust, so an unchanged file costs nothing,
and removes it with the `.rs` when the `.vlt` goes. `gen --check` ignores it.

The MCP server (`voltaic-mcp`) answers the same question as the
`voltaic_skeleton` tool: `{"path": "src/app.vlt", "name": "main"}`, or no `name`
for every function. It returns the document below.

## The document

```json
{ "skeleton": 1,
  "functions": [
    { "name": "main", "file": "src/app.vlt",
      "span": { "line": 1, "column": 1, "end_line": 6, "end_column": 5 },
      "body": [ { "kind": "bind", "span": { … }, … } ] } ] }
```

`"skeleton"` is the major version. A consumer refuses one it does not know;
within a version, fields are only ever added. A **span** is 1-based line and
column in the `.vlt`, and `null` only for a template copied from another crate,
whose `origin.from` says where it came from.

The skeleton is taken **after specialisation**: a `do` block names the instance
it resolved to, and a function named `__vlt_<template>_<instance>` carries
`origin: {template, instance, from}`.

### The six kinds

Every node has `kind` and `span`.

| kind | carries |
|---|---|
| `bind` | `form` (`let`, `arrow` for `<-`, `draw`, `fn`), `names`, `value`, and `method` when an `arrow` binds through one |
| `call` | `callee`, `via`, `resolved`, `arguments`; `receiver` for a method, `path` when an import gives the callee a longer name, `through` when the callee is a local, `instance` when it is a specialised copy |
| `branch` | `condition`, `arms` (each `{span, nodes}`) |
| `loop` | `form` (`for`, `loop`, `comprehension`), `source`, `body` |
| `closure` | `params`, `body` |
| `unknown` | `reason` |

`via` is one of four values:

- `direct`: a name or path. `resolved` is `true` when the file defines it, or a
  dependency's imported signatures (`voltaic sig --import`) declare it;
- `method`: `x.m args`. `resolved` is `true` when a declared member has that name;
- `value`: a call through a local binding or an expression;
- `argument`: a call through a parameter.

A `value` or `argument` call has `callee: null`. It is **never guessed**: the
skeleton names the local the function came through and stops there.

Operators, literals, tuples, records, field reads and constructor applications
make no node of their own; the nodes inside them are kept, in order. A macro is
a `call` to `"name!"`. Inline Rust, a macro body Voltaic does not parse, and a
`do` block with no resolved instance are `unknown` nodes, never dropped.

The design and the corpus measurement are in
`docs/120 - 122 - Program Skeleton.md`.

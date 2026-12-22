# Modules and metaprogramming

```voltaic
{{#include ../../../examples/module.vlt}}
```

## `module` and `import`

`module name` declares; `import a::b` is Rust's `use`. Two constraints worth
knowing before you name things:

**A module may not be named after a keyword.** `class`, `data`, `test`, `type`
and `errors` are all keywords, so `module test` is `VLT0103` — and item
recovery then reports a dozen `VLT0101`s on the lines *after* it. Read the
first diagnostic, not the loudest run of them.

**Paths use `::` with no spaces around it.** A spaced separator is its own
diagnostic rather than a parse failure, because the intent is unambiguous and
saying so is more useful than failing.

## Visibility and names without imports

`pub` is public, `pub(crate)` crate-visible, and `pub(in path)` path-scoped.
`export` is **removed in 3.0** (`VLT0118`, `voltaic migrate` respells it). See
[Data declarations](data.md) for the example.

A name no `import` brought in is **resolved** against the file's crate, its
dependencies and the standard library, so `import` lines for types and
constructors are no longer needed. When two candidates match at the same level
the resolver does not guess: it is `VLT0501`, naming every candidate. `import`
and `module` stay as keywords, and an explicit `import` wins.

What one file knows about another's `pub` names (their types, arity and
effects) travels in a **sidecar**, `app.vlt.sig`, beside the source.
`voltaic sig --emit` writes it and `voltaic sig --verify` fails when it is
stale; `voltaic sig --import` writes the same for a dependency, from its
rustdoc JSON. With no sidecar, a sibling file is read from its source for
the arity and fallibility of what it defines.

The crate's files are those under its source root: the `src/` beside its
`Cargo.toml`, which is what `voltaic new` creates. `import crate::store::empty`
in `src/app.vlt` is read from `src/store.vlt`, so a bare `empty` there is the
same call it is in its own file, and a member `store.vlt` declares has its type
in `app.vlt` once `store.vlt.sig` is written.

## Attributes

```voltaic
{{#include ../../../examples/attributes.vlt}}
```

An attribute is a line that starts with `@`: `@derive Debug Clone` is Rust's
`#[derive(Debug, Clone)]`, `@doc "text"` is `#[doc = "text"]`, a glued paren
(`@cfg(test)`) is passed to Rust as written, and `@!` is the inner form
(`#![...]`). The `#[...]` and `#![...]` spellings are **removed in 3.0**
(`VLT0118`); `voltaic migrate` respells them. The exceptions to pass-through
are Voltaic's own `@voltaic::…` attributes, which the compiler consumes:
`@voltaic::allow` suppresses a lint, `@!voltaic::propagate` turns on implicit
propagation ([Errors](errors.md)), and `@voltaic::lowering` says how an
instance's `do` is written ([Types](types.md#specialised-classes)). `@lazy`,
`@linear`, `@states` and `@derive … via` are covered where their constructs
are.

## Macros

```voltaic
{{#include ../../../examples/macros.vlt}}
```

Macro *invocation* uses `\->` to introduce a token stream. Macro *definition*
has no Voltaic surface and is reached through the inline-Rust fence.

### Verbatim bodies

```voltaic
{{#include ../../../examples/macro_bodies.vlt}}
```

When a macro's input is not a Voltaic expression — a pattern, an item, a
DSL like `rsx!` — write its body in Rust. A bracket right after `name!`
(`{`, `(` or `[`, spaces allowed between) opens a body that runs to its
matching closer, and a bare `name!` at the end of a line takes the indented
block under it as one, emitted as `name! { … }`. The body is copied through
as written, its bracket kind kept, and each of its lines maps back to its own
line for diagnostics.

Nothing inside is Voltaic. `--`, `~` and `{…}` are Rust text there, a `//`
or `/* */` comment is a Rust comment that reaches the generated code, and
brackets are balanced the way Rust balances them: a bracket inside a string,
a raw string, a char or a comment does not count. An unclosed body is
`VLT0012`, reported at its opener.

## Module-scope bindings

An untyped binding at module scope, `PI = 3.14159`, is `VLT0106`, because Rust
has no `let` there and silently promoting one to a `static` or a `const` would
be Voltaic deciding something that is not its to decide. Write
`const PI : f64 = 3.14159`, or mark a value computed once on first use with
`@lazy` ([Bindings and control flow](bindings.md#lazy-bindings)).

## Literate files

`voltaic build tour.vlt.md` compiles a Markdown file: its `voltaic` blocks, in
order, are one module, and the prose around them becomes the documentation of
the generated Rust. A block marked `voltaic ignore` is shown and not compiled.
Diagnostics name the Markdown line, `voltaic fmt` formats the blocks in place
and leaves the prose alone, and the language server opens the file like any
other. `examples/literate.vlt.md` is the example, and
`docs/110 - 112 - Literate Source Files.md` the design.

## Generated modules and other languages

Two attributes and a command generate code from, or for, something outside
the file. Each is niche and documented where it is designed:

- `@voltaic::provide "app.sql"` above a `module` fills it with types read from
  a SQL schema, migrations or a JSON Schema
  (`docs/124 - 126 - Type Providers.md`);
- `@voltaic::export <crate>` above a `pub` function or `data` writes its PyO3
  binding (`CHANGELOG.md`, *Python bindings*);
- `voltaic ts` prints TypeScript declarations for a file's `data`
  ([TypeScript declarations](../reference/typescript.md)).

## Module organisation

One cohesive group per file: the constructs that belong to one concern and are
read together. `lib.rs` and `main.rs` hold only module declarations,
re-exports, and `main`.

---

The full statement, with every decision and its reasoning, is `docs/03 - Voltaic Surface Design.md`
section 13, *Modules and metaprogramming*.

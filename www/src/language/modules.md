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

`pub` is public, `pub(crate)` crate-visible, and `pub(in path)` path-scoped;
`export` is removed (`VLT0118`, `voltaic migrate` respells it). See
[Data declarations](data.md) for the example.

A name no `import` brought in is **resolved** against the file's crate, its
dependencies and the standard library, so `import` lines for types and
constructors are no longer needed. When two candidates match at the same level
the resolver does not guess: it is `VLT0501`, naming every candidate. `import`
and `module` stay as keywords, and an explicit `import` wins.

## Attributes

```voltaic
{{#include ../../../examples/attributes.vlt}}
```

An attribute is a line that starts with `@`: `@derive Debug Clone` is Rust's
`#[derive(Debug, Clone)]`, `@doc "text"` is `#[doc = "text"]`, a glued paren
(`@cfg(test)`) is passed to Rust as written, and `@!` is the inner form
(`#![...]`). The old `#[...]` and `#![...]` spellings are refused as `VLT0118`;
`voltaic migrate` respells them. The exceptions to pass-through are Voltaic's
own `@voltaic::allow ...` lint suppressions, which the compiler consumes.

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

Nothing inside is Voltaic. `--`, `~` and `#{…}` are Rust text there, a `//`
or `/* */` comment is a Rust comment that reaches the generated code, and
brackets are balanced the way Rust balances them: a bracket inside a string,
a raw string, a char or a comment does not count. An unclosed body is
`VLT0012`, reported at its opener.

## Module-scope bindings

A binding at module scope is an error (`VLT0019`-family), because Rust has no
such thing and silently promoting one to a `static` or a `const` would be
Voltaic deciding something that is not its to decide. Use `const`.

## Module organisation

One cohesive group per file: the constructs that belong to one concern and are
read together. `lib.rs` and `main.rs` hold only module declarations,
re-exports, and `main`.

---

The full statement, with every decision and its reasoning, is `docs/03 - Voltaic Surface Design.md`
section 13, *Modules and metaprogramming*.

# The language server

`voltaic-lsp` speaks the Language Server Protocol to any editor that does:
the clients under `editors/` (Neovim, VS Code and Cursor, Helix and Zed) start
it for `.vlt` and `.vlt.md` files and need no setting of their own for what
this page describes. Vim has no client and gets none of it.

Everything here is answered from Lattice, the inference engine the compiler
already runs, through one query over the open document. The server keeps no
resolver of its own, so what it offers is what the compiler knows. None of it
is a type check: rustc still has the last word on whether a program is right.

## Completion

| Where the cursor is | What is offered |
|---|---|
| on a name, or on nothing | every local, parameter and top-level definition visible there, with its type, and the file's constants, `data` types and constructors |
| after `value.`, where `value` is a `data` of the workspace | its fields, its methods, the members of every class it has an instance of in the file, and the fields and methods published by the workspace crates the file imports |
| after `value.`, for any other value | a short list of common standard-library methods (`len`, `iter`, `to_string`, …), marked as partial |

The text being typed rarely parses, since `x.` is not an expression yet.
Completion tries the text as it is, then without the partial word, then with
`()` in its place, and answers from the first of the three that parses.

**Not offered:**

- members of a dependency's types, until the dependency-signatures work
  (Industrial/voltaic#45) reaches methods;
- members of a type declared in another file of the same crate;
- keywords.

## Find references

References follow binders, not spellings. A local that shadows another keeps
its own uses, and a top-level definition's references are its signature, every
equation head and every call. A name used inside a string interpolation
(`"{count}"`) or a macro argument (`assert! \-> n > 0`) is a reference like any
other. The declaration is included when the editor asks for it.

## Rename

Rename edits every reference in the open document at once, so the program
compiles to the same Rust apart from the name. When it cannot promise that, it
refuses, and the editor shows the reason:

| Code | Refused because |
|---|---|
| `VLT0713` | the new name is a keyword, or is not one identifier |
| `VLT0714` | either name begins `__vlt_`, the prefix of names the compiler generates, or the definition is a specialised template whose copies would be named like another template's |
| `VLT0715` | the new name is already in scope where the old one is declared |
| `VLT0716` | the name is also written where Lattice does not read it (a verbatim macro body such as `vec![n, n]`, a `rust` block, or a format string it cannot parse), or it is published in the file's `.vlt.sig` and another file imports it |

A rename never edits another file. A definition another file imports is
refused rather than renamed in one place and left broken in the other.

## Inline evaluation

A top-level binding with no parameters and nothing but `fail` or `none` in its
row is evaluated on save, and its value appears at the end of its line. Anything
that does I/O, mutates, panics, or calls into a dependency gets an **Evaluate**
lens instead, and runs only when you click it. Nothing runs in an untrusted
workspace.

Inside a function, a binding whose right-hand side names no local, at any depth
and over any number of lines, gets an **Evaluate** lens too, and so does a
closed last expression of a body. An argument or a branch does not yet.

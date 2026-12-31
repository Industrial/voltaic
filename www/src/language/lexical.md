# Lexical surface

What a Voltaic token is. Most of it is Rust's, and the differences are few
enough to list.

{{#include ../../../examples/comments.vlt.md:2:}}

## Comments are trivia, and trivia survives

`--` opens a comment and `-- |` a doc comment. Both reach the generated `.vrs`,
because the `.vrs` is a human-facing artifact and a compiler that throws your
comments away produces output nobody wants to read.

Inside the compiler's own source the rule is reversed: zero comments, enforced
over every ported crate. Reasoning there belongs in `docs/` and in commit
messages, where it can be dated and corrected.

## `@` and `{…}`, and no `#`

Two marks do the work a sigil does elsewhere. A line that starts with `@` is an
**attribute** (`@derive Debug`, `@doc "text"`, `@!` for the inner form), and a
`{…}` inside any string literal is an **interpolation**. `@` glued to the end of
an operand is a mode ascription, `name@clone`; see
[Functions](functions.md).

`#` has no role of its own. The `#[...]` attribute and the `#{...}` interpolation
are **removed in 3.0**: `#[...]` is `VLT0118`, `voltaic migrate` respells both,
and a `#` now appears only where Rust's own text carries one, as in a raw string
`r#"…"#` or the format specification `{n | #x}`.

## Operators are declared, not discovered

The operator table is closed, and a longest-match rule orders it so that `>>>`
is tried before `>>` before `>`. The function-composition operators `>>>` and
`<<<` are **removed in 3.0** (each is `VLT0118`); the lexer still produces
`>>>`, to close three nested generics in Rust text (a `rust` block, or the
3.x `given <…>` binder). That ordering
is load-bearing and is asserted by a test inside the lexer rather than by the
grammar, because the grammar's flat alternation would accept `>>` followed by
`>` without complaint.

Compound assignment is part of the table: `x += 1`, and the same for
`- * / % ^ & | << >>`. See [Bindings and control flow](bindings.md).

## About twenty keywords

Voltaic 3 reserved **38** words. Voltaic 4 cuts the list to about twenty, the
final count asserted by a test when #527 closes: `data`, `class`, `type`,
`where`, `pub`, `import`, `module`, `test`, `rust`, `do`, `loop`, `break`,
`else`, `is`, `or`, `and`, `not`, `Self`, `true` and `false`, with `return`
pending its ruling. `newtype`, `errors`, `given`, `instance`, `union`,
`extern` (the block), `static`, `unsafe`, `continue`, `with`, `deriving`, `mut`,
`move`, `async` and `const` leave it: each is inferred, merged into another
construct or moved into a `rust` block. `newtype`, `errors`, `with`,
`continue`, `union`, `static`, `unsafe`, an `extern` block and a closure's
`move` are refused today with `VLT0118`, naming the replacement. `instance`,
`given`, `return`, a written `mut`, `const` and `async` are retired but still
build, until the migrator can rewrite every use of them; `voltaic migrate`
already respells most. The keyword table itself has not been cut yet (#527), so
these words are still reserved and cannot be names. `as`, `dyn`, `fn`, `impl`,
`from`, `ref`, `raw`, `via`, `par` and `unit` are contextual, not reserved. A
reserved word used as a name is `VLT0114`.

## The boolean operators are words

`is` tests a value against a pattern and `or` joins alternatives inside one:
`age is 13 or 14 or 15`. Conditions are combined with `and`, `or` and `not`,
which are Rust's `&&`, `||` and `!` at the same precedence. After `is`, `or`
continues the pattern, so a disjunction with a test brackets it:
`(x is A) or y > 0`.

## This example does not compile, deliberately

`examples/lexical.vlt` is the error-path example: it exercises token forms that
no parser rule accepts, so it is the one file in the corpus asserted to
**fail**. That is also why the corpus holds one more example than it holds
golden expectations, which is not an off-by-one — `docs/STATUS.md` measures
both counts from the working tree. It is quoted here rather than included,
because a sample that does not compile would read as one that does.

---

The full statement, with every decision and its reasoning, is `docs/03 - Voltaic Surface Design.md`
section 4, *Lexical surface*.

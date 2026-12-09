# Lexical surface

What a Voltaic token is. Most of it is Rust's, and the differences are few
enough to list.

```voltaic
{{#include ../../../examples/comments.vlt}}
```

## Comments are trivia, and trivia survives

`--` opens a comment and `-- |` a doc comment. Both reach the generated `.vrs`,
because the `.vrs` is a human-facing artifact and a compiler that throws your
comments away produces output nobody wants to read.

Inside the compiler's own source the rule is reversed: zero comments, enforced
over every ported crate. Reasoning there belongs in `docs/` and in commit
messages, where it can be dated and corrected.

## The `#` sigil has six forms

`#` is resolved by **longest match**, which is why the inventory matters more
than the individual spellings. The forms cover interpolation (`#{...}` inside a
string), attributes (`#[...]`), and the word-list literal `%w`. There are no
other sigils — a surface that grows one sigil per idea becomes unreadable at
about six, so the budget was spent deliberately.

## Operators are declared, not discovered

The operator table is closed, and a longest-match rule orders it so that `>>>`
is tried before `>>` before `>`. The function-composition operators `>>>` and
`<<<` are **removed** (each is `VLT0118`); the lexer still produces `>>>`, to
close three nested generics as in `Vec<Vec<Vec<i32>>>`. That ordering is load-bearing and is asserted
by a test inside the lexer rather than by the grammar, because the grammar's
flat alternation would accept `>>` followed by `>` without complaint.

## Thirty-nine keywords

Voltaic 3 reserves **39** words, a count a test asserts. `if`, `case`, `of`,
`for`, `while`, `until`, `guard`, `otherwise`, `try`, `catch` and `export` are
not among them: each is `VLT0118`, which names its replacement. `pub` took
`export`'s place, and `ref` and `raw` are contextual, not reserved.

## `and` / `or` / `not`

Words, not symbols. `&&`, `||` and `!` remain available as Rust's, but the
worded forms are canonical in Voltaic source — chained comparison and the
pattern-test operator `is` read as English with them and as line noise without.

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

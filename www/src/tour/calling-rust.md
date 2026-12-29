# Calling Rust

Everything in Voltaic becomes Rust, so calling Rust is not interop — it is the
normal case. There are three levels, and you will almost always want the first.

## Just call it

Rust paths, types, traits and macros are available as themselves, with `.` as
the only path separator: `std.fs.read_to_string path`, `Vec.new!`, `u32.MAX`. The
generated Rust has the `::`. `import std.fmt.Write` brings a path into scope
exactly as `use` does.

{{#include ../../../examples/reachability.vlt.md:2:}}

That example is the repository's own map of what a Voltaic program can reach,
and it is in CI, so it is the honest answer rather than an aspiration.

## Method calls put the receiver first

`x.max 3` is `x.max(3)`: the receiver leads, so a chain reads left to right.
For a call with no arguments write `!` after the name: `x.len!`, and a chain
reads `xs.iter!.copied!.sum!`. The `!` is the whole difference from a field
read, since `x.len` on its own selects a field called `len`. The same `!` calls
a function of no arguments, `answer!`, and a field holding a function,
`(s.on_click)!`. An argument is written bare: where the parameter is `&T` or
`&mut T` the compiler writes the borrow.

A `.` in **head** position is the older receiver-last form and still works:
`.len xs` is `xs.len()` too. That is what lets a method compose with parenless
application.

A bare `(.f)` is a one-argument lambda. It calls `f` when `f` is a member your
program declares or one of the common standard methods (`len`, `to_string`,
`clone` and the like), and reads a field called `f` otherwise.
[Functions](../language/functions.md) has the rule.

## The escape hatch

When a construct has no Voltaic spelling, write Rust directly:

```voltaic
{{#include ../../../examples/reachability.vlt.md:67:71}}
```

The body is emitted **verbatim and undecoded**: the `\n` above stays two
characters. The one thing to know is the brace. A fence is a string, and every
string interpolates, so a literal brace is written doubled, `{{` and `}}`, as
in any other string. Nothing else inside a fence is parsed, which means nothing inside it is
checked by Voltaic either: `rustc` is the only authority on a fence's contents,
and `voltaic check` is how you hear its verdict.

Use it for what has no surface. Defining a macro is the Rust construct that
has none; [Declined and unreachable](../reference/declined.md) says why, and a
fixture that CI asserts **still fails** pins it, so if that ever changes the
build breaks until the documentation is updated too.

## What you get back

Nothing is wrapped. A Voltaic `data` becomes a Rust `enum` or `struct` with the
same name and the same fields; a Voltaic function becomes a Rust `fn`. Other
Rust code can call it without knowing Voltaic was involved, and
`examples/cargo-project/` is a worked example of exactly that: a normal cargo
crate whose build script transpiles `.vlt` into `OUT_DIR`.

## The other direction, and other languages

`voltaic lift file.rs` turns existing Rust into Voltaic, keeping what it cannot
express in `rust` blocks and checking that the result builds to the same Rust:
see [Lifting Rust](../reference/lift.md). `voltaic ts` prints TypeScript types
and guards for a file's `data` declarations:
see [TypeScript declarations](../reference/typescript.md).

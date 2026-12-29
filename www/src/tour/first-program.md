# Your first program

{{#include ../../../examples/print.vlt.md:2:}}

Five things are happening, and four of them are the surface decisions that
define the language.

**`greeting : &str -> String`** is a type signature, written separately from
the definition. The `:` reads "has type". The signature is **optional**: without
it Voltaic infers the same `fn greeting(name: &str) -> String`. Writing it is how
you say what you meant rather than what you happened to write. In Voltaic 4
`main` needs none at all: a body whose last line is a statement returns `()`, so
`main =` on its own is the whole header, and the `main : ()` line in the sample
is the 3.x spelling, which still builds.
[Functions](../language/functions.md) covers when a signature can be dropped
and when inference has nothing to go on.

**`main =`** begins that definition. Its body is everything indented beneath
it, which is the off-side rule; a later chapter is about that alone.

**`count = 3`** binds a name. There is no `let`, and the type is inferred.

**`print "{count} rows, {count * 2} cells"`** prints a line. `print` takes a
string literal, and **every string literal interpolates**: a `{...}` hole holds
any expression, a call included, as `{greeting "world"}` shows. `print` is not
a library function. It lowers to Rust's `println!`, so the generated Rust is
what you would have written by hand, and [Strings](../language/strings.md) has
the format specifications.

**The last line is the result.** A body is a sequence of statements whose
final line is the value. When that line is a statement or a call that gives
`()`, as here, the function returns `()`, so Voltaic 4 needs no closing `()`
line; the one at the end of the sample is the 3.x spelling, and
`voltaic migrate` deletes it.

## The same line through Rust's macro

{{#include ../../../examples/hello.vlt.md:2:}}

This sample is still in the 3.x spelling, `println! \-> "hello"`. In Voltaic 4
a macro is called the way a function is: its name, then its arguments by
juxtaposition, and the compiler writes the `!`. So the line is `print "hello"`
(which lowers to `println!`), `assert_eq a b` is `assert_eq!(a, b)`, and a
`macro_rules!` of your own is called the same way. Rust's newline-less `print!`
is `std.print`.
[Modules and metaprogramming](../language/modules.md) covers macros.

## Build it

```bash
voltaic build hello.vlt     # emit hello.vrs - ordinary, readable Rust
voltaic check hello.vlt     # run rustc, report against hello.vlt
rustc hello.vrs -o hello    # the .vrs is Rust: compile it and run ./hello
```

`check` is the one to reach for while writing. It compiles the generated Rust
and then **remaps every diagnostic back onto your `.vlt`**, so a borrow error
arrives pointing at the source you wrote rather than at generated code you
did not. `voltaic check --watch hello.vlt` reports again on every save.

There is no `voltaic run`. A program you keep is a Cargo crate, and Cargo runs
it: the next chapter, [A project](new-project.md), makes one with
`voltaic new`.

## Try an expression

```bash
voltaic eval "1 + 2 * 3"                   # - : i32, then 7
voltaic eval --load shapes.vlt "area 2 3"  # with shapes.vlt's definitions in scope
voltaic repl                               # one input per line; :quit leaves
```

Neither is an interpreter. Each input is compiled like any other Voltaic and
then by rustc, and the program is run, so what you see is what compiled code
printed: the type rustc chose, the effects Lattice inferred, and the value.
Inside a Cargo project the session depends on the project, so its `pub`
functions and its dependencies are in reach.

## Reading what was inferred

Voltaic infers types, borrow modes and effects, and none of them is written in
the source. Three places show them: `voltaic sig hello.vlt` prints the judgement
of every definition, an editor with inlay hints shows the same thing beside the
code (see [The language server](../reference/language-server.md)), and the
`.vrs` states every type in full.

## The `.vrs` is meant to be read

`voltaic build` writes `hello.vrs`, and that file is an artifact you are
expected to open. Comments survive into it (they are trivia, and trivia is
never discarded), so the output reads as reviewable Rust rather than as a
compiler's scratch file. If you ever stop using Voltaic, the `.vrs` is your
program.

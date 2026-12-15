# Your first program

```voltaic
{{#include ../../../examples/hello.vlt}}
```

Four things are happening, and three of them are the surface decisions that
define the language.

**`main : ()`** is a type signature, written separately from the definition.
The `:` reads "has type", and `()` is Rust's unit, so this function returns
nothing. The signature is **optional** — `main =` on its own also compiles, and
Voltaic infers the same `fn main()` — but writing it is how you say what you
meant rather than what you happened to write.
[Functions](../language/functions.md) covers when a signature can be dropped
and when inference has nothing to go on.

**`main =`** begins that definition. Its body is everything indented beneath
it, which is the off-side rule; the next chapter is about that alone.

**`println! \-> "hello"`** is a macro call. `println!` is Rust's own macro,
unchanged, and `\->` introduces its arguments. Voltaic writes macro arguments
after an arrow rather than inside parentheses because a macro takes a token
stream rather than an expression list, and the arrow is where that change of
grammar happens.

**`()`** on its own line is the result. A body is a sequence of statements
whose final expression is the value, so a function returning unit ends with
unit written out. That is not noise: it is the difference between a body whose
tail is the `println!` and one whose tail is `()`.

## Build it

```bash
voltaic build hello.vlt     # emit hello.vrs - ordinary, readable Rust
voltaic check hello.vlt     # run rustc, report against hello.vlt
voltaic run hello.vlt       # build, compile and execute
```

`check` is the one to reach for while writing. It compiles the generated Rust
and then **remaps every diagnostic back onto your `.vlt`**, so a borrow error
arrives pointing at the source you wrote rather than at generated code you
did not.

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

## The `.vrs` is meant to be read

`voltaic build` writes `hello.vrs`, and that file is an artifact you are
expected to open. Comments survive into it — they are trivia, and trivia is
never discarded — so the output reads as reviewable Rust rather than as a
compiler's scratch file. If you ever stop using Voltaic, the `.vrs` is your
program.

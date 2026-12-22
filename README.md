# Voltaic

**A Haskell-shaped surface over Rust's semantics.** Voltaic is a source-to-source compiler: `.vlt`
in, `.vrs` containing ordinary Rust out. You get equations, guards, pattern rows, type classes,
method chains, sections and comprehensions — and then rustc type-checks and borrow-checks the result,
because rustc is the authority on types and borrows. Voltaic infers them and writes them down; it
has no borrow checker of its own and must never grow one.

[![The book](https://img.shields.io/badge/docs-the%20book-A85C32.svg)](https://industrial.github.io/voltaic/)
[![CI](https://github.com/Industrial/voltaic/actions/workflows/ci.yml/badge.svg)](https://github.com/Industrial/voltaic/actions/workflows/ci.yml)
[![CodeQL](https://github.com/Industrial/voltaic/actions/workflows/codeql.yml/badge.svg)](https://github.com/Industrial/voltaic/actions/workflows/codeql.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-A85C32.svg)](LICENSE)

### Start with [the Voltaic book →](https://industrial.github.io/voltaic/)

The tour, the full language reference and the install guide live there. This README is the short
version.

[Install](https://industrial.github.io/voltaic/tour/install.html) ·
[Your first program](https://industrial.github.io/voltaic/tour/first-program.html) ·
[The off-side rule](https://industrial.github.io/voltaic/tour/off-side-rule.html) ·
[Calling Rust](https://industrial.github.io/voltaic/tour/calling-rust.html) ·
[Language reference](https://industrial.github.io/voltaic/language/lexical.html)

There is no runtime, no garbage collector and no standard library. There is Rust's, because the
output *is* Rust — Voltaic's answer to "where is the `Vec`" is "crates.io".

---

## The language, in one file

This is the top of `examples/guards.vlt`, below its header comment and otherwise unedited:

```voltaic
-- A ladder, with `_` as the final catch-all — the same wildcard a pattern row and
-- a parameter pattern use. Row 99 wave 2 deleted `otherwise`: one spelling for
-- one meaning, and the keyword it cost was the eleventh of fifty-eight.
tier : u64 -> &'static str
tier spend
  | spend > 10_000 = "platinum"
  | spend > 1_000  = "gold"
  | _              = "basic"

-- Several equations, each with a short body on the `=` line.
fib : u64 -> u64
fib 0 = 0
fib 1 = 1
fib n = fib (n - 1) + fib (n - 2)
```

and this is the `.vrs` it compiles to (`tests/golden/guards.vrs`), cut at the same place:

```rust
// A ladder, with `_` as the final catch-all — the same wildcard a pattern row and
// a parameter pattern use. Row 99 wave 2 deleted `otherwise`: one spelling for
// one meaning, and the keyword it cost was the eleventh of fifty-eight.
fn tier(spend: u64) -> &'static str {
    if spend > 10_000 {
        "platinum"
    } else if spend > 1_000 {
        "gold"
    } else {
        "basic"
    }
}

// Several equations, each with a short body on the `=` line.
fn fib(n: u64) -> u64 {
    match n {
        0 => 0,
        1 => 1,
        n => fib(n - 1) + fib(n - 2),
    }
}
```

Three things in that output are deliberate and load-bearing.

**The comments survived.** Comments are trivia, never discarded — the `.vrs` is a human-facing
artifact, not an intermediate you are supposed to ignore. You can read it, review it, and step
through it in a debugger.

**It is boring Rust.** No trait objects you did not ask for, no `Box`, no runtime shim. A guard
ladder is an `if`/`else` chain; pattern rows are a `match`. If you can read Rust, you can audit
what Voltaic did.

**Generated names are namespaced.** Anything Voltaic invents carries the `__vlt_` prefix, and your
identifiers may not use it — so a generated binder can never shadow one of yours.

Every Voltaic sample in this README is an excerpt of a program under `examples/`, and
`crates/voltaic-cli/tests/readme_samples.rs` fails if one stops being one, so what you read here
builds and runs.

---

## What the surface actually gives you

### Strings that interpolate, and `print`

```voltaic
greeting : &str -> String
greeting name = "hello, {name}"

main : ()
main =
  count = 3
  print "hello"
  print "{count} rows, {count * 2} cells"
  print "{greeting "world"}"
  ()
```

A `{...}` hole holds any expression; a literal brace is `{{` or `}}`. (`examples/print.vlt`)

### Data, members and classes

`data` declares a record or a sum type, one field per line. Members sit under the type and read
its fields by name; a block headed by a class name implements that class. `class` is Rust's
`trait`, and `Self` in a signature's first position marks the receiver.

```voltaic
data Square
  side f64

  pub perimeter : f64
  perimeter = 4.0 * side

  Shape
    area : f64
    area = side * side

    describe : &Self -> &'static str
    describe = "a square"
```

(`examples/class.vlt`)

### A pattern test is a value

```voltaic
round : &Shape -> bool
round s = s is Shape::Circle _ or Shape::Dot

squares : &[Shape] -> usize
squares xs = (xs.iter ().filter (\s -> *s is Square _)).count ()

describe : &Shape -> &'static str
describe s =
  | s is Shape::Circle r && *r > 2 = "a big circle"
  | s is Shape::Circle _           = "a circle"
  | _                              = "something else"
```

`scrutinee is Pattern` lowers to `matches!`, and inside a ladder row the pattern binds. (`examples/pattern_test.vlt`)

### Sections and method calls

```voltaic
  rights : Vec i32 = (xs.iter ().map (+ 10)).collect ()
  lefts : Vec i32 = (xs.iter ().map (10 -)).collect ()
  words = vec!["a", "bb", "ccc"]
  lens : Vec usize = (words.iter ().map (.len)).collect ()
  texts : Vec String = (xs.iter ().map (.to_string)).collect ()
```

A method call is `x.f ()`, and a chain continues on the next line with a leading `.name`.
`(+ 10)` and `(10 -)` are sections; `(.len)` calls `len` on its argument. (`examples/short_lambda.vlt`)

### Comprehensions

```voltaic
  doubled = [n * 2 | n in xs]
```

The brackets choose the container: `[…]` is a `Vec`, `{c | c in xs}` a `BTreeSet`, and
`{k: v | k in xs}` a `BTreeMap`. (`examples/comprehension.vlt`)

### Errors without the ceremony

```voltaic
twice : &str -> Result i32 String
twice a =
  x = parse a
  Ok $ x * 2
```

Under `@!voltaic::propagate` a fallible call whose value is used propagates without a `?`; `~e`
keeps the `Result` as a value, and `(e else v)` supplies a fallback. `$` is grouping that runs to
the end of the expression and lowers to nothing. (`examples/propagate.vlt`)

### Labelled arguments

```voltaic
transfer : u64 -> u64 -> u64 -> u64
transfer from to amount = from * 100 + to * 10 + amount
```

`transfer from: 1 to: 2 amount: 3` is `transfer(1, 2, 3)`: a label is checked against the
definition and then erased. (`examples/labels.vlt`)

### Off-side rule

Indentation is significant; there are no braces and no semicolons. Blocks are opened by layout,
which is why a guard ladder and a `where` group read as outlines rather than punctuation.

Every one of these lowers to ordinary Rust that rustc then checks exactly as it would the
written-out form — which is the only reason they are admissible. Voltaic has no borrow checker and
no exhaustiveness checker, and must never grow one. The book's
[language chapters](https://industrial.github.io/voltaic/language/lexical.html) have the rest.

---

## It compiles itself

**All seventeen crates under `crates/` are written in Voltaic.** The compiler's lexer, parser,
emitter, formatter, diagnostics, driver, CLI, LSP server and MCP server are `.vlt` files;
27,600 lines of them. The Rust under each crate's `src/` is *generated*, `.gitignore`d, and not
in the index.

So a clean clone has no Rust in it at all. What bridges the gap is `seed/voltaic-g2.wasm` — a
WebAssembly build of a previous Voltaic compiler, which `./bootstrap.sh` runs under `wasmtime` to
regenerate every crate. These tests keep that honest:

| Test | What it proves |
|---|---|
| `blob.rs` | the committed blob is the one `seed/SEED.md` records (provenance) |
| `bootstrap.rs` | a clone *without* the generated Rust rebuilds it byte-identically |
| `fixpoint.rs` | `stage1 == stage2` — the compiler reproduces itself |

The seed is a build artifact rather than a release, so version skew is closed by two commands
instead of rustc's `cfg(bootstrap)` or Go's version chain. `seed/SEED.md` has the whole story.

---

## Quick start

To *use* Voltaic, install the compiler from crates.io — no clone, no bootstrap:

```bash
cargo install voltaic-cli voltaic-lsp voltaic-mcp   # `voltaic`, the language server, the MCP server
voltaic build hello.vlt        # -> hello.vrs
```

[Install](https://industrial.github.io/voltaic/tour/install.html) in the book covers the other
routes, including Nix.

To work *on* Voltaic, build from source. `./bootstrap.sh` is not optional: a clean clone contains
no generated Rust at all, because every crate is written in Voltaic.

```bash
git clone --recurse-submodules https://github.com/Industrial/voltaic
cd voltaic
./bootstrap.sh                 # generate every crate's Rust from the seed
cargo build
```

Then:

```bash
cargo run -p voltaic-cli -- build examples/hello.vlt   # -> examples/hello.vrs
cargo run -p voltaic-cli -- check examples/hello.vlt   # run rustc, report against the .vlt
cargo run -p voltaic-cli -- fmt   examples/hello.vlt   # the canonical formatter
cargo run -p voltaic-cli -- gen   src/ out/            # a whole tree; --workspace, --check
```

Diagnostics are reported against the `.vlt` you wrote, with 1-based line and column in
characters — not against the generated Rust.

`examples/*.vlt` is the CI-checked source of truth for what works today: 98 programs, each one
compiled, run, and compared against its expected output.

---

## Layout

The workspace splits along pipeline stages.

| Crate | Role |
|---|---|
| `voltaic-lexer` | off-side-rule lexer; spans, trivia, whitespace adjacency |
| `voltaic-ast` | syntax tree types, no logic |
| `voltaic-parser` | hand-written recursive descent (Pratt loop for expressions) |
| `voltaic-lattice` | the inference engine: types, effect rows, ownership modes and refinements |
| `voltaic-emit` | the Rust source emitter |
| `voltaic-ts` | TypeScript types and guards for a source file's `data`, `type` and `const` |
| `voltaic-fmt` | the canonical formatter |
| `voltaic-diag` | diagnostics and source maps |
| `voltaic-driver` | the incremental driver, cache and lints |
| `voltaic-cli` | the `voltaic` binary, plus the end-to-end and golden harnesses |
| `voltaic-lift` | Rust in, Voltaic out: `voltaic lift`, checked by building the result back to Rust |
| `voltaic-dap` | a Debug Adapter Protocol proxy that maps `.vlt` breakpoints and frames onto the generated Rust |
| `voltaic-lsp` | language server |
| `voltaic-mcp` | MCP server (`voltaic_build`, `voltaic_check`, `voltaic_fmt`, `voltaic_source_map`, `voltaic_skeleton`, and `voltaic_reference`, the language reference by section) |
| `voltaic-bench`, `voltaic-fuzz`, `voltaic-seed` | throughput, fuzzing, and the wasm seed |

Within a crate, **one cohesive group per file**, `src/` is a shallow module tree, and no
file carries a comment — all three machine-checked.
`docs/06 - Voltaic Code Architecture.md` has the rules; [AGENTS.md](AGENTS.md) has the
conventions that are load-bearing rather than stylistic.

---

## Development

Everything runs through [moon](https://moonrepo.dev), inside a [devenv](https://devenv.sh) shell:

```bash
devenv shell
moon run :check          # cargo check, per crate, cached
moon run :lint           # cargo fmt --check && cargo clippy -D warnings
moon run :test           # cargo nextest, per crate, cached
moon run :build :audit :coverage :docs
moon run :format         # treefmt: Rust, Nix, shell, JS/TS, YAML, TOML
```

The Rust targets are **per-crate and cached**, defined once in `.moon/tasks/tag-crate.yml`. A
one-line edit re-checks one crate, not all seventeen crates.

**Edit the `.vlt`, never the `.rs`.** After a change, regenerate with:

```bash
VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test port
```

which compiles the generated tree before writing it and refuses a generation that does not
compile — so a bad change leaves `src/` untouched rather than broken.

Three blessable corpora, each asserting a different thing about a program:

```bash
VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test examples  # tests/golden/*.vrs — the text
VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test ui        # tests/ui/*.stderr — the diagnostic
VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test run       # *.stdout — what it prints
```

Blessing rewrites the expectations and then fails the run, so a blessed diff is always reviewed
rather than absorbed into a green build.

---

## Documentation

**[The Voltaic book](https://industrial.github.io/voltaic/)** is the documentation — the tour, the
install guide and the full language reference. Start there.

`docs/` is something else: this repository's own design record, and it is numbered. `01`
specification, `02` blueprint, `03` surface design, `04` plan of plans, `05 - NN -` one per plan,
`06` code architecture, plus `COMPILER.md` for toolchain decisions and `CONFORMANCE.md` for what
the surface covers today. Useful if you are working *on* Voltaic rather than *in* it.

---

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Commits are signed off
([DCO](https://developercertificate.org/)) and follow conventional commits. Security issues go
through [SECURITY.md](SECURITY.md), not public issues.

## License

[MIT](LICENSE).

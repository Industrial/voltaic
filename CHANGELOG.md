# Changelog

Notable changes per release. `docs/RELEASING.md` is how a release is cut.

Entries for shipped versions are left as they were written, so an older one may
cite a file or a channel that no longer exists — `docs/NIXPKGS.md` and the
nixpkgs route in 0.1.1 below, for instance, both retired in 0.2.0.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and
versions follow [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- **`voltaic lean`: a Lean 4 model of the pure fragment of a `.vlt` file**
  (Industrial/voltaic#65). A new crate, `voltaic-lean`, prints the model from the
  parser's syntax tree, so a theorem about it is a theorem about the source for
  every input, checked by Lean before any Rust exists. Records become structures,
  variants become inductive types, and functions and plain instance members
  become definitions. Machine integers are bounded: arithmetic that can overflow
  returns `Voltaic.Run`, so a function that can panic says so in its return type
  and one that cannot does not. Every declaration left out is reported with its
  reason. `voltaic lean --prelude` prints the one Lean file a model imports; it
  needs core Lean only, no Mathlib.

  Over the compiler's own 1,601 declarations it models 153 (9.6%), and Lean
  accepts the model of all 129 files. Sixty percent of what is left out is a
  type defined in another file; `docs/LEAN.md` has the breakdown and the
  fragment. `moon run :lean-check` runs Lean over the golden models and the
  proofs about them. The devenv shell pins Lean 4, and `:lean-check` is in the
  push gate and in CI.

- **A Lean proof that a source map survives being written and read back**
  (Industrial/voltaic#67). `crates/voltaic-diag/proofs/` models `render_map` and
  `parse_map` by hand and proves `parse_map (render_map m) = Ok m` for every
  well-formed map, with one counterexample per precondition. No compiler code
  changes. The proof found that a source path ending in `\r` reads back with no
  error and a different path, and that a blank line inside a map is skipped but
  still counted; neither is fixed here. `moon run :lean-check` now checks every
  `crates/*/proofs/*.lean`.

- **`voltaic build --verifiable`: a second lowering an outside verifier can
  read** (Industrial/voltaic#66). Opt-in; the default output is unchanged. Under
  the flag a function-level `?` is written as the `match` it means, for `Option`
  and for `Result`, and an iterator chain of `filter` and `map` collected into a
  `Vec` is written as a `for` that pushes. A `?` inside a closure, and a chain
  whose closure cannot be inlined, are left alone. On
  `SourceMap::synthetic_lines` the Aeneas verifier goes from five unmodelled
  functions and Lean that does not compile to none and Lean that does; on
  `SourceMap::origin` from three to one. The run corpus is built both ways and
  must print the same. `docs/LEAN.md` has the table and what is left alone.

- **A template with two higher-kinded constructor variables is specialised**
  (Industrial/voltaic#91). `zipped : Monad m, Monad n => m<a> -> n<b> -> …` was
  refused; it is now copied once per pair of constructors it is called at, named
  for both in the order its bounds name them (`__vlt_zipped_option_result`), and
  each `do`, member and template call inside a copy resolves at its own
  constructor. Lattice records one constructor per variable at each call site.
  A pair whose two instances would share an argument name — `Result` for both,
  giving the two error types one `E` — is `VLT0129`, since milestone 1 renames
  neither. Programs with no higher-kinded class are unchanged.

- **A template called in a comprehension, a section, a `where` function or the
  function `over` applies is specialised** (Industrial/voltaic#87). Lattice did
  not walk these, so such a call had no site and was `VLT0130` even when a
  captured value or a typed parameter fixed its constructor. It now walks them:
  a comprehension's draws are bound, a section's operand is typed, a `where`
  function is typed from its own signature, and the lambda `over` applies takes
  the selected field's type, so a template `t` in `over (.held) (\x -> t x x) s`
  resolves from the field alone. A call fixed only by an iterator's element type —
  `.map (\x -> both x x)` or `[ both x x | x in xs ]` — is still `VLT0130`, and
  is Industrial/voltaic#106. Programs with no higher-kinded class are unchanged.

- **An explicit `bind m f` is lowered under a `statement` instance**
  (Industrial/voltaic#80). It was `VLT0131`, lowered only through a `closure`
  instance. It is now `f(m?)`, the instance's own `bind m f = f m?`: written
  bare at the tail of a function whose declared return is the constructor, and
  inside a `try` block anywhere else, as a `do` is. A lambda `f` binds its
  parameter instead, `let n = m?;` then its body, since rustc cannot infer a
  closure's parameter from the call. A `bind` given anything but two arguments
  is still `VLT0131`. Programs with no higher-kinded class are unchanged.

- **The monad laws are tested per instance, over the specialised copies**
  (Industrial/voltaic#82). `crates/voltaic-cli/tests/laws.rs` compiles each
  fixture under `crates/voltaic-cli/tests/laws/` with rustc and runs it: one
  instance each, `Option` and `Result e` in `statement` and `closure` form, and
  each side of left identity, right identity and associativity written as a
  template, so what runs is the copy the specialiser wrote. Every sample must
  print equal sides under the default and `--verifiable` lowerings, every law
  must be sampled on a success and a short circuit, and the Rust must hold a
  `__vlt_` copy of every side and none of the templates. No compiler code
  changes.

### Changed

- **Statement form reaches every clause of a multi-clause function**
  (Industrial/voltaic#92). A `statement` instance's `do` at a function's tail
  was written as `let p = e?;` statements only when the function had a single
  clause with irrefutable patterns; at the tail of any clause of a multi-clause
  function it fell back to a `try` block, an immediately invoked closure. Each
  clause's tail `do` is now spliced into that clause's `match` arm as `?`
  statements, in ordinary functions and in a template's copies alike. A guarded
  clause's rows still use a `try` block. The program means the same either way;
  programs with no higher-kinded class are unchanged.

### Fixed

- **A local named like a class member hides it only where it is in scope**
  (Industrial/voltaic#90). The specialiser took any name a function bound —
  a `pure = …` binding, a lambda parameter, a pattern — to be that local
  everywhere in the function, so a member call written *before* the binding,
  or outside the lambda that binds the name, was left unlowered and rustc
  reported `E0425`. Each binder now covers only its scope: the rest of its
  block, the lambda's body, the `case` arm, the loop or `if` body. Such a call
  is lowered like any other. Programs with no higher-kinded class are
  unchanged.

- **A `loop { break g }` row of a `do` binds under statement form**
  (Industrial/voltaic#88). The closure form wrote it as
  `loop { … }.and_then(move |_| …)`, but statement form wrote a bare
  `loop { … }` statement, which Rust types as `()`, so rustc rejected it with
  `E0308`. A `loop` row whose `break` carries a value, to it rather than to an
  inner loop, is now a bind like any other row and is written
  `(loop { … })?;`. A `loop` that breaks with no value stays an ordinary
  statement. Programs with no statement-form `do` are unchanged.

- **`scripts/validate-crate-packaging.sh` verifies the current source, not an
  earlier run's build** (Industrial/voltaic#96). Re-run after the code changed
  under a version already packaged on the same machine, it compiled the earlier
  run's crates, because cargo treats a registry version as immutable: 0.4.0 hit
  it as `E0425` for a function that was in the tree. The script now packages into
  a throwaway target directory, fresh per run, and reads the archives from
  there. `docs/RELEASING.md` has the detail; CI was never affected.

- **`voltaic fmt` keeps a `---` comment as written** (Industrial/voltaic#95).
  `---` is a line comment whose text starts with a dash, and the formatter put a
  space after every `--`, so it came back as `-- -` above a class, an instance,
  a `data` declaration, a function or a statement. A comment written with no
  space after `--` is now printed with none, so `---` and `-----` survive
  byte for byte and `-- -` stays `-- -`.
  `crates/voltaic-fmt/tests/fmt/comment_markers.vlt` holds the cases, and a new
  property checks that formatting rewrites no comment line anywhere in the
  corpus.

- **tree-sitter: brackets and braces in a block-level signature**
  (Industrial/voltaic#94). Inside a `class` or `instance` block,
  `f : [u8; 4] -> u8` parsed as an expression statement with no `ERROR` node,
  and `f : Grid<{ N + 1 }> -> u8` was an `ERROR` that swallowed the rest of the
  block. Both now parse as a `signature`: `[ … ]` and `{ … }` are delimited
  groups in a signature, as `( … )` became in #22. Module-scope trees are
  unchanged. `test/corpus/signature_groups.txt` holds the cases.

- **A source map reads back every source path, and skips blank lines**
  (Industrial/voltaic#73). The `.map` format is now version 2: its header escapes
  `\`, a line break and a carriage return in the source path (`\\`, `\n`, `\r`, as
  JSON does), so a path holding a line break no longer writes a map that cannot
  be read, and one ending in `\r` no longer reads back without it. Version 1 maps
  still read, their path taken as written. A blank line between records is now
  skipped instead of shifting every later record's number. The docs now say
  that a map does not store spans. The Lean round-trip proof drops its two path
  preconditions.

- **`Origin::map_col` no longer overflows on a crafted source map**
  (Industrial/voltaic#64). A `.map` record whose source column is near `usize::MAX`
  parsed, and resolving a column on that line then added past the end of `usize`:
  a panic in a debug build, and column 0 in a release build, in a format whose
  columns are 1-based. The sum now saturates. Found by the Lean proof of `map_col`
  in Industrial/voltaic#59; none of the file's tests reached it.

- **A template call is specialised when its arguments fix only the constructor**
  (Industrial/voltaic#61). `both (Some 1) (Some 2)` was `VLT0130`, and so was the
  same call with suffixed literals or inside a `println!` interpolation: Lattice
  gave `Some`, `None`, `Ok` and `Err` no type, so nothing fixed the constructor.
  Under a higher-kinded class they are now typed (unless the file declares a
  constructor of that name), and the specialiser grounds a call on the
  constructor's name alone, so `Ok 5` picks the `Result` copy with its error
  type still open. Programs without a higher-kinded class infer exactly as
  before.

- **The port regenerates crates in dependency order** (Industrial/voltaic#62).
  `seed/GENERATION` listed `voltaic-fuzz`, `voltaic-bench`, `voltaic-mcp` and
  `voltaic-lsp` above `voltaic-emit` and `voltaic-driver`, which they depend on,
  so `VOLTAIC_UPDATE=1 cargo test -p voltaic-cli --test port` checked them
  against the old emit and driver and refused any change that added an AST
  variant. The list is reordered, and a test now checks it against each
  crate's `Cargo.toml`.

- **nextest's configuration is read, and retries the `watch` flake**
  (Industrial/voltaic#62). The root `nextest.toml` was never loaded, because
  nextest reads `.config/nextest.toml`. It is replaced by a
  `.config/nextest.toml` that keeps nextest's defaults and retries
  `voltaic-cli`'s `watch` tests twice, so their load-dependent 20-second
  timeout no longer fails the pre-commit gate. A retried pass is still
  reported as FLAKY.

## [0.4.0] - 2026-12-01

Specialised higher-kinded classes (Industrial/voltaic#22, plan 105, doc 103). A class
can range over a type constructor, code generic over it is specialised away before
emission, and one plain `do` binds through whichever instance the types select. This is
a minor release because it is new surface. Every example and every crate of the compiler
emits byte-identical Rust under 0.4.0 (the seed gate). An unannotated function that calls
a generic one may now be inferred more precisely: see *Fixed*. The new surface is staged: it is exercised by the test corpora and a
bench pair, and no golden example uses it until generation 3 (doc 103 §1).

### Added

- **Higher-kinded classes.** A class whose single parameter is applied in its member
  signatures ranges over a `* -> *` constructor:

  ```
  class Monad m
    pure : a -> m<a>
    bind : m<a> -> (a -> m<b>) -> m<b>

  #[voltaic::lowering(statement)]
  instance Monad (Result e)
    pure a = Ok a
    bind m f = f m?
  ```

  The applied argument fills the constructor's first type argument, so `Result e`
  means `Result<_, e>`. The compiler ships no instances: you write them, and the
  prelude stays closed (doc 86 §7.4).
- **Templates.** A function with a written signature bounded by such a class is
  emitted once per constructor it is used at, as `__vlt_<fn>_<ctor>`, and its callers
  are rewritten to the copy. The class, the instance and the template are erased, and
  their comments move onto the next item that is emitted. A call at `Result<_, String>`
  and one at `Result<_, ParseIntError>` share one copy that is generic over `E`.
- **Plain `do`.** `do` followed by an indented block of `<-` rows binds through the
  instance the types select. The constructor comes from the template, the declared
  return type, an ascription, or the rows themselves. A row with no `<-` that is not
  the last binds and discards its value, under either lowering, so it must itself be
  monadic: a `println!` or other unit-valued row is rejected by rustc in both forms.
  Under statement form a `name = value` row is an ordinary binding; the closure form
  cannot lower one. Outside a template, a constructor with an instance of more
  than one such class is refused rather than resolved by declaration order.
- **`#[voltaic::lowering(statement | closure)]`** picks how an instance's bind is
  written in Rust:
  - `statement` (`bind m f = f m?`) writes `let a = ma?;` rows straight into the
    function body, or a `try` block when the `do` is not the body's tail;
  - `closure` (`bind m f = .method f m`) writes the same `.method(move |x| …)` chain
    `do .method` writes.

  `benchmarks/pairs/specialised_try` asserts identical optimised IR between the
  specialised output and its twin, and the twin is the hand-written equivalent of the
  generic helper the specialiser generates. What it gates is that the class, instance,
  template and `do` add nothing over writing that helper. That the caller's machine code
  is also identical to flat `?` was measured once (47 of 47 lines) and is not gated.
- **Diagnostics.**
  - `VLT0129`: a constructor variable used at the wrong kind, or a copy whose
    generated name or generics would clash.
  - `VLT0130`: no instance, or more than one, could be selected for a `do`, a member
    call or a template.
  - `VLT0131`: an instance whose lowering attribute, `bind` or `pure` has the wrong
    shape.
  - `VLT0132`: specialisation that cannot terminate.
- **tree-sitter:** plain `do`, parenthesised instance targets such as `(Result e)`,
  and the parenthesised groups described under Fixed.

### Changed

- **`VLT0114` is about `do` used as a name.** It now says "`do` is reserved for
  do-notation and cannot stand here", where it used to say `do` "names no construct".
- **`DECLINED.md` lifts higher-kinded abstraction and general monadic comprehension**
  for the admitted fragment. Higher-rank types, kinds beyond `* -> *`, implicit
  cloning and compiler-shipped instances stay declined.

### Fixed

- **A generic function's written signature is now instantiated afresh at every use.**
  Before, its type variables were rigid names shared by every caller. That raised false
  `VLT1004` contradictions when the arguments were untyped, and it hid genuine ones when
  they were typed. This applies to every program, not only to ones with a higher-kinded
  class: an existing program whose unannotated functions call a generic one can be
  inferred differently under 0.4.0, and can gain or lose a `VLT1004` warning.
- **tree-sitter parses a parenthesis in a block-level signature as a signature.**
  `bind : m<a> -> (a -> m<b>) -> m<b>` inside a class used to parse silently as an
  expression with no `ERROR` node.

## [0.3.0] - 2026-11-21

`voltaic fmt` has one layout per construct, and it is the multi-line one.
This is a minor release because it changes the canonical form: every `.vlt`
that passed `voltaic fmt --check` under 0.2.1 and holds a pipeline or a
record now fails it until it is formatted again. The language is unchanged.
Every layout below already parsed.

### Changed

- **Every pipeline is broken, one stage per line**, whatever its width. The
  60-column `PIPELINE_WIDTH` rule is gone, and so is joining a pipeline that
  was written broken but fitted:

  ```
  doubled numbers = numbers
    |> .iter
    |> map (\n -> n * 2)
    |> count
  ```

  A stage is formatted one level in, so a pipeline nested inside a stage
  indents beneath it rather than at the same depth.
- **Every record is one field per line, with trailing commas**, both declared
  (`data`, and a constructor's `{ … }` inside a sum) and built (`P { x = 1 }`).
  `{` stays on the header's line, `}` dedents back to the header, and a
  `deriving` clause stays indented. A comma-first layout is reflowed:

  ```
  export data NarInfoFile {
    export info NarInfo,
    export url String,
  }
    deriving (Debug, Clone, PartialEq)
  ```

  A `...base` spread is last and takes no comma. An empty record stays `{}`.
- Every `.vlt` in the repository is reformatted to the new layout.

### Fixed

- **A guard's `=` body that follows a multi-line condition stays inline.** The
  formatter compared the guard's start with its body's, so a condition broken
  across lines turned an inline body into an indented one on the second pass.
  It now asks whether the body continues the `=`'s line.
- **The tree-sitter grammar reads a line break inside brackets.** The scanner
  had no token for one there and the internal lexer could not skip it, so
  every record written one field per line was an `ERROR` from its first brace.
  A new `_bracket_break` extra covers it, and an inconsistent dedent is still
  an error. A record's last field may now take a trailing comma, too.
- **The tree-sitter grammar reads a `where` after a broken pipeline**, at the
  stages' own depth.

### Known

- A rustc error inside a broken pipeline is reported against the pipeline's
  first line, with the whole pipeline underlined. The source map is per line
  and the chain lowers to one Rust line, so the column that used to land on the
  stage now has nowhere to land. `tests/check/moved_selector.vlt` records it.

## [0.2.1] - 2026-11-21

What a first real downstream user needed: heimdall, a Dioxus and id_effect
application. Every item below was hit while writing real code and has a probe
under `tests/probes/` (`moon run project-template:probes`); all 36 are green.

### Added

- **`voltaic gen`** (doc 86 §8.5): transpile a whole `.vlt` tree to mirrored
  `.rs` + `.rs.map`, or every crate with `--workspace` (`crates/*/vlt` →
  `crates/*/src`, and `crates/*/tests/**/*.vlt` beside themselves).
  - Sidecars are written before builds.
  - Unchanged outputs are not rewritten, so mtimes stay stable.
  - Outputs of deleted sources are swept: only files with a `.rs.map` beside
    them, and a hand-written `.rs` is refused rather than overwritten.
  - `--check` writes nothing and exits 1, listing `stale:` / `missing:` /
    `orphaned:` paths one per line.
  - `--rustfmt` formats each output and re-aligns its map.
  - `compile_dir` no longer rewrites a cache hit.
- **`voltaic cargo-check [cargo args]`** (doc 86 §8.6): runs `cargo check
  --message-format=json` and reports each diagnostic against the `.vlt` through
  the `.rs.map` beside the generated file. A span in a `rust` hatch maps to the
  hatch's line. `--plain` is consumed, everything else is forwarded, and cargo's
  exit code is passed through.
- **Verbatim macro bodies.**
  - `name! { … }`, `name!( … )` and `name![ … ]`, and an indented block under a
    bare `name!`, pass through as Rust token trees with their bracket kind
    kept. `rsx!`, `effect!` (with its `~` binds), `matches!` and `vec!` are
    writable without a hatch.
  - Nothing inside is Voltaic; `//` comments survive.
  - Each body line maps to its own `.vlt` line.
  - An unbalanced body is `VLT0012` at the opener.
- **`async move`** blocks (doc 03 §14.3 and doc 31, both amended): a future that
  owns its captures, for `use_resource(move || async move { … })` and
  `from_async`. `async move` on a non-block is an error naming it.
- **Instances define associated types**: `type Item = T` and `type Pair<T> =
  (T, T)`.
- **Keywords as member and path names**: `.catch`, `.with`, `.union`,
  `Effect::catch`, and so on. A member or path segment that Rust reserves is
  emitted raw (`r#type`).
- **`\() -> e`**, the unit-pattern lambda.
- **Path-headed instances**: `instance std::fmt::Display T`.
- **Struct update** through doc 03 §9.1's spread, `P { x = 1, ...base }`.
- **`(..)`** as the full range in argument position.
- **`where` after a multi-line body.**
- **`voltaic sig --emit`** publishes exported consts and statics, so
  cross-crate resolution sees them.

### Changed

- **Equations name their parameters from the source.** A multi-equation function
  takes, per position, a lower-case binder from any equation (`fn Badge(count:
  u32)` rather than `__vlt_a0`). It falls back to `__vlt_aN` only when that name
  would be ambiguous or would leak into an arm that does not bind it. Required
  class members still use `__vlt_aN`.
- **Attributes and comments on case arms, on later equations and on associated
  members** reach the Rust. They were silently dropped.
  - `#[cfg]` works on imports, items, statements, case arms and methods.
  - On the only equation of a function it is `VLT0103`, because it belongs
    above the signature.
- **An attributed parameterless binding is a function, never a `const`**, so
  `#[component]` and `#[inline]` land on what they are written for.
- **Generated code is quieter under clippy**: plain-identifier format arguments
  are inlined (`"{x}"`), the `();` unit tail is gone, and the error-data glob
  `use` is allowed.

### Fixed

- **Silent miscompiles:**
  - `newtype N = N (export T)` emitted `struct N<EXPORT>(…)`, and a
    parenthesised field type got double parentheses.
  - `caps![…]` in a type was taken for a type variable.
  - A `.name` straight after a closure or `..` argument was attached to the
    argument. It is now `VLT0115`, with the bracketed spelling in its help.
  - A nested macro argument (`assert_eq! \-> env! "X" \-> …`) emitted
    `env!()("X")`.
- **`voltaic fmt` no longer changes meaning:**
  - `f (())` became the zero-argument `f ()`.
  - The parentheses in `((x)?).m ()` were dropped, giving the retired `?.`.
  - The parentheses in `(t.0).0` were dropped. `t.0.0` now also parses, as
    two tuple indices.
  - Its meaning-preservation test now covers the formatter's own fixtures.
- Associated consts in an instance keep `export`, their doc and their attributes.
- Error-data variants keep their `-- |` docs.
- The README's guard example uses `| _ =`.
- A `rust """` hatch after a blank line mapped as synthetic.

### Internal

- The g2 seed is refreshed for the new surface.

## [0.2.0] - 2026-11-14

Generation 2: an inference engine, and the surface contraction it pays for.

Voltaic 1 could not know a type, so every type had to be written. Measured over
the whole compiler, that charter was not a tax on the terseness claim but its
**ceiling** — the line saving was 1.544× and the character saving 1.002×,
because what the surface deleted was punctuation and what it could not delete
was types. `docs/90 - 92 - The Charter Reversal.md` is the argument.

### Added

- **`voltaic-lattice`, the inference engine.** Rank-1 Hindley–Milner over a
  constraint store that keeps provenance, so a failure can name the chain that
  produced it. It infers types, **parameter modes** (`&`, `&mut`, owned) and
  **effect rows** (`io`, `panics`, `suspends`), and writes all of them into the
  generated Rust explicitly. What it computes is what the emitter writes down;
  deciding whether a program is *well-typed* stays rustc's, and there is still
  no borrow checker and no exhaustiveness checker. A program Lattice accepts and
  rustc rejects is a bug in Voltaic, filed as one.
- **Signatures are optional.** `voltaic sig` prints the inferred judgement —
  `doubled : u64 -> u64 @ n owned`, `main : () ! io` — with modes after `@` and
  the effect row after `!`. What decides whether one may be omitted is
  **inferability, not visibility**: an `export`ed definition needs none either,
  and an unsigned `main` compiles. A definition reaching no written type
  anywhere is `VLT0128`.
- **Inherent `instance` members infer too**, receiver mode included:
  `current self = self.value` emits `fn current(&self) -> u32` and
  `bump self = self.value += 1` emits `fn bump(&mut self)`. Doc 63 had held this
  impossible because an inherent instance names no class — true of the
  *resolver*, which looks a signature up, and silent about the *solver*, which
  computes one.
- **Signature sidecars.** 110 committed `.vlt.sig` files, written by
  `voltaic fmt`, read by cross-crate resolution, and gated for currency — a
  stale sidecar answers confidently about a program that no longer exists.
- **The guard ladder reaches value position**, pattern rows may be ladder arms,
  and a binding carries an `else` tail (`Some v = .pop (&mut rest) else break`,
  Rust's let-else stated explicitly).
- **Operator declarations**: `infixl 6 <+> = merge` gives an existing function a
  spelling and a fixity over a closed set of twelve forms, emitting no item.
- **`given <…>`**, the verbatim generic parameter list, for the six binder
  shapes synthesis cannot reach.

### Changed

- **`.` is inverted.** `x.f y` is `f(x, y)` — the receiver **first** — so a
  chain reads left to right and needs none of `|>`, `>>>`, `<<<` or `$`.
  Generation 1 chose receiver-last because it was the only way to make partial
  application and pipelines share a spelling without types; inference removed
  the constraint. A `.` in head position is still receiver-last, so `.len xs`
  remains live. The whole compiler — 8,479 call sites — is written in the new
  form.
- **Derives are computed.** The eight standard derives come from the
  intersection over a declaration's fields, and `deriving (…)` is no longer
  written; `data !Copy Token { kind u64 }` opts out by name. Generation 1 wrote
  the clause on 109 of 128 declarations, every one restating what the fields
  already implied.
- **Fields are `name Type`**, juxtaposed, freeing `:` for ascription. The `:`
  form still parses.
- **Self-hosting crossed to generation 2.** All fourteen crates, one crate per
  reviewable commit, each gated byte-identical before it landed. There is one
  seed blob, `seed/voltaic-g2.wasm`; `voltaic-g1.wasm` is retired, and
  `seed/SEED.md` now *checks* rather than states doc 100's invariant — a blob
  whose `built by` names the generation in its `compiles` is refused.
- An identifier that is a Rust keyword now emits `r#name` rather than invalid
  Rust.
- The book covers the generation-2 surface, and every example in the corpus is
  now cited by a chapter — a gate, because the existing provenance check
  structurally could not see an *absent* citation.

### Removed

- **Six keywords, 58 down to 52**: `otherwise` (now `_`), `until`, `when`, and
  wave 4's first cull. `cond` and `switch` were never keywords despite being
  named as constructs to delete — the wave list had been written from the
  languages being drawn from rather than from Voltaic's lexer.
- **The `errors` declaration**, deleted as a construct and kept as a shape: a
  `data` whose variants carry a trailing string literal is an error type, and it
  goes through the same emitter. It was the only construct in the language that
  emitted more than one Rust item.
- **nixpkgs is no longer a distribution channel.** The submission was declined
  by nixpkgs' maintainers, so `nix/nixpkgs-package.nix`, `docs/NIXPKGS.md` and
  the `nixpkgs` version-bump job in `publish.yml` are all gone, along with the
  `NIXPKGS_PR_TOKEN` secret the job needed — delete that secret if it is still
  set on the repository. **`flake.nix` is unaffected and is the Nix route**:
  `nix profile install github:Industrial/voltaic`, or the flake input shown in
  the book's Install chapter. It builds from the seed, so a clean checkout needs
  no previously installed Voltaic.

## [0.1.1] - 2026-11-13

### Added

- **A visual identity.** `design/` holds two sources — `geometry/pile.json` for
  the mark and `tokens/tokens.json` for the palette — and `design/build.sh`
  emits everything else: seven SVG masters in two optical cuts, a
  `prefers-color-scheme` favicon, `tokens.css` and `tokens.toml`.
  `design/rasterize.sh` renders 31 platform files from those masters — favicon
  and ICO, apple-touch, PWA icons including maskable and monochrome, an iOS
  appiconset with the dark and tinted appearances, a macOS `.icns`, a Windows
  `.ico` with MSIX tiles, and the Linux `hicolor` tree. Output is
  byte-reproducible across runs.
- **A documentation site.** `www/` is an mdBook of 22 chapters deployed to
  GitHub Pages by `.github/workflows/pages.yml`. Every code sample is
  `{{#include}}`d from `examples/`, which CI already compiles and runs against
  a recorded expectation, so a sample cannot drift from the compiler. Ctrl-K
  quick search ranks over mdBook's own index rather than building a second one.
  `llms.txt`, `llms-full.txt`, `sitemap.xml`, JSON-LD and per-page canonical
  links make it legible to crawlers and language models.
- **Editor themes for all five integrations** — VS Code, Zed, Helix, Neovim and
  Vim — generated from the same palette by `design/themes.sh`, plus a `.vlt`
  file icon for VS Code.
- Seventeen gates covering the above, each falsified before being trusted:
  generated assets match their sources, every ICO frame is the size it claims,
  no page scrolls sideways at either of two widths in either theme, and every
  palette pairing clears WCAG AA.

### Changed

- **Two optical cuts replace one scaled drawing.** Five stacked plates above
  32px, three below, because five collapse into a smear at favicon size. Each
  raster frame renders from the cut appropriate to its size rather than being
  downsampled from 1024.
- Three palette values moved for legibility. `ink-faint` was 2.69:1 on the code
  surface and is now 4.56:1; the syntax `string` class moved off `zinc`
  entirely, since zinc is 2.93:1 on white and solving for a readable variant
  landed within one hex of `ink-faint`. Zinc is the mark's second metal and is
  no longer used for text anywhere.

### Fixed

- The MIT switch was incomplete. `README.md` still carried a CC-BY-SA badge and
  licence section, `CONTRIBUTING.md` still told contributors their work was
  CC-BY-SA, and `deny.toml` still allowed `CC-BY-SA-4.0` in the dependency
  list. All three now say MIT. The references under `docs/` are left alone:
  they are plan documents recording what was true when written.

### Known

- `deny.toml` is read by nothing — no gate runs `cargo-deny`, and `:audit` runs
  `cargo audit`, which is the advisory database rather than the licence policy.
  That is why its licence entry survived the switch unnoticed.
- Every page of the book carries two `h1` elements: mdBook's
  `<h1 class="menu-title">` plus the page's own. Not a WCAG failure, and fixing
  it means forking `theme/index.hbs` and carrying it across mdBook versions.
- The book loads its typefaces from Google Fonts rather than self-hosting them.

## [0.1.0] - 2026-11-13

### Added

- A release pipeline. `.github/workflows/publish.yml` runs the gate, packages
  every published crate, writes a CycloneDX SBOM per crate, attests the lot with
  SLSA Build L3 provenance, publishes to crates.io in a derived dependency
  order, re-downloads each crate and checks it against the signed provenance,
  creates the GitHub Release, and then opens the nixpkgs version-bump PR.
  `docs/RELEASING.md` and `docs/NIXPKGS.md` are the prose.
- `scripts/validate-crate-packaging.sh` — derives the publish order by
  topological sort of the workspace manifests, checks the dependency rules, and
  proves each packaged crate contains Rust and compiles from its own archive.
- `crates/voltaic-cli/tests/publish_metadata.rs` — the manifest half of those
  rules, in the ordinary gate, so a broken manifest is reported on the commit
  that caused it rather than at the next release.
- `nix/nixpkgs-package.nix` — the nixpkgs expression, for the one-time
  submission described in `docs/NIXPKGS.md`.
- `.github/actions/setup-voltaic` — the pinned toolchain, wasmtime, tree-sitter,
  moon and the seed bootstrap, in one place instead of once per job.
- `include` keys on the eight published crates, which is what makes them
  publishable at all: `src/` is generated from `vlt/` and is `.gitignore`d, and
  `cargo package` enumerates files from git, so without `include` a published
  crate contains no Rust and uploads cleanly anyway.
- `description`, `repository` and `homepage` metadata; crates.io rejects a
  publish with no description.
- A root `LICENSE` file, which did not exist.

### Changed

- **The licence is now MIT**, replacing `CC-BY-SA-4.0`. CC-BY-SA is a content
  licence: it carries no patent grant and its copyleft scope over linked code is
  untested, which is a poor fit for libraries meant to be depended on.
- Intra-workspace dependencies are declared once in `[workspace.dependencies]`
  and inherited with `<crate>.workspace = true`, so each runtime dependency
  carries a version. `cargo publish` refuses a path dependency without one.
  Dev-dependencies deliberately stay path-only, which is the opposite rule and
  matters for the same reason.
- **The project was renamed from Redox to Voltaic**, including all thirteen
  crates and the `voltaic` binary. Not everything carries the new name yet: the
  `VLT####` diagnostic codes and the `__vlt_` generated-identifier prefix still
  use the old one, because each needs its own build → regenerate → reseed cycle.
  A diagnostic still reads `VLT0101`. The `.vlt` and `.vrs` extensions never
  encoded the old name and are unchanged by design.

### Fixed

- `AGENTS.md` placed `build.rs` under the CLI crate. It is at
  `crates/voltaic-driver/build.rs`, and it is the only tracked hand-written
  Rust left under `crates/`.

### Not published

`voltaic-bench`, `voltaic-fuzz` and `voltaic-seed` are internal; `voltaic-lsp`
and `voltaic-mcp` are binary-only and delivered through nixpkgs and
`flake.nix`. All five carry `publish = false`.

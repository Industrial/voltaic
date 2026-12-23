# 110 — Plan 112: Literate source files

Industrial/voltaic#158. A file named `*.vlt.md` is Markdown whose ```` ```voltaic ```` blocks
are a Voltaic module. The compiler reads the blocks in order, keeps the prose as comments,
and reports every diagnostic against the Markdown file at the Markdown line. The idea is
Haskell's `.lhs`, Jupyter's and Org mode's: a tutorial, a design note or an example that
compiles cannot go stale.

No syntax is added. Prose becomes the doc comments the lexer already knows, `-- |` for
`///` and `-- !` for `//!`, so this lands in generation 2 and the seed is untouched.

## 1. Rulings this plan implements

The owner accepted all ten recommendations of the triage comment on #158 on 2026-12-12.

| # | Ruling | Where it lands |
|---|---|---|
| 1 | A line-preserving translation to an in-memory `.vlt`. Code lines are copied verbatim, prose lines become `-- \|` or `-- !`, fence and blank lines become empty lines | §2 |
| 2 | Prose before the first block is `-- !`; between blocks, `-- \|` on the next block's first item; after the last block, plain `--`; demoted to `--` when the next block does not open with an item that takes a doc comment | §3 |
| 3 | Only ```` ```voltaic ```` and ```` ```vlt ```` fences count, `~~~` too. An `ignore` info string makes a block prose. An unlabelled fence in prose is written as ```` ```text ```` in the comment | §4 |
| 4 | Diagnostics name `foo.vlt.md` at the Markdown line | §2 |
| 5 | The output is `foo.vrs` and its `.vrs.map`. A `.vlt` of the same stem beside it is an error | §5 |
| 6 | `build`, `check`, `watch` and the `gen` / directory walk accept it in PR 1. The LSP is a follow-up ticket | §5, §7 |
| 7 | `voltaic fmt` formats the code blocks in place and leaves the prose alone, as PR 2 | §6 |
| 8 | No tree-sitter change: the Markdown grammar injects Voltaic by the info string. One line in the editor docs says so | §6 |
| 9 | The book's conversion to `.vlt.md` is a follow-up ticket | §7 |
| 10 | This document, a row in doc 89, `examples/literate.vlt.md` with its golden and `.stdout`, a `ui` case, a `CHANGELOG.md` `### Added` entry | §8 |

## 2. The translation

`crates/voltaic-lexer/vlt/literate.vlt.md` holds `translate : &str -> String`. (It was
in `voltaic-driver` until doc 137 §8 moved it down, so that a test in any crate can read a
page; the driver's `literate.vlt` forwards to it.) It splits the
Markdown on `\n` and writes exactly one line for each line it reads, so line *n* of the
translation is line *n* of the Markdown. Inside a counted block a line is copied as it is,
indentation included, so its columns do not move either.

That one property is the whole of the source-map work the ticket expected. The lexer,
parser, Lattice, the emitter and the `.vrs.map` run unchanged over the translation, and every
span they record is already a Markdown line and column. `voltaic_diag` needs no new map
format. A Voltaic diagnostic names `foo.vlt.md:9:3` (`crates/voltaic-cli/tests/ui/literate`),
and a rustc error remapped through the `.vrs.map` names `literate.vlt.md:8:13`
(`a_rustc_error_in_a_literate_file_lands_on_its_markdown_line` in `check.rs`). The snippet a
diagnostic quotes is the translated line, which for a code line is the Markdown line.

`voltaic_text path text` is what the entry points call: it translates a literate file's
contents and returns any other file's unchanged. It takes the text rather than reading the
file, so the read stays at the call site and Lattice still records it as `io` in the
caller's row. A `read_source` that did both was tried first and dropped `io` from
`emit_file`, `built` and `sidecar_text`, because a row does not carry an effect across a
call into another file.

## 3. Which prose becomes which comment

The translation walks the file once and gives each line a role: prose, a counted block's
fence, a counted block's code, or the opening fence of an unlabelled block in prose. A
**run** is a maximal stretch of prose lines. Its marker is decided by where it sits:

- **before the first counted block**, `-- !`, so it is the module's documentation;
- **after the last counted block**, plain `--`, because a `///` with no item after it is a
  rustc error;
- **between blocks**, `-- |` when the next block's first non-blank line is an item that
  takes a doc comment, and plain `--` otherwise.

An item takes no doc comment when its line is indented, starts a comment, is an inner
attribute (`@!`), or opens with `import` or `test`. `import` lowers to `use`, which rustc's
`unused_doc_comments` flags; a `test` is gathered into the generated test module, away from
where the prose sat.

Blank lines inside a run are copied as an empty doc line, so the prose stays readable
Markdown in rustdoc. The blank lines at either end of a run become empty lines rather than
doc lines.

**A `-- |` run is written flush against its item** (doc 137 §2.5). The blank lines that end
the run, and the fence line after them, are written *above* the run instead of below it,
so its last line is the line before the block's first. The line count is unchanged and no
code line moves; only the prose lines sit lower than they do in the Markdown. Left where
they were, the fence line is an empty line between a `///` and its item, which is
clippy's `empty_line_after_doc_comments`, and under `-D warnings` no crate written this way
would lint. A plain-comment line that starts with `|` or `!` is written `--  |`, with two
spaces, because `-- |` is the doc-comment marker and a Markdown table after the last block
would otherwise become a dangling `///`.

`crates/voltaic-driver/tests/literate/` holds one Markdown file per rule with the exact
`.vlt` it translates to, as `<case>.translated`. It is not named `.vlt`, because
`vlt-fmt.sh` holds every tracked `.vlt` to the formatter and the expectation is what the
translation writes.

## 4. Which fences count

A fence is three or more backticks or tildes, indented by at most three spaces. A block
counts when the first word of its info string is `voltaic` or `vlt` and no word is
`ignore`; commas separate words as well as spaces, so ```` ```vlt,ignore ```` is ignored as
rustdoc's ```` ```rust,ignore ```` is. A counted block ends at a fence of the same character
at least as long as the one that opened it, or at the end of the file.

Every other block is prose, its fences and contents included: a ```` ```rust ```` sample, a
```` ```voltaic ignore ```` snippet that does not compile, a ```` ````markdown ```` block
quoting a ```` ```voltaic ```` fence. An unlabelled opening fence in prose is written
```` ```text ```` in the comment, because rustdoc treats an unlabelled block in `///` as a
Rust doctest. The `.md` itself is never rewritten.

## 5. Entry points

| Entry point | Change |
|---|---|
| `voltaic build` | `default_output` drops both suffixes, `tour.vlt.md` → `tour.vrs`; `twin_clash` refuses the build when a `tour.vlt` sits beside it and the output is the default one |
| `voltaic check` | reads through `voltaic_text`; the scratch `.vrs` is remapped to the Markdown |
| `voltaic watch` | `is_relevant` and `sources` accept `*.vlt.md` |
| `compile_dir` | `vlt_in` lists `*.vlt.md`; the output is `<stem>.rs`; `clash` refuses a pair |
| `compile_tree` / `voltaic gen` | `vlt_tree` gathers `*.vlt.md`; `replace_suffix` names `tour.rs`; `orphans` keeps a `tour.rs` whose source is `tour.vlt.md`; `orphan_sidecars` sweeps `tour.vlt.md.sig` |
| `voltaic sig` | `built` reads through `voltaic_text`, so a literate file's sidecar is `tour.vlt.md.sig` |

A collision is reported once, from the literate side, by `literate::clash`: the `.vlt` was
there first, and the message names both files. `voltaic build` with `-o` does not collide,
since nothing else would write that path.

The test harnesses learned the suffix through three helpers in `tests/support.rs`:
`is_source`, `beside` (`tour.vlt.md` keeps its expectation in `tour.stdout` and its golden
in `tests/golden/tour.vrs`) and `has_source`.

## 6. `voltaic fmt` and editors

`voltaic fmt tour.vlt.md` (PR 2) formats each counted block in place and leaves every other
line byte-identical: prose, fences, ```` ```voltaic ignore ```` snippets and other languages'
blocks. `voltaic_driver::code_blocks` names each block's code lines from the same roles the
translation uses, and `format_literate` in `fmt_command.vlt` formats each one on its own with
the canonical formatter and splices the result back. A block is a run of top-level items, so
it parses alone; one that does not is left as it was, after the whole page has been parsed
once through the translation so that a syntax error is still reported at its Markdown line.
`fmt --check` compares the page as a whole.

Blocks are formatted independently, so `import` merging and blank-line rules act within a
block and never across the prose between two. A block's own leading or trailing blank lines
are formatted away, which is the one way the line count of a page can change under `fmt`.

`vlt-fmt.sh` gathers `*.vlt` only. The literate examples are held to the formatter by
`every_literate_example_is_formatted` in `crates/voltaic-cli/tests/fmt_literate.rs`, beside
the corpus there: `messy.vlt.md` and the exact page `fmt` makes of it, a check that every line
outside a block is unchanged, and a check that the result is a fixed point.

Editors (ruling 8): `editors/README.md` says that a Markdown grammar highlights a
```` ```voltaic ```` block by injecting by its info string, and `tree-sitter-voltaic` is
unchanged.

## 7. Not done here

- **The LSP** (ruling 6). A Markdown buffer needs its own document-sync story; the follow-up
  is Industrial/voltaic#489.
- **The book** (ruling 9). Many of `www/src`'s 60 snippets are fragments that would not
  compile as one module per page. Converting `www/src/language/*.md` page by page, with
  `ignore` on the fragments and a CI job over them, is Industrial/voltaic#490.
- **Highlighting** (ruling 8). `tree-sitter-voltaic/queries/injections.scm` stays empty on
  purpose; a Markdown grammar injects Voltaic into a ```` ```voltaic ```` block by its info
  string.

## 8. Gates

- `cargo nextest run -p voltaic-driver --test literate`: every rule's translation, the line
  count kept, every code line copied as it is.
- `--test examples`, `--test run`, `--test ui`: `examples/literate.vlt.md` against
  `tests/golden/literate.vrs` and `examples/literate.stdout`; `tests/ui/literate.vlt.md`
  against its `.stderr`.
- `--test check`: the remapped rustc error at `literate.vlt.md:8:13`.
- The inline tests of `literate.vlt`, `build_command.vlt`, `watch_command.vlt` and
  `compile_dir.vlt`.
- `--test fmt_literate`: the formatted page, the prose untouched, a fixed point, and every
  literate example formatted.

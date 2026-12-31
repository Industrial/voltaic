# The lexer

`voltaic-lexer` turns Voltaic source text into tokens. It is an off-side-rule lexer: besides
the ordinary tokens it emits `Indent`, `Dedent` and `Newline` from the indentation, so the
parser never measures columns. Every token carries its byte span, whether whitespace came
before it, and the comments, attributes and blank lines above it as trivia, because
comments reach the generated Rust. [`lex`](lex.vlt.md) drives the scan, with
[`cursor`](cursor.vlt.md) underneath it and the scanners for single constructs in
[`scan`](scan.vlt.md) and [`scan_rust`](scan_rust.vlt.md). [`token`](token.vlt.md),
[`trivia`](trivia.vlt.md) and [`keyword`](keyword.vlt.md) are the data it produces,
[`literate`](literate.vlt.md) turns a `.vlt.md` page into the text the lexer reads,
[`edition`](edition.vlt.md) names the editions of the surface, and
[`generation`](generation.vlt.md) names the seed generations. This file declares the
modules and re-exports the public surface.
[Doc 07](<../../../docs/07 - 02 - Lexical Surface.md>) is the lexical design and
[doc 68](<../../../docs/68 - 74 - The Lexer in Voltaic.md>) the port of this crate.

```voltaic
module cursor
module edition
module generation
module keyword
module layout
module lex
module literate
module scan
module scan_rust
module token
module trivia

pub import edition.{DEFAULT_EDITION, EDITIONS, Edition, NEWEST_EDITION, TEST_EDITION_VARIABLE}
pub import generation.{ACCEPTS, GENERATIONS, is_generation}
pub import keyword.{BOOLEAN_WORDS, CONTEXTUAL_WORDS, Keyword}
pub import lex.{LexError, lex}
pub import literate.{clash, code_blocks, is_literate, is_sidecar, is_voltaic, literate_twin, replace_suffix, sidecar_stem, source_stem, translate, voltaic_text}
pub import scan.ASSIGNABLE_OPERATORS
pub import scan_rust.{attribute_spelling, verbatim_triple}
pub import token.{StrPart, Token, TokenKind}
pub import trivia.{Trivia, TriviaKind}
pub import voltaic_diag.Span
```

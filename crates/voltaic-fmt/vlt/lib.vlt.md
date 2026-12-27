# The formatter

`voltaic-fmt` prints a parsed program back as canonical Voltaic, the text `voltaic fmt`
writes. It is a printer over the syntax tree, one file per layer: [`format`](format.vlt.md)
is the entry point and the import merging, [`instance_text`](instance_text.vlt.md) lays
out a run of items, [`item_text`](item_text.vlt.md) prints declarations and equations,
[`stmt_text`](stmt_text.vlt.md) statements, blocks and ladders,
[`expr_text`](expr_text.vlt.md) expressions, [`pattern_text`](pattern_text.vlt.md)
patterns and [`type_text`](type_text.vlt.md) type text. Each printer takes the indentation
and the original source, which it reads for the spellings the tree keeps only as spans.
Comments are carried as trivia and printed where they were.
[Doc 33](<../../../docs/33 - 34 - Formatter.md>) is the design and
[doc 63](<../../../docs/63 - 69 - The Formatter in Voltaic.md>) the port of this crate.

```voltaic
@!voltaic::propagate

module expr_text
module format
module item_text
module instance_text
module pattern_text
module stmt_text
module type_text

pub import expr_text::expr_text
pub import format.{Render, format, format_items, format_keeping_ladders}
pub import item_text::item_text
pub import pattern_text::pattern_text
pub import stmt_text::stmt_text
```

# The parser

`voltaic-parser` turns the lexer's tokens into a [`Program`](../../voltaic-ast/vlt/item.vlt.md).
It is a hand-written recursive descent parser over one `Parser` value
([`parser`](parser.vlt.md)), with the rules for each part of the grammar in their own files
as functions over `&mut Parser`: items ([`item`](item.vlt.md), [`datatype`](datatype.vlt.md),
[`type_class`](type_class.vlt.md), [`class_block`](class_block.vlt.md),
[`unit`](unit.vlt.md)), signatures and types ([`signature`](signature.vlt.md)), statements
and blocks ([`block`](block.vlt.md), [`match_rows`](match_rows.vlt.md),
[`where_clause`](where_clause.vlt.md)), expressions ([`expr`](expr.vlt.md),
[`operand`](operand.vlt.md)) and patterns ([`pattern`](pattern.vlt.md)).
[`support`](support.vlt.md) holds the error types and the entry points that lex first, and
[`edition`](edition.vlt.md) reads a file's edition and registers every difference between
editions.
[Doc 08](<../../../docs/08 - 03 - Parser Core.md>) is the design and
[doc 76](<../../../docs/76 - 82 - The Parser in Voltaic.md>) the port of this crate.

```voltaic
module block
module datatype
module edition
module class_block
module expr
module int_range
module item
module juxtapose
module label
module operand
module match_rows
module parser
module pattern
module signature
module support
module token
module type_class
module typestate
module unit
module where_clause

pub import edition.{edition_differences, edition_named, file_edition, parse_in, parse_in_seeded, test_edition_allowed}
pub import juxtapose.juxtaposed
pub import support.{MAX_NESTING, ParseError, ParseFailure, contextual_keywords, parse, parse_seeded, parse_source, parse_source_accepting_self, parse_source_legacy}
pub import type_class.{as_method, sign_member}
```

# Editions in the parser

This page is where an edition is read and where every difference between editions is
registered. [The lexer's edition page](../../voltaic-lexer/vlt/edition.vlt.md) names the
editions and holds each one's keyword table; this one holds the parser branches and the
lowerings an edition guards, and `every_edition_difference_is_registered` refuses a named
edition anywhere else, so the cost of reading every edition stays the length of these two
pages. [Doc 143 §3.3](<../../../docs/143 - The Workspace and the Freeze.md>)
is the design.

`edition_named` reads an edition's name. `test` is read only when `VOLTAIC_TEST_EDITION=1`
is set, so no user can write it; an unknown name is `VLT0152`, whose message says which
editions this voltaic reads.

```voltaic
import voltaic_ast.Program
import voltaic_diag.{Code, Span}
import voltaic_lexer.{DEFAULT_EDITION, EDITIONS, Edition, StrPart, TEST_EDITION_VARIABLE, Token, TokenKind}

import crate.{ParseError, ParseFailure}

pub test_edition_allowed : bool
test_edition_allowed = (std.env.var TEST_EDITION_VARIABLE).is_ok_and (v -> v == "1")

pub edition_named : &str -> Span -> Result Edition ParseError
edition_named name span =
  named = Edition.from_name name
  | named == Some Edition.Test and not test_edition_allowed! = Err $ ParseError.with_help Code.EditionUnknown "edition `test` exists only for the compiler's own tests" (format "set {TEST_EDITION_VARIABLE}=1 to read it; this voltaic reads {readable!}") span
  | named is Some edition                                    = Ok edition
  | is_release_name name                                     = Err $ ParseError.with_help Code.EditionUnknown (format "this voltaic does not read edition `{name}`; it reads {readable!}") "an edition is named after the voltaic release that introduced it: upgrade voltaic to one that reads it, or state an edition this one reads" span
  | _                                                        = Err $ ParseError.with_help Code.EditionUnknown (format "`{name}` is not an edition; this voltaic reads {readable!}") "an edition is named after the voltaic release that introduced it, such as `4.0`, written `@!voltaic.edition \"4.0\"` before the first item" span

readable : String
readable =
  names : Vec (&str) = ((EDITIONS.iter!.filter (e -> e.is_shipped!)).map (e -> e.name!)).collect!
  names.join ", "

is_release_name : &str -> bool
is_release_name name = (name.split_once '.').is_some_and (parts -> not parts.0.is_empty! and not parts.1.is_empty! and parts.0.chars!.all (c -> c.is_ascii_digit!) and parts.1.chars!.all (c -> c.is_ascii_digit!))
```

`file_edition` finds the file's marker. It must stand before the first item, which is where
the lexer leaves it, on the first token that is not layout; a marker anywhere else, a second
marker, or one that names no edition is `VLT0152`. With no marker the file takes `fallback`,
the crate's default or `4.0`.

```voltaic
pub file_edition : &[Token] -> Edition -> Result Edition (Vec ParseError)
file_edition toks fallback =
  found : Option Edition = None
  refusals : Vec ParseError = Vec.new!
  first = toks.iter!.position (t -> not (t.kind is TokenKind.Newline or TokenKind.Indent or TokenKind.Dedent))
  index : usize = 0
  loop
    Some token = toks.get index else break
    marks = token.leading.iter!.filter (t -> t.is_edition!)
    loop
      Some mark = marks.next! else break
      name = mark.edition_named!.unwrap_or ""
      | Some index != first = refusals.push $ ParseError.with_help Code.EditionUnknown "the edition is stated after the first item" "write `@!voltaic.edition \"…\"` before the first item, where it governs the whole file" mark.span
      | found.is_some!      = refusals.push $ ParseError.with_help Code.EditionUnknown "the edition is stated twice" "a file states its edition once, before the first item" mark.span
      | name.is_empty!      = refusals.push $ ParseError.with_help Code.EditionUnknown "the edition marker names no edition" "write the edition as a string, `@!voltaic.edition \"4.0\"`" mark.span
      | _                   =
        read = ~edition_named name mark.span
        | read is Ok edition =
          found = Some edition
        | read is Err error  = refusals.push error
    index += 1
  | not refusals.is_empty! = Err refusals
  | _                      = Ok $ found.unwrap_or fallback
```

`edition_differences` is every parser branch an edition guards, and the only place one may
be written. There is one today: the test edition reserves `probe`, which `4.0` allows as a
name, so a `probe` anywhere in a file of that edition, string holes included, is the
reserved-word diagnostic `VLT0114`.

```voltaic
pub edition_differences : &[Token] -> Edition -> Vec ParseError
edition_differences toks edition =
  found : Vec ParseError = Vec.new!
  | edition == DEFAULT_EDITION = found
  | _                          =
    it = toks.iter!
    loop
      Some token = it.next! else break
      | &token.kind is TokenKind.Ident text and edition.reserved!.contains (&text.as_str!) = found.push $ ParseError.with_help Code.ReservedWord (format "`{text}` is reserved in edition `{edition.name!}`") (format "rename it: edition `{DEFAULT_EDITION.name!}` allows `{text}` as a name, and edition `{edition.name!}` reserves it") token.span
      | &token.kind is TokenKind.Str { parts, .. }                                         =
        holes = parts.iter!
        loop
          Some part = holes.next! else break
          | part is StrPart.Interp { tokens, .. } = found.extend (edition_differences tokens edition)
      | _                                                                                  = ()
    found
```

`parse_in` lexes and parses a source in the edition its marker states, or else `fallback`.
`parse_source` is `parse_in` with `4.0` as the fallback, so a file with no marker parses
exactly as it did before editions existed. `parse_in_seeded` also knows the units the file
imports.

```voltaic
pub parse_in : &str -> Edition -> Result Program ParseFailure
parse_in src fallback = ~parse_in_seeded src fallback $ &[]

pub parse_in_seeded : &str -> Edition -> &[(String, voltaic_ast.Dimension)] -> Result Program ParseFailure
parse_in_seeded src fallback seeds =
  toks    = (voltaic_lexer.lex src).map_err ParseFailure.Lex
  edition = (file_edition (&toks) fallback).map_err ParseFailure.Parse
  refused = edition_differences (&toks) edition
  program = (crate.support.parse_seeded (&toks) src.len! seeds).map_err (failed -> ParseFailure.Parse (refused.iter!.cloned!.chain failed).collect!)
  | not refused.is_empty! = Err $ ParseFailure.Parse refused
  | _                     = Ok program
```

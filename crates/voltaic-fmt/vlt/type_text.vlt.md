# Type text

Types are kept as text, so printing one means respacing it. `type_words` writes a type
with juxtaposed application. `type_text` prints a type from the words of the source when
they agree with the tree's text, `field_type` does the same for a field and parenthesises
an application, and a type with a unit of measure keeps its written form. `type_text`, and
`written_type`, which prints an alias or an ascription from the tree's text, keep a function
type written in the arrow spelling, `dyn (() -> v)`, as a signature does, where the tree holds Rust's
`dyn Fn() -> v` ([#525](<../../../docs/141 - Names, Records and Declarations.md#61-the-40-spelling>)):
`arrow_spelled` is a type written with an arrow and no Rust function type whose words are
the tree's but for the `Fn` or `fn` the arrow lowers to. `tree_text` is the tree's text
of a type with `.` back in its paths when the source wrote them dotted, so a type printed
from the tree is not respelled with `::` (#777).

```voltaic
import voltaic_ast.TypeExpr
import voltaic_lexer.TokenKind

import crate.format.dotted_type

pub(crate) type_words : &str -> String
type_words text = type_spacing $ &voltaic_parser.juxtaposed text

pub(crate) tree_text : &TypeExpr -> String
tree_text ty = dotted_type (&ty.text) ty.span

pub(crate) field_type : &TypeExpr -> &str -> String
field_type ty source =
  raw   = type_spacing $ &raw_words ty source
  shown = type_words $ raw
  | shown != raw = format "({shown})"
  | _            = raw

raw_words : &TypeExpr -> &str -> String
raw_words ty source =
  n = source.len!
  words : Vec (&str) = source[n.min ty.span.0..n.min ty.span.1].split_whitespace!.collect!
  | words.is_empty! = ty.text.clone!
  | _               = words.join " "

pub(crate) type_text : &TypeExpr -> &str -> String
type_text ty source =
  as_written = raw_words ty source
  | measured $ as_written                                                   = type_spacing $ as_written
  | same_words as_written (&ty.text) or arrow_spelled as_written (&ty.text) = type_words $ as_written
  | _                                                                       = type_words $ &tree_text ty

pub(crate) written_type : &TypeExpr -> &str -> String
written_type ty source =
  as_written = raw_words ty source
  | measured $ as_written               = type_spacing $ as_written
  | arrow_spelled as_written $ &ty.text = type_words $ as_written
  | _                                   = type_words $ &tree_text ty

arrow_spelled : &str -> &str -> bool
arrow_spelled written text =
  rust_form = ["fn(", "Fn(", "FnMut(", "FnOnce("].iter!.any (w -> written.contains w)
  written.contains "->" and not rust_form and unnamed_words written == unnamed_words text

unnamed_words : &str -> String
unnamed_words s = ((s.split ((c : char) -> not (c.is_alphanumeric! or c == '_' or c == '&' or c == '\''))).filter (w -> not w.is_empty! and *w != "Fn" and *w != "fn")).collect!

measured : &str -> bool
measured text = 'done
  | (voltaic_lexer.lex text).map (lexed -> voltaic_parser.contextual_keywords $ &lexed) is Ok tokens =
    numeric = false
    it = (&tokens).into_iter!
    loop
      Some token = it.next! else break
      | &token.kind is TokenKind.Ident _ and numeric and token.ws_before =
        break 'done true
      numeric =
        | &token.kind is TokenKind.Ident word = voltaic_ast.primitive_type word and word != "bool" and word != "char" and word != "str"
        | _                                   = false
    false
  | _                                                                                                = false
```

`signature_types` and `signature_spacing` space a signature's arrows, and `type_spacing`
and `token_spacing` the tokens of a type, one space between words and none inside
brackets. `same_words` checks that respacing changed no word.

```voltaic
pub(crate) signature_types : &str -> String
signature_types line =
  | line.find " : " is Some at =
    head = &line[0..at + 3]
    | line[at + 3..line.len!].starts_with "given" = line.to_string!
    | _                                           = format "{head}{(type_words (&line[at + 3..line.len!]))}"
  | _                          = line.to_string!

pub(crate) signature_spacing : &str -> String
signature_spacing line = token_spacing line false

pub(crate) type_spacing : &str -> String
type_spacing text = token_spacing text true

token_spacing : &str -> bool -> String
token_spacing line named_already =
  | (voltaic_lexer.lex line).map (lexed -> voltaic_parser.contextual_keywords $ &lexed) is Ok tokens =
    out    = String.new!
    spaced = false
    comma  = false
    named  = named_already
    end    = 0
    it = (&tokens).into_iter!
    loop
      Some token = it.next! else break
      | &token.kind is TokenKind.Newline or TokenKind.Indent or TokenKind.Dedent or TokenKind.Eof = ()
      | _                                                                                         =
        pivot =
          | &token.kind is TokenKind.Colon                       = not named
          | &token.kind is TokenKind.Arrow or TokenKind.FatArrow = true
          | _                                                    = false
        | token.kind == TokenKind.Colon =
          named = true

        tight =
          | &token.kind is TokenKind.Comma                        = true
          | &token.kind is TokenKind.RParen or TokenKind.RBracket = comma
          | _                                                     = false
        | not out.is_empty! and not tight and (token.ws_before or pivot or spaced) = out.push ' '
        out.push_str (&line[token.span.0..token.span.1])
        comma  = token.kind == TokenKind.Comma
        spaced = pivot or comma
        end    = token.span.1
    rest = line[end..line.len!].trim!
    | not rest.is_empty! =
      out.push_str "  "
      out.push_str rest
    out
  | _                                                                                                = line.to_string!

same_words : &str -> &str -> bool
same_words a b = word_chars a == word_chars b

word_chars : &str -> String
word_chars s = (s.chars!.filter (c -> c.is_alphanumeric! or *c == '_' or *c == '&' or *c == '\'')).collect!
```

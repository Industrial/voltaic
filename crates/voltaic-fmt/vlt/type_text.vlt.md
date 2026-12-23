# Type text

Types are kept as text, so printing one means respacing it. `type_words` writes a type
with juxtaposed application. `type_text` prints a type from the words of the source when
they agree with the tree's text, `field_type` does the same for a field and parenthesises
an application, and a type with a unit of measure keeps its written form.

```voltaic
import voltaic_ast::TypeExpr
import voltaic_lexer::TokenKind

pub(crate) type_words : &str -> String
type_words text = type_spacing $ &voltaic_parser::juxtaposed text

pub(crate) field_type : &TypeExpr -> &str -> String
field_type ty source =
  raw   = type_spacing $ &raw_words ty source
  shown = type_words $ &raw
  | shown != raw = format! \-> "({shown})"
  | _            = raw

raw_words : &TypeExpr -> &str -> String
raw_words ty source =
  n = source.len ()
  words : Vec (&str) = source[n.min ty.span.0..n.min ty.span.1].split_whitespace ().collect ()
  | words.is_empty () =
    return ty.text.clone ()
  words.join " "

pub(crate) type_text : &TypeExpr -> &str -> String
type_text ty source =
  as_written = raw_words ty source
  | measured $ &as_written =
    return type_spacing $ &as_written

  | same_words (&as_written) $ &ty.text =
    return type_words $ &as_written
  type_words $ &ty.text

pub(crate) written_type : &TypeExpr -> &str -> String
written_type ty source =
  as_written = raw_words ty source
  | measured $ &as_written = type_spacing $ &as_written
  | _                      = type_words $ &ty.text

measured : &str -> bool
measured text =
  Ok tokens = voltaic_lexer::lex text else return false
  mut numeric = false
  mut it = (&tokens).into_iter ()
  loop
    Some token = it.next () else break
    | &token.kind is TokenKind::Ident _ && numeric && token.ws_before =
      return true
    numeric :=
      | &token.kind is TokenKind::Ident word = voltaic_ast::primitive_type word && word != "bool" && word != "char" && word != "str"
      | _                                    = false
  false
```

`signature_types` and `signature_spacing` space a signature's arrows, and `type_spacing`
and `token_spacing` the tokens of a type, one space between words and none inside
brackets. `same_words` checks that respacing changed no word.

```voltaic
pub(crate) signature_types : &str -> String
signature_types line =
  Some at = line.find " : " else return line.to_string ()
  head = &line[0..at + 3]
  | line[at + 3..line.len ()].starts_with "given" =
    return line.to_string ()
  format! \-> "{head}{(type_words (&line[at + 3..line.len ()]))}"

pub(crate) signature_spacing : &str -> String
signature_spacing line = token_spacing line false

pub(crate) type_spacing : &str -> String
type_spacing text = token_spacing text true

token_spacing : &str -> bool -> String
token_spacing line named_already =
  Ok tokens = voltaic_lexer::lex line else return line.to_string ()
  mut out    = String::new ()
  mut spaced = false
  mut comma  = false
  mut named  = named_already
  mut end    = 0
  mut it = (&tokens).into_iter ()
  loop
    Some token = it.next () else break
    | &token.kind is TokenKind::Newline or TokenKind::Indent or TokenKind::Dedent or TokenKind::Eof =
      continue
    | _                                                                                             = ()
    pivot =
      | &token.kind is TokenKind::Colon                        = !named
      | &token.kind is TokenKind::Arrow or TokenKind::FatArrow = true
      | _                                                      = false
    | token.kind == TokenKind::Colon =
      named := true

    tight =
      | &token.kind is TokenKind::Comma                         = true
      | &token.kind is TokenKind::RParen or TokenKind::RBracket = comma
      | _                                                       = false
    | !out.is_empty () && !tight && (token.ws_before || pivot || spaced) = out.push ' '
    out.push_str (&line[token.span.0..token.span.1])
    comma := token.kind == TokenKind::Comma
    spaced := pivot || comma
    end := token.span.1
  rest = line[end..line.len ()].trim ()
  | !rest.is_empty () =
    out.push_str "  "
    out.push_str rest
  out

same_words : &str -> &str -> bool
same_words a b = word_chars a == word_chars b

word_chars : &str -> String
word_chars s = (s.chars ().filter (\c -> c.is_alphanumeric () || *c == '_' || *c == '&' || *c == '\'')).collect ()
```

# Indented bodies

Two helpers for text that sits inside an indented block rather than in the token stream.

`dedent_block` removes the indentation every non-blank line shares, keeping relative
indentation and turning blank lines into empty ones. It is used for `rust` blocks, macro
bodies and triple-quoted strings.

```voltaic
@!voltaic::propagate

import crate::{LexError, Token, TokenKind}

pub(crate) dedent_block : &str -> String
dedent_block body =
  lines : Vec (&str) = body.lines ().collect ()

  common = ((lines.iter ().filter (\l -> !l.trim ().is_empty ())).map (\l -> l.len () - (l.trim_start_matches ' ').len ())).min ().unwrap_or 0

  mut out = String::new ()
  mut it = lines.iter ().enumerate ()
  loop
    Some pair = it.next () else break
    i    = pair.0
    line = pair.1
    | i > 0 = out.push '\n'

    | line.trim ().is_empty () =
      continue
    cut = common.min (line.len ())
    end = line.len ()
    out.push_str ((line.get (cut..end)).unwrap_or "")
  out

test "strips the common prefix and keeps relative indentation"
  body = "    indented\n      relative\n    back"
  assert_eq! \-> dedent_block body \-> "indented\n  relative\nback"

test "a blank line does not force the prefix to zero"
  body = "    one\n\n    two"
  assert_eq! \-> dedent_block body \-> "one\n\ntwo"

test "leaves an unindented body alone"
  assert_eq! \-> dedent_block "a\nb" \-> "a\nb"

test "handles an empty body"
  assert_eq! \-> dedent_block "" \-> ""

test "strips trailing spaces from a whitespace only line"
  assert_eq! \-> dedent_block "  a\n    \n  b" \-> "a\n\nb"
```

`lex_fragment` lexes a piece of a larger file, the expression inside a string's `{…}`,
and shifts every span by `base` so it points into the whole file. The structural tokens and
the end-of-file token are dropped, since a fragment is one expression and not a body.

```voltaic
pub(crate) lex_fragment : &str -> usize -> Result (Vec Token) LexError
lex_fragment src base =
  mut toks = (Lexer::new src).run ().map_err (\e -> e.offset_by base)
  toks.retain (\t -> !t.kind.is_structural () && t.kind != TokenKind::Eof)
  mut it = toks.iter_mut ()
  loop
    Some t = it.next () else break
    t.span := (t.span.0 + base, t.span.1 + base)
    mut it1 = t.leading.iter_mut ()
    loop
      Some trivium = it1.next () else break
      trivium.span := (trivium.span.0 + base, trivium.span.1 + base)
  Ok toks
```

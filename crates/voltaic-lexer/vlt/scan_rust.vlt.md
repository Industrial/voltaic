# Strings, Rust text and attributes

This file holds the scanners for text whose inside is not Voltaic tokens: string literals
with their interpolations, the Rust inside a macro argument, and the body of an attribute.

The `skip_rust_*` helpers move past a Rust string, a character or lifetime, a nested block
comment and a word, so [`scan_token_tree`](scan.vlt.md) can find a macro argument's closing
bracket without misreading a bracket inside a string.

```voltaic
@!voltaic::propagate

import crate::layout::{dedent_block, lex_fragment}
import crate::scan::{is_ident_continue, is_ident_start, scan_escape}
import crate::{LexError, TokenKind}

pub(crate) skip_rust_string : &mut Cursor<'_> -> usize -> Result () LexError
skip_rust_string cur start =
  loop
    | cur.bump () is Some '\\' =
      cur.bump ()
      ()
    | cur.bump () is Some '"'  =
      return Ok ()
    | cur.bump () is Some _    = ()
    | cur.bump () is None      =
      return Err (LexError {
        code = Code::UnterminatedString,
        help = None,
        message = "unterminated string in a macro body".to_string (),
        span = (start, start + 1),
      })

pub(crate) skip_rust_quote : &mut Cursor<'_> -> ()
skip_rust_quote cur =
  | cur.peek () == Some '\\' =
    cur.bump ()
    cur.bump ()
    cur.eat_while (\c -> c != '\'' && c != '\n')
    cur.eat "'"
    return ()

  | cur.peek_at 1 == Some '\'' =
    cur.bump ()
    cur.bump ()
  ()

pub(crate) skip_rust_block_comment : &mut Cursor<'_> -> usize -> Result () LexError
skip_rust_block_comment cur start =
  cur.bump ()
  mut depth : i32 = 1
  loop
    | !(depth > 0) =
      break

    | cur.eat "/*" =
      depth += 1
      continue

    | cur.eat "*/" =
      depth -= 1
      continue

    | cur.bump ().is_none () =
      return Err (LexError {
        code = Code::UnterminatedFence,
        help = Some $ "close it with `*/`".to_string (),
        message = "unterminated `/* */` comment in a macro body".to_string (),
        span = (start, start + 2),
      })
  Ok ()

pub(crate) skip_rust_word : &mut Cursor<'_> -> usize -> Result () LexError
skip_rust_word cur start =
  cur.eat_while is_ident_continue
  word   = cur.slice (start, cur.pos ())
  raw    = word == "r" || word == "br" || word == "cr"
  quoted = word == "b" || word == "c"
  | quoted && cur.eat "\"" =
    return ~skip_rust_string cur start

  | word == "b" && cur.eat "'" =
    skip_rust_quote cur
    return Ok ()

  | !raw =
    return Ok ()
  mut hashes : usize = 0
  loop
    | !(cur.peek_at hashes == Some '#') =
      break
    hashes += 1
  | cur.peek_at hashes != Some '"' =
    return Ok ()
  mut it = (0..=hashes).into_iter ()
  loop
    Some _step = it.next () else break
    cur.bump ()
  pad     = "#".repeat hashes
  closing = format! \-> "\"{pad}"
  loop
    | !!cur.eat (&closing) =
      break

    | cur.bump ().is_none () =
      return Err (LexError {
        code = Code::UnterminatedRawString,
        help = None,
        message = format! \-> "unterminated raw string in a macro body; expected closing `{closing}`",
        span = (start, start + 1),
      })
  Ok ()
```

`scan_string` reads a string literal, `"…"` or the triple-quoted `"""…"""`, and splits it
into parts.

```voltaic
pub(crate) scan_string : &mut Cursor -> Result TokenKind LexError
scan_string cur =
  start = cur.pos ()

  triple = cur.starts_with "\"\"\""
  delim =
    | triple = "\"\"\""
    | _      = "\""
  cur.eat delim

  body_start = cur.pos ()
  loop
    | cur.is_eof () =
      return Err (LexError {
        code = Code::UnterminatedString,
        help = None,
        message = format! \-> "unterminated string literal; expected closing {delim}",
        span = (start, cur.pos ()),
      })

    | cur.starts_with delim =
      break

    | cur.starts_with "{{{{" || cur.starts_with "}}}}" =
      cur.bump ()
      cur.bump ()
      continue

    | cur.starts_with "{{" =
      (skip_interpolation cur 0)?
      continue

    | cur.peek () == Some '\\' =
      cur.bump ()
      cur.bump ()
      continue

    | !triple && cur.peek () == Some '\n' =
      return Err (LexError {
        code = Code::UnterminatedString,
        help = None,
        message = "unterminated string literal: a single-quoted string may not span lines — use \"\"\" for a multi-line string".to_string (),
        span = (start, cur.pos ()),
      })
    cur.bump ()
  body_end = cur.pos ()
  cur.eat delim

  raw = (cur.slice (start, cur.pos ())).to_string ()
  body = cur.slice (body_start, body_end)

  owned =
    | triple = crate::scan_rust::dedent_triple_body body
    | _      = body.to_string ()

  Ok (TokenKind::Str {
    parts = split_parts (&owned) body_start,
    raw,
  })
```

`split_parts` cuts a string body into text and interpolations. Each `{…}` is lexed with
[`lex_fragment`](layout.vlt.md) into its own tokens, with its format spec, if any, kept as
text. `skip_interpolation` finds where an interpolation ends, past nested brackets and
strings; `split_format_spec` and `rust_style_spec` separate the expression from a `| spec`
or a Rust-style `:spec`.

```voltaic
pub(crate) split_parts : &str -> usize -> Result (Vec StrPart) LexError
split_parts body base =
  mut parts = Vec::new ()
  mut text  = String::new ()
  mut cur   = Cursor::new body

  loop
    | !!cur.is_eof () =
      break

    | cur.starts_with "{{{{" || cur.starts_with "}}}}" =
      text.push (cur.bump ().expect "not at eof")
      cur.bump ()
      continue

    | cur.starts_with "{{" =
      | !text.is_empty () = parts.push (StrPart::Text $ std::mem::take $ &mut text)

      bounds = skip_interpolation (&mut cur) base
      open  = bounds.0
      close = bounds.1

      inner = (body.get (open..close)).unwrap_or ""
      split =
        | inner.starts_with ':' = ("", Some $ &inner[1..inner.len ()])
        | _                     = split_format_spec inner
      expr = split.0
      spec = split.1
      parts.push (StrPart::Interp {
        tokens = lex_fragment expr (base + open),
        spec = spec.map str::to_string,
      })
      continue

    | cur.peek () == Some '\\' =
      cur.bump ()
      text.push ((scan_escape $ &mut cur).map_err (\e -> e.offset_by base))
      continue

    text.push (cur.bump ().expect "not at eof")

  | !text.is_empty () = parts.push (StrPart::Text text)
  Ok parts

pub(crate) skip_interpolation : &mut Cursor -> usize -> Result (usize, usize) LexError
skip_interpolation cur base =
  start = cur.pos ()
  cur.eat "{{"
  body_start = cur.pos ()

  mut depth : i32 = 1
  loop
    | !(depth > 0) =
      break
    ch =
      | cur.bump () is Some c = c
      | cur.bump () is None   =
        return Err (LexError {
          code = Code::UnterminatedInterpolation,
          help = None,
          message = "unterminated interpolation; expected `}}`".to_string (),
          span = (base + start, base + cur.pos ()),
        })
    | ch is '{' =
      depth += 1
    | ch is '}' =
      depth -= 1
    | ch is '"' =
      loop
        | cur.bump () is None      =
          return Err (LexError {
            code = Code::UnterminatedInterpolation,
            help = None,
            message = "unterminated interpolation; expected `}}`".to_string (),
            span = (base + start, base + cur.pos ()),
          })
        | cur.bump () is Some '\\' =
          cur.bump ()
          ()
        | cur.bump () is Some '"'  =
          break
        | cur.bump () is Some _    = ()
    | _         = ()
  Ok (body_start, cur.pos () - 1)

pub(crate) split_format_spec : &str -> (&str, Option (&str))
split_format_spec body =
  bytes           = body.as_bytes ()
  mut depth : i32 = 0
  mut i : usize   = 0

  loop
    | !(i < bytes.len ()) =
      break
    byte = (bytes.get i).copied ().unwrap_or 0
    | byte is b'(' or b'[' or b'{' =
      depth += 1
    | byte is b')' or b']' or b'}' =
      depth -= 1
    | byte is b'"'                 =
      i += 1
      loop
        | !(i < bytes.len ())          =
          break
        | bytes.get i == Some (&b'\\') =
          i += 2
          continue
        | bytes.get i == Some (&b'"')  =
          break
        i += 1
    | byte is b'|' && depth == 0   =
      | i == 0 =
        i += 1
        continue
      before = (bytes.get (i - 1)).copied ().unwrap_or 0
      after  = (bytes.get (i + 1)).copied ().unwrap_or 0
      | before.is_ascii_whitespace () && after.is_ascii_whitespace () =
        len  = body.len ()
        head = (body.get (0..i)).unwrap_or ""
        tail = (body.get (i + 1..len)).unwrap_or ""
        return (head.trim_end (), Some $ tail.trim ())
      | _                                                             = ()
    | _                            = ()
    i += 1
  styled = rust_style_spec body
  | styled is Some pair = (pair.0, Some $ pair.1)
  | _                   = (body, None)

pub(crate) rust_style_spec : &str -> Option (&str, &str)
rust_style_spec body =
  pair  = (body.split_once ':')?
  head  = pair.0
  tail  = pair.1
  plain = !head.is_empty () && head.chars ().all (\c -> c.is_alphanumeric () || c == '_' || c == '.')
  opens = tail.chars ().next ().is_some_and (\c -> "?#.<>^+-".contains c || c.is_ascii_digit ())
  | plain && opens = Some (head, tail)
  | _              = None

test "finds a plain spec"
  assert_eq! \-> split_format_spec "amount | .2" \-> ("amount", Some ".2")
  assert_eq! \-> split_format_spec "name | >8" \-> ("name", Some ">8")
  assert_eq! \-> split_format_spec "cfg | ?" \-> ("cfg", Some "?")

test "returns no spec when there is none"
  assert_eq! \-> split_format_spec "name" \-> ("name", None)
  assert_eq! \-> split_format_spec "a + b" \-> ("a + b", None)

test "keeps a path and a colon intact"
  assert_eq! \-> split_format_spec "HashMap::new()" \-> ("HashMap::new()", None)
  assert_eq! \-> split_format_spec "String::from(x) | >4" \-> ("String::from(x)", Some ">4")
  assert_eq! \-> split_format_spec "x: u8" \-> ("x: u8", None)

test "keeps a nested bar intact"
  assert_eq! \-> split_format_spec "Point{{x: 1}}" \-> ("Point{{x: 1}}", None)
  assert_eq! \-> split_format_spec "a || b" \-> ("a || b", None)
  assert_eq! \-> split_format_spec "f (a | b)" \-> ("f (a | b)", None)

test "takes the first eligible bar"
  assert_eq! \-> split_format_spec "a | >8 | x" \-> ("a", Some ">8 | x")

test "reads a rust-style spec after a bare name"
  assert_eq! \-> split_format_spec "x:?" \-> ("x", Some "?")
  assert_eq! \-> split_format_spec "p.x:.2" \-> ("p.x", Some ".2")
  assert_eq! \-> split_format_spec "x:#?" \-> ("x", Some "#?")
  assert_eq! \-> split_format_spec "x:u8" \-> ("x:u8", None)
  assert_eq! \-> split_format_spec "f x:?" \-> ("f x:?", None)
```

`trim_comment` drops the single space after a comment marker.

```voltaic
pub(crate) trim_comment : &str -> String
trim_comment rest = ((rest.strip_prefix ' ').unwrap_or rest).to_string ()

test "strips one leading space and no more"
  assert_eq! \-> trim_comment " text" \-> "text"
  assert_eq! \-> trim_comment "text" \-> "text"
  assert_eq! \-> trim_comment "  text" \-> " text"
  assert_eq! \-> trim_comment "" \-> ""
```

`verbatim_triple` gives the text of a triple-quoted string as written, with
`dedent_triple_body` removing the first newline, the closing line's indentation and the
indentation the lines share.

```voltaic
pub verbatim_triple : &str -> Option String
verbatim_triple raw =
  opened = raw.strip_prefix "\"\"\""
  body   = opened.strip_suffix "\"\"\""
  Some $ dedent_triple_body body

pub(crate) dedent_triple_body : &str -> String
dedent_triple_body body =
  inner   = (body.strip_prefix '\n').unwrap_or body
  trimmed = inner.trim_end_matches ' '
  dedent_block $ .unwrap_or trimmed $ trimmed.strip_suffix '\n'
```

The functions below read an attribute's body, the text after `@`. `valid_attribute_path`
checks the path, `tokenise_attribute` splits the arguments, and `render_attribute_args`
turns them into Rust's argument list.

```voltaic
is_path_char : char -> bool
is_path_char c = c.is_ascii_alphanumeric () || c == '_' || c == ':'

valid_attribute_path : &str -> bool
valid_attribute_path path = (path.split "::").all (\segment -> segment.chars ().next ().is_some_and is_ident_start && segment.chars ().all (\c -> c.is_ascii_alphanumeric () || c == '_'))

tokenise_attribute : &str -> Option (Vec String)
tokenise_attribute tail =
  mut cur = Cursor::new tail
  mut out : (Vec String) = Vec::new ()
  loop
    cur.eat_spaces ()
    | cur.is_eof ()                                               =
      break
    | cur.peek () == Some '"'                                     =
      start = cur.pos ()
      cur.bump ()
      loop
        | cur.peek ().is_none ()   =
          return None
        | cur.peek () == Some '\\' =
          cur.bump ()
          cur.bump ()
          continue
        | cur.peek () == Some '"'  =
          cur.bump ()
          break
        cur.bump ()
      out.push $ (cur.slice (start, cur.pos ())).to_string ()
      continue
    | cur.peek () is Some '(' or Some ')' or Some ',' or Some '=' =
      ch = cur.bump ().unwrap_or ' '
      out.push $ ch.to_string ()
      continue
    | cur.peek ().is_some_and is_path_char                        =
      span = cur.eat_while is_path_char
      out.push $ (cur.slice span).to_string ()
      continue
    return None
  Some out

render_attribute_args : &[String] -> Option (Vec String)
render_attribute_args toks =
  mut stack : (Vec (Vec String)) = vec! \-> Vec::new ()
  mut names : (Vec String) = Vec::new ()
  mut i : usize = 0
  loop
    Some tok = toks.get i else break
    next           = ~toks.get (i + 1)
    next_is_string = next.is_some_and (\n -> n.starts_with '"')
    next_is_open   = next.is_some_and (\n -> n.as_str () == "(")
    next_is_equals = next.is_some_and (\n -> n.as_str () == "=")
    | tok.as_str () == "," =
      i += 1
      continue
    | tok.as_str () == "=" =
      return None
    | next_is_equals       =
      value = toks.get (i + 2)
      | ["(", ")", ",", "="].contains (&value.as_str ()) =
        return None
      pair = format! \-> "{tok} = {value}"
      (stack.last_mut ().expect "the base group stays").push pair
      i += 3
      continue
    | tok.as_str () == "(" =
      names.push (String::new ())
      stack.push (Vec::new ())
      i += 1
      continue
    | tok.as_str () == ")" =
      | stack.len () < 2 =
        return None
      items  = stack.pop ().unwrap_or_default ()
      name   = names.pop ().unwrap_or_default ()
      joined = items.join ", "
      call   = format! \-> "{name}({joined})"
      (stack.last_mut ().expect "the base group stays").push call
      i += 1
      continue
    | tok.starts_with '"'  =
      (stack.last_mut ().expect "the base group stays").push (tok.clone ())
      i += 1
      continue
    | next_is_string       =
      lit  = next.cloned ().unwrap_or_default ()
      pair = format! \-> "{tok} = {lit}"
      (stack.last_mut ().expect "the base group stays").push pair
      i += 2
      continue
    | next_is_open         =
      names.push (tok.clone ())
      stack.push (Vec::new ())
      i += 2
      continue
    (stack.last_mut ().expect "the base group stays").push (tok.clone ())
    i += 1
  | stack.len () != 1 =
    return None
  ~stack.pop ()
```

`attribute_text` turns the Voltaic spelling into the Rust attribute text: `@derive Debug
Clone` is `derive(Debug, Clone)`, a single string argument is `path = "…"`, and a
parenthesised tail is kept as written. It answers `None` for a body that is not an
attribute, so the lexer can leave that `@` to the parser.

```voltaic
pub(crate) attribute_text : &str -> Option String
attribute_text body =
  trimmed  = body.trim ()
  path_end = (trimmed.find (\c -> !is_path_char c)).unwrap_or (trimmed.len ())
  path     = (trimmed.get (0..path_end)).unwrap_or ""
  tail     = (trimmed.get (path_end..trimmed.len ())).unwrap_or ""

  | !path.chars ().next ().is_some_and is_ident_start =
    return None

  | !valid_attribute_path path =
    return None

  | tail.starts_with '(' =
    | tail.ends_with ')' =
      return Some $ format! \-> "{path}{tail}"
    return None

  | !tail.is_empty () && !tail.starts_with ' ' =
    return None

  toks = tokenise_attribute tail
  items = render_attribute_args $ &toks
  | items.is_empty () =
    return Some $ path.to_string ()
  joined = items.join ", "
  | items.len () == 1 && items.first ().is_some_and (\s -> s.starts_with '"') =
    return Some $ format! \-> "{path} = {joined}"
  Some $ format! \-> "{path}({joined})"
```

`attribute_spelling` is the reverse, for tools that respell Rust attributes as Voltaic.

```voltaic
pub attribute_spelling : &str -> Option String
attribute_spelling body =
  path_end = (body.find (\c -> !is_path_char c)).unwrap_or (body.len ())
  path     = (body.get (0..path_end)).unwrap_or ""
  tail     = (body.get (path_end..body.len ())).unwrap_or ""
  want     = Some $ body.to_string ()

  | !path.chars ().next ().is_some_and is_ident_start =
    return None

  | tail.is_empty () =
    return Some $ path.to_string ()

  inner = (tail.get (1..tail.len () - 1)).unwrap_or ""
  joined    = (inner.replace ", " " ").replace " = " " "
  spaced    = format! \-> "{path} {joined}"
  rest      = (tail.get (3..tail.len ())).unwrap_or ""
  keyed     = format! \-> "{path} {rest}"
  call      = tail.starts_with '(' && tail.ends_with ')'
  lit       = tail.starts_with " = \""
  equated   = format! \-> "{path} {(inner.replace ", " " ")}"
  spaced_ok = ~attribute_text (&spaced) == want
  keyed_ok  = ~attribute_text (&keyed) == want
  equal_ok  = ~attribute_text (&equated) == want

  | call && spaced_ok =
    return Some spaced
  | call && equal_ok  =
    return Some equated
  | call              =
    return Some $ body.to_string ()
  | lit && keyed_ok   =
    return Some keyed
  None
```

# Respelling a source for the current generation

`voltaic migrate` rewrites the spellings one generation retired into the ones that
replaced them. `respell` is that rewrite, as text to text. It never parses, because
its input is in a spelling the current parser refuses; it lexes and edits by token.
[`migrate`](migrate.vlt.md) then decides whether the result is accepted.
[doc 101, The Generation Migrator](<../../../docs/101 - 103 - The Generation Migrator.md>) is the design.

`respell` applies its stages in a fixed order: attributes, pipelines, `if` in value
position, receivers, the token edits, and `case`.

```voltaic
import voltaic_lexer::{TokenKind, attribute_spelling}

import crate::respell_loop::{binds, catch_all, for_loop, guard_statement, if_row, indent_of, unpiped, until_loop, while_loop}

pub respell : &str -> String
respell source =
  attributed  = attributes_respelled source
  piped       = unpiped $ &attributed
  lifted      = crate::ladder::value_ifs $ &piped
  fronted     = receivers_first $ &lifted
  tokened     = respelled_tokens $ &fronted
  mut refused = Vec::new ()
  crate::ladder::case_ladders (&tokened) (&mut refused)
```

`attributes_respelled` rewrites `#[…]` and `#![…]` lines to `@…` and `@!…`, skipping
the inside of a triple-quoted string.

```voltaic
attributes_respelled : &str -> String
attributes_respelled source =
  mut inside           = false
  mut out : Vec String = Vec::new ()
  mut lines = source.split '\n'
  loop
    Some line = lines.next () else break
    replaced =
      | inside = None
      | _      = attribute_line line
    text = replaced.unwrap_or (line.to_string ())
    | (line.matches "\"\"\"").count () % 2 == 1 =
      inside := !inside
    out.push text
  out.join "\n"

attribute_line : &str -> Option String
attribute_line line =
  trimmed = line.trim_start ()
  indent  = (line.get (0..line.len () - trimmed.len ())).unwrap_or ""
  | !(trimmed.starts_with "\#[" || trimmed.starts_with "\#![") =
    return None
  inner = trimmed.starts_with "\#!["
  skip =
    | inner = 3
    | _     = 2
  body = ((trimmed.get (skip..trimmed.len ())).and_then (\t -> t.trim_end ().strip_suffix ']'))?
  text = (attribute_spelling body)?
  marker =
    | inner = "@!"
    | _     = "@"
  Some $ format! \-> "{indent}{marker}{text}"

respelled_tokens source =
  Ok tokens = voltaic_lexer::lex source else return source.to_string ()
  mut edits : Vec (usize, usize, String) = Vec::new ()
  token_edits (&tokens) source false $ &mut edits
  spliced source $ &edits
```

`token_edits` walks the tokens once and collects edits. At each token it tries the
recognisers in turn: type arguments in angle brackets, `export`, `self`, a trailing
`?`, `otherwise`, the `else` spellings, the loops and rows of
[`respell_loop`](respell_loop.vlt.md), and, for a string, the tokens inside its holes.

```voltaic
token_edits : &[Token] -> &str -> bool -> &mut Vec (usize, usize, String) -> ()
token_edits tokens source hole edits =
  mut i = 0
  loop
    | !(i < tokens.len ()) =
      break

    | verbatim_binder tokens i is Some past =
      i := past
      continue

    | type_arguments tokens source i is Some edit = edits.push edit

    | !hole && names (&tokens[i]) "export" && i + 1 < tokens.len () && tokens[i + 1].kind != TokenKind::Eq && tokens[i + 1].kind != TokenKind::ColonEq && tokens[i + 1].kind != TokenKind::Colon && tokens[i + 1].kind != TokenKind::Newline =
      edit = (tokens[i].span.0, tokens[i].span.1, "pub".to_string ())
      edits.push edit

    | hole && names (&tokens[i]) "self" && !(tokens.get (i + 1)).is_some_and (\n -> n.kind == TokenKind::ColonColon) =
      edit = (tokens[i].span.0, tokens[i].span.1, "it".to_string ())
      edits.push edit

    | !hole && self_respelled tokens i is Some edit = edits.push edit

    | !hole && try_tail tokens source i is Some edit = edits.push edit

    | !hole && catch_all tokens i =
      edit = (tokens[i].span.0, tokens[i].span.1, "_".to_string ())
      edits.push edit

    | is_else_spelling tokens i =
      mut made = else_edits tokens i
      edits.append (&mut made)

    | !hole && until_loop source tokens i is Some edit = edits.push edit

    | !hole && while_loop source tokens i is Some edit = edits.push edit

    | !hole && for_loop source tokens i is Some edit = edits.push edit

    | !hole && guard_statement source tokens i is Some edit = edits.push edit

    | !hole && if_row source tokens i is Some edit = edits.push edit

    | &tokens[i].kind is TokenKind::Str { parts, .. } = hole_edits parts source (triple_of source $ &tokens[i]) edits
    i += 1
  ()
```

Offsets inside a string's holes are relative to the string. `placed_tokens` and
`triple_offset` translate them, with the extra arithmetic a triple-quoted string needs
because its indentation is stripped.

```voltaic
pub(crate) reads_in_place : &str -> &Token -> bool
reads_in_place source token = !source[token.span.0..source.len ()].starts_with "\"\"\""

triple_of : &str -> &Token -> Option (usize, usize)
triple_of source token =
  | reads_in_place source token = None
  | _                           = Some (token.span.0 + 3, token.span.1 - 3)

hole_edits : &[StrPart] -> &str -> Option (usize, usize) -> &mut Vec (usize, usize, String) -> ()
hole_edits parts source triple edits =
  mut walk = parts.iter ()
  loop
    Some part = walk.next () else break
    Some tokens = hole_tokens part else continue
    placed = placed_tokens tokens source triple
    token_edits ((closed $ &placed).as_slice ()) source true edits
  ()

placed_tokens : &[Token] -> &str -> Option (usize, usize) -> Vec Token
placed_tokens tokens source triple =
  mut out = tokens.to_vec ()
  Some bounds = triple else return out
  mut it = out.iter_mut ()
  loop
    Some t = it.next () else break
    first = triple_offset source bounds.0 bounds.1 t.span.0
    last  = triple_offset source bounds.0 bounds.1 t.span.1
    t.span := (first, last)
  out

triple_offset : &str -> usize -> usize -> usize -> usize
triple_offset source body_start body_end shown =
  d = shown - body_start
  skip =
    | source[body_start..body_end].starts_with '\n' = 1
    | _                                             = 0
  a = body_start + skip
  inner = &source[a..body_end]
  trimmed = inner.trim_end_matches ' '
  text = (trimmed.strip_suffix '\n').unwrap_or trimmed
  lines : Vec (&str) = (text.split '\n').collect ()
  common = ((lines.iter ().filter (\l -> !l.trim ().is_empty ())).map (\l -> l.len () - (l.trim_start_matches ' ').len ())).min ().unwrap_or 0
  mut ls = 0
  mut ds = 0
  mut it = lines.into_iter ()
  loop
    Some line = it.next () else break
    blank = line.trim ().is_empty ()
    cut =
      | blank = 0
      | _     = common.min (line.len ())
    dlen =
      | blank = 0
      | _     = line.len () - cut
    | d <= ds + dlen =
      return a + ls + cut + (d - ds)
    ls += line.len () + 1
    ds += dlen + 1
  a + ls
```

`receivers_first` moves a receiver written last to the front of a signature and of
each equation under it. `fronted_signature` and `fronted_equation` build the two
edits.

```voltaic
pub(crate) closed : &[Token] -> Vec Token
closed tokens =
  mut out = tokens.to_vec ()
  end     = tokens.last ().map_or 0 (\t -> t.span.1)
  out.push (Token {
    kind = TokenKind::Eof,
    span = (end, end),
    ws_before = false,
    fresh_line = false,
    leading = Vec::new (),
    trailing = None,
  })
  out

receivers_first : &str -> String
receivers_first source =
  Ok tokens = voltaic_lexer::lex source else return source.to_string ()
  mut edits : Vec (usize, usize, String) = Vec::new ()
  mut moved : Vec (String, usize, usize) = Vec::new ()
  mut i = 0
  loop
    | !(i + 1 < tokens.len ()) =
      break

    | fronted_signature (&tokens) source i is Some found =
      edits.push found.0
      moved.push found.1
    i += 1
  | moved.is_empty () =
    return source.to_string ()
  i := 0
  loop
    | !(i + 1 < tokens.len ()) =
      break

    | opens_statement (&tokens) i && fronted_equation (&tokens) source i (moved.as_slice ()) is Some edit = edits.push edit
    i += 1
  edits.sort_by_key (\e -> e.0)
  spliced source $ &edits

type Fronted = ((usize, usize, String), (String, usize, usize))

fronted_signature : &[Token] -> &str -> usize -> Option Fronted
fronted_signature tokens source i =
  TokenKind::Ident name = &tokens[i].kind else return None
  | tokens[i + 1].kind != TokenKind::Colon =
    return None
  end   = line_end tokens $ i + 2
  parts = split_at_depth tokens (i + 2) end true
  | parts.len () < 3 || tokens[i + 2..end].iter ().any (\t -> t.kind == TokenKind::Eq) =
    return None
  params = parts.len () - 1
  at     = ((0..params).find (\k -> is_self_type $ &squeezed source tokens parts[*k]))?
  | at == 0 =
    return None
  Some (fronted source tokens (&parts[0..at + 1]) " -> ", (name.clone (), at, params))

fronted_equation : &[Token] -> &str -> usize -> &[(String, usize, usize)] -> Option (usize, usize, String)
fronted_equation tokens source i moved =
  TokenKind::Ident name = &tokens[i].kind else return None
  | tokens[i + 1].kind == TokenKind::Colon =
    return None
  mut end = i + 1
  loop
    | !(end < tokens.len ()) || ends_line (&tokens[end]) || tokens[end].kind == TokenKind::Eq || tokens[end].kind == TokenKind::Or =
      break
    end += 1
  atoms = split_at_depth tokens (i + 1) end false
  found = (moved.iter ().find (\m -> &m.0 == name && m.2 == atoms.len () && is_self_pattern (&squeezed source tokens atoms[m.1])))?
  Some $ fronted source tokens (&atoms[0..found.1 + 1]) " "

fronted : &str -> &[Token] -> &[(usize, usize)] -> &str -> (usize, usize, String)
fronted source tokens parts joint =
  last = parts[parts.len () - 1]
  start = tokens[parts[0].0].span.0
  end = tokens[last.1 - 1].span.1
  mut texts : Vec (&str) = vec! \-> &source[tokens[last.0].span.0..end]
  mut it = parts[0..parts.len () - 1].iter ()
  loop
    Some part = it.next () else break
    texts.push (&source[tokens[part.0].span.0..tokens[part.1 - 1].span.1])
  (start, end, texts.join joint)

squeezed : &str -> &[Token] -> (usize, usize) -> String
squeezed source tokens part =
  | part.0 >= part.1 =
    return String::new ()
  (source[tokens[part.0].span.0..tokens[part.1 - 1].span.1].chars ().filter (\c -> !c.is_whitespace ())).collect ()

is_self_type : &str -> bool
is_self_type text = text == "self" || text == "&self" || text == "&mutself" || text == "mutself"

is_self_pattern : &str -> bool
is_self_pattern text = text == "self" || text.starts_with "(self" && !text.starts_with "(self)" && !text.starts_with "(self." && !text.starts_with "(self,"

split_at_depth : &[Token] -> usize -> usize -> bool -> Vec (usize, usize)
split_at_depth tokens from end arrows =
  mut parts : Vec (usize, usize) = Vec::new ()
  mut depth : i32 = 0
  mut start = from
  mut j = from
  loop
    | !(j < end) =
      break
    kind = &tokens[j].kind
    | kind is TokenKind::LParen or TokenKind::LBracket or TokenKind::LBrace =
      depth += 1
    | kind is TokenKind::RParen or TokenKind::RBracket or TokenKind::RBrace =
      depth -= 1
    | arrows && kind is TokenKind::Lt                                       =
      depth += 1
    | arrows && kind is TokenKind::Gt                                       =
      depth -= 1
    | arrows && kind is TokenKind::Shr                                      =
      depth -= 2
    | _                                                                     = ()

    | arrows && depth == 0 && tokens[j].kind == TokenKind::Arrow =
      parts.push (start, j)
      start := j + 1
    | !arrows && depth == 0                                      =
      parts.push (start, j + 1)
      start := j + 1
    j += 1
  | arrows && start < end = parts.push (start, end)
  parts
```

`self_respelled` rewrites `self` as the receiver's current spelling.

```voltaic
self_respelled : &[Token] -> usize -> Option (usize, usize, String)
self_respelled tokens i =
  | !names (&tokens[i]) "self" || (tokens.get (i + 1)).is_some_and (\n -> n.kind == TokenKind::ColonColon) =
    return None
  mut at    = i
  mut typed = false
  loop
    | at == 0 =
      break
    at -= 1
    kind = tokens[at].kind.clone ()
    | kind == TokenKind::Newline || kind == TokenKind::Indent || kind == TokenKind::Dedent =
      break
    | kind == TokenKind::Kw Keyword::Import                                                =
      return None
    | kind == TokenKind::Eq || kind == TokenKind::ColonEq                                  =
      break
    | kind == TokenKind::Colon                                                             =
      typed := true
      break
  spelling =
    | typed = "Self"
    | _     = "it"
  Some (tokens[i].span.0, tokens[i].span.1, spelling.to_string ())
```

`spliced` applies a list of edits to a text, last first, so earlier offsets stay
valid.

```voltaic
pub(crate) hole_tokens : &StrPart -> Option (&[Token])
hole_tokens (StrPart::Interp { tokens, .. }) = Some $ tokens.as_slice ()
hole_tokens _ = None

spliced : &str -> &[(usize, usize, String)] -> String
spliced source edits =
  mut out = String::new ()
  mut at  = 0
  mut it = edits.into_iter ()
  loop
    Some edit = it.next () else break
    | edit.0 < at =
      continue
    out.push_str (&source[at..edit.0])
    out.push_str (&edit.2)
    at := edit.1
  out.push_str (&source[at..source.len ()])
  out
```

`try_tail` and `type_arguments` are two of the recognisers.

```voltaic
at_top_level : &str -> usize -> bool
at_top_level source at = !(indent_of source at).starts_with " "

try_tail : &[Token] -> &str -> usize -> Option (usize, usize, String)
try_tail tokens source i =
  | tokens[i].kind == TokenKind::Eq && i + 2 < tokens.len () && names (&tokens[i + 1]) "try" && tokens[i + 2].kind == TokenKind::Newline && at_top_level source tokens[i].span.0 = Some (tokens[i].span.1, tokens[i + 1].span.1, String::new ())
  | _                                                                                                                                                                            = None

type_arguments : &[Token] -> &str -> usize -> Option (usize, usize, String)
type_arguments tokens source i =
  TokenKind::Ident name = &tokens[i].kind else return None
  | i > 0 && tokens[i - 1].kind == TokenKind::Kw Keyword::Type || !(i + 1 < tokens.len ()) || tokens[i + 1].kind != TokenKind::Lt || tokens[i + 1].ws_before =
    return None

  | !name.chars ().next ().is_some_and (\c -> c.is_uppercase ()) && !in_signature tokens i =
    return None
  mut depth : i32 = 0
  mut j           = i + 1
  loop
    | !(j < tokens.len ()) =
      return None

    kind = &tokens[j].kind
    | kind is TokenKind::Newline or TokenKind::Indent or TokenKind::Dedent or TokenKind::Eof =
      return None

    | kind is TokenKind::Lt      =
      depth += 1
    | kind is TokenKind::Gt      =
      depth -= 1
    | kind is TokenKind::Shr     =
      depth -= 2
    | kind is TokenKind::Compose =
      depth -= 3
    | _                          = ()

    | depth < 0  =
      return None
    | depth == 0 =
      break
    j += 1
  start = tokens[i].span.0
  end   = tokens[j].span.1
  text  = &source[start..end]
  out   = voltaic_parser::juxtaposed text
  | out == text =
    return None

  | i > 0 && is_applied_to (&tokens[i - 1]) && out.contains ' ' && !out.starts_with '(' =
    return Some (start, end, format! \-> "({out})")
  Some (start, end, out)

in_signature : &[Token] -> usize -> bool
in_signature tokens i =
  mut start = i
  loop
    | start == 0 || ends_line (&tokens[start - 1]) =
      break
    start -= 1
  mut colon = None
  mut j     = start
  loop
    | !(j < i) =
      break

    | tokens[j].kind == TokenKind::Eq || tokens[j].kind == TokenKind::ColonEq =
      return false

    | tokens[j].kind == TokenKind::Colon && colon.is_none () =
      colon := Some j
    j += 1
  colon.is_some_and (\at -> at > start && at - start <= 5 && lowercase_name (&tokens[at - 1]))

lowercase_name : &Token -> bool
lowercase_name token =
  TokenKind::Ident word = &token.kind else return false
  word.chars ().next ().is_some_and (\c -> c.is_lowercase () || c == '_')

is_applied_to : &Token -> bool
is_applied_to token =
  TokenKind::Ident word = &token.kind else return false
  !["dyn", "impl", "as", "in", "is", "ref", "for", "where", "export", "return"].contains (&word.as_str ())
```

`relowered` lists the constructs in a source whose lowering changed between the
generations, so the migration report can say that the generated Rust will differ
there.

```voltaic
pub relowered : &str -> Vec (&'static str)
relowered source =
  attributed = attributes_respelled source
  Ok tokens = voltaic_lexer::lex $ &attributed else return Vec::new ()
  mut found : Vec (&'static str) = Vec::new ()
  relowered_among (&tokens) (&attributed) $ &mut found
  found.sort ()
  found.dedup ()
  found

relowered_among : &[Token] -> &str -> &mut Vec (&'static str) -> ()
relowered_among tokens source found =
  mut i = 0
  loop
    | !(i < tokens.len ()) =
      break

    | tokens[i].kind == TokenKind::Coalesce                                                                                 = found.push "`??`"
    | names (&tokens[i]) "catch" && i > 0 && !opens_statement tokens i && !(tokens.get (i + 1)).is_some_and binds           = found.push "`catch`"
    | names (&tokens[i]) "try" && i > 0 && tokens[i - 1].kind == TokenKind::Eq && (tokens.get (i + 1)).is_none_or ends_line = found.push "`try`"
    | &tokens[i].kind is TokenKind::Str { parts, .. } && reads_in_place source (&tokens[i])                                 = relowered_in_holes parts source found
    | _                                                                                                                     = ()
    i += 1
  ()

relowered_in_holes : &[StrPart] -> &str -> &mut Vec (&'static str) -> ()
relowered_in_holes parts source found =
  mut walk = parts.iter ()
  loop
    Some part = walk.next () else break
    Some tokens = hole_tokens part else continue
    relowered_among tokens source found
  ()
```

Token tests shared with `respell_loop`.

```voltaic
verbatim_binder : &[Token] -> usize -> Option usize
verbatim_binder tokens i =
  | tokens[i].kind != TokenKind::Kw Keyword::Given || !(i + 1 < tokens.len ()) || tokens[i + 1].kind != TokenKind::Lt =
    return None
  mut depth : i32 = 0
  mut j           = i + 1
  loop
    | !(j < tokens.len ()) || ends_line (&tokens[j]) =
      return None
    kind = &tokens[j].kind

    | kind is TokenKind::Lt      =
      depth += 1
    | kind is TokenKind::Gt      =
      depth -= 1
    | kind is TokenKind::Shr     =
      depth -= 2
    | kind is TokenKind::Compose =
      depth -= 3
    | _                          = ()
    j += 1
    | depth <= 0 =
      return Some j

pub(crate) names : &Token -> &str -> bool
names token word =
  | &token.kind is TokenKind::Ident text && text == word = true
  | _                                                    = false

pub(crate) opens_statement : &[Token] -> usize -> bool
opens_statement tokens i =
  | i == 0 =
    return true

  | &tokens[i - 1].kind is TokenKind::Newline or TokenKind::Indent or TokenKind::Dedent = true
  | _                                                                                   = false

pub(crate) ends_line : &Token -> bool
ends_line token =
  | &token.kind is TokenKind::Newline or TokenKind::Indent or TokenKind::Dedent or TokenKind::Eof = true
  | _                                                                                             = false

pub(crate) line_end : &[Token] -> usize -> usize
line_end tokens from =
  mut j = from
  loop
    | !(j < tokens.len () && !ends_line (&tokens[j])) =
      break
    j += 1
  j

is_else_spelling tokens i =
  | i == 0 || i + 2 >= tokens.len () || opens_statement tokens i =
    return false

  | tokens[i].kind == TokenKind::Coalesce =
    return true

  | names (&tokens[i]) "catch" = !(tokens[i + 1].kind == TokenKind::LParen && tokens[i + 2].kind == TokenKind::Backslash)
  | _                          = false
```

`else_edits` rewrites the older fallback operators to `else`.

```voltaic
else_edits : &[Token] -> usize -> Vec (usize, usize, String)
else_edits tokens i =
  mut out   = Vec::new ()
  mut start = i
  loop
    | start == 0 || ends_line (&tokens[start - 1]) =
      break
    start -= 1
  stop   = line_end tokens i
  mut eq = start
  loop
    | !(eq < i && tokens[eq].kind != TokenKind::Eq) =
      break
    eq += 1
  | eq < i && eq + 1 < i =
    out.push (tokens[eq + 1].span.0, tokens[eq + 1].span.0, "(".to_string ())
    out.push (tokens[i].span.0, tokens[i].span.1, "else".to_string ())
    out.push (tokens[stop - 1].span.1, tokens[stop - 1].span.1, ")".to_string ())
    return out
  out.push (tokens[i].span.0, tokens[i].span.1, "else".to_string ())
  out

test "otherwise as a ladder's catch-all becomes the wildcard"
  assert_eq! \-> respell "tier n\n  | n > 9 = 1\n  | otherwise = 0\n" \-> "tier n\n  | n > 9 = 1\n  | _ = 0\n"

test "a binding named otherwise is left alone"
  assert_eq! \-> respell "f x =\n  otherwise = x\n  otherwise\n" \-> "f x =\n  otherwise = x\n  otherwise\n"

test "a guard statement becomes a binding with an else tail"
  assert_eq! \-> respell "f xs =\n  guard xs.first () is Some head else\n    return 0\n  *head\n" \-> "f xs =\n  Some head = xs.first () else\n    return 0\n  *head\n"

test "a guard with its tail on the line keeps the tail"
  assert_eq! \-> respell "f xs =\n  guard (xs.get 0) is Some (a, b) else return 0\n  a\n" \-> "f xs =\n  Some (a, b) = (xs.get 0) else return 0\n  a\n"

test "a binding named guard is left alone"
  assert_eq! \-> respell "f xs =\n  guard = xs.is_empty ()\n  guard\n" \-> "f xs =\n  guard = xs.is_empty ()\n  guard\n"

test "a while loop becomes a loop that leaves when the condition fails"
  assert_eq! \-> respell "f n =\n  mut i = 0\n  while i < n\n    i += 1\n  i\n" \-> "f n =\n  mut i = 0\n  loop\n    | !(i < n) =\n      break\n    i += 1\n  i\n"

test "a while over a pattern test becomes a binding that breaks"
  assert_eq! \-> respell "f xs =\n  while xs.pop () is Some x\n    say x\n" \-> "f xs =\n  loop\n    Some x = xs.pop () else break\n    say x\n"

test "a while over a let chain is left for the parser to refuse"
  source = "f xs =\n  while xs.pop () is Some x && x > 0\n    say x\n"
  assert_eq! \-> respell source \-> source

test "a for loop becomes a cursor and a loop"
  assert_eq! \-> respell "f xs =\n  for x in xs\n    say x\n" \-> "f xs =\n  mut it = xs.into_iter ()\n  loop\n    Some x = it.next () else break\n    say x\n"

test "a nested for over a method chain takes a numbered cursor"
  assert_eq! \-> respell "f xs =\n  for r in xs.iter ()\n    for x in 0..r\n      say x\n" \-> "f xs =\n  mut it = xs.iter ().into_iter ()\n  loop\n    Some r = it.next () else break\n    mut it1 = (0..r).into_iter ()\n    loop\n      Some x = it1.next () else break\n      say x\n"

test "a binding named for is left alone"
  assert_eq! \-> respell "f n =\n  for = n\n  for\n" \-> "f n =\n  for = n\n  for\n"

test "a binding named while is left alone"
  assert_eq! \-> respell "f n =\n  while = n\n  while\n" \-> "f n =\n  while = n\n  while\n"

test "an until loop becomes a loop that leaves when the condition holds"
  assert_eq! \-> respell "f n =\n  mut i = 0\n  until i >= n\n    i += 1\n  i\n" \-> "f n =\n  mut i = 0\n  loop\n    | !!(i >= n) =\n      break\n    i += 1\n  i\n"

test "a binding named until is left alone"
  assert_eq! \-> respell "f n =\n  until = n\n  until\n" \-> "f n =\n  until = n\n  until\n"

test "an if chain becomes a ladder, one row per branch"
  assert_eq! \-> respell "f n =\n  if n < 0\n    return 1\n  else if n == 0\n    return 2\n  else\n    return 3\n" \-> "f n =\n  | n < 0 =\n    return 1\n  | n == 0 =\n    return 2\n  | _ =\n    return 3\n"

test "an if right after another conditional is separated by a blank line"
  assert_eq! \-> respell "f n =\n  if n < 0\n    say 1\n  if n > 9\n    say 2\n  n\n" \-> "f n =\n  | n < 0 =\n    say 1\n\n  | n > 9 =\n    say 2\n  n\n"

test "an if in a binding's value becomes rows under the binding"
  assert_eq! \-> respell "f n =\n  x = if n > 0\n    1\n  else\n    0\n  x\n" \-> "f n =\n  x =\n    | n > 0 =\n      1\n    | _ =\n      0\n  x\n"

test "a binding named if is left alone"
  source = "f n =\n  if = n\n  if\n"
  assert_eq! \-> respell source \-> source

test "an if keeps its trailing comment after the row's equals sign"
  assert_eq! \-> respell "f n =\n  if n < 0 -- below\n    say 1\n  else -- the rest\n    say 2\n" \-> "f n =\n  | n < 0 = -- below\n    say 1\n  | _ = -- the rest\n    say 2\n"

test "a case inside an if's body becomes rows inside the row's body"
  assert_eq! \-> respell "f n s =\n  if n > 0\n    case s of\n      Some x -> say x\n      None -> ()\n" \-> "f n s =\n  | n > 0 =\n    | s is Some x = say x\n    | s is None = ()\n"

test "a catch or a coalesce becomes an else, parenthesised after a binding"
  assert_eq! \-> respell "f m = m ?? 0\n" \-> "f m = (m else 0)\n"
  assert_eq! \-> respell "f r = r catch 0\n" \-> "f r = (r else 0)\n"

test "export becomes pub, in every visibility form"
  assert_eq! \-> respell "export f : u64\nexport(crate) g : u64\nexport(in a::b) h : u64\n" \-> "pub f : u64\npub(crate) g : u64\npub(in a::b) h : u64\n"

test "a binding named export is left alone"
  assert_eq! \-> respell "f x =\n  export = x\n  export\n" \-> "f x =\n  export = x\n  export\n"

test "a binding named catch is left alone"
  assert_eq! \-> respell "f x =\n  catch = x\n  catch\n" \-> "f x =\n  catch = x\n  catch\n"

test "source with no retired spelling is unchanged"
  source = "twice : u64 -> u64\ntwice n = n + n\n"
  assert_eq! \-> respell source \-> source
```

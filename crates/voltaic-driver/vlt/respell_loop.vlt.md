# Respelling loops, rows and pipelines

The token-level rewrites of [`respell`](respell.vlt.md) that replace a whole statement
are here: the loop keywords of the previous generation, the `if` statement, and the
`|>` pipeline. Each recogniser looks at the token at one position and returns an edit,
as a start offset, an end offset and the replacement text, or `None`.
[doc 101, The Generation Migrator](<../../../docs/101 - 103 - The Generation Migrator.md>) is the migrator's design.

`catch_all` recognises `| otherwise =`, whose keyword becomes `_`.

```voltaic
import voltaic_lexer::TokenKind

import crate::respell::{closed, ends_line, hole_tokens, line_end, names, opens_statement, reads_in_place}

pub(crate) catch_all : &[Token] -> usize -> bool
catch_all tokens i =
  | i == 0 || i + 1 >= tokens.len () =
    return false
  names (&tokens[i]) "otherwise" && tokens[i - 1].kind == TokenKind::Or && tokens[i + 1].kind == TokenKind::Eq
```

`until_loop` and `while_loop` turn the head of a conditional loop into `loop` with a
guard row that breaks, indented to match the line.

```voltaic
pub(crate) until_loop : &str -> &[Token] -> usize -> Option (usize, usize, String)
until_loop source tokens i =
  | !names (&tokens[i]) "until" || !opens_statement tokens i =
    return None
  end = line_end tokens $ i + 1
  | end <= i + 1 || binds (&tokens[i + 1]) =
    return None
  start     = tokens[i].span.0
  first     = tokens[i + 1].span.0
  last      = tokens[end - 1].span.1
  condition = &source[first..last]
  head      = &source[0..start]
  pad =
    | head.rfind '\n' is Some at = &head[at + 1..head.len ()]
    | head.rfind '\n' is None    = head
  Some (start, last, format! \-> "loop\n{pad}  | !!({condition}) =\n{pad}    break")

pub(crate) while_loop : &str -> &[Token] -> usize -> Option (usize, usize, String)
while_loop source tokens i =
  | !names (&tokens[i]) "while" || !opens_statement tokens i =
    return None
  end = line_end tokens $ i + 1
  | end <= i + 1 || binds (&tokens[i + 1]) =
    return None
  start           = tokens[i].span.0
  first           = tokens[i + 1].span.0
  last            = tokens[end - 1].span.1
  pad             = indent_of source start
  mut depth : i32 = 0
  mut tested      = None
  mut chained     = false
  mut j           = i + 1
  loop
    | !(j < end) =
      break

    | &tokens[j].kind is TokenKind::Kw (Keyword::Is) && depth == 0 && tested.is_none () =
      tested := Some j
    | &tokens[j].kind is TokenKind::AndAnd or TokenKind::OrOr && depth == 0             =
      chained := true
    | &tokens[j].kind is TokenKind::LParen or TokenKind::LBracket or TokenKind::LBrace  =
      depth += 1
    | &tokens[j].kind is TokenKind::RParen or TokenKind::RBracket or TokenKind::RBrace  =
      depth -= 1
    | _                                                                                 = ()
    j += 1
  | tested is Some is_at =
    | chained || is_at == i + 1 || is_at + 1 >= end =
      return None
    scrutinee = &source[first..tokens[is_at - 1].span.1]
    pattern   = &source[tokens[is_at + 1].span.0..last]
    return Some (start, last, format! \-> "loop\n{pad}  {pattern} = {scrutinee} else break")
  condition = &source[first..last]
  Some (start, last, format! \-> "loop\n{pad}  | !({condition}) =\n{pad}    break")
```

`for_loop` turns `for x in e` into a named iterator and a `loop` that draws from it
with `else break`. Nested loops get distinct iterator names, which is what
`enclosing_fors` counts for.

```voltaic
pub(crate) for_loop : &str -> &[Token] -> usize -> Option (usize, usize, String)
for_loop source tokens i =
  | !names (&tokens[i]) "for" || !opens_statement tokens i =
    return None
  end = line_end tokens $ i + 1
  | end <= i + 1 || binds (&tokens[i + 1]) || !opens_block tokens end =
    return None
  mut depth : i32 = 0
  mut at          = None
  mut j           = i + 1
  loop
    | !(j < end) =
      break

    | names (&tokens[j]) "in" && depth == 0 && at.is_none ()                           =
      at := Some j
    | &tokens[j].kind is TokenKind::LParen or TokenKind::LBracket or TokenKind::LBrace =
      depth += 1
    | &tokens[j].kind is TokenKind::RParen or TokenKind::RBracket or TokenKind::RBrace =
      depth -= 1
    | _                                                                                = ()
    j += 1
  in_at = at?
  | in_at == i + 1 || in_at + 1 >= end =
    return None
  start   = tokens[i].span.0
  last    = tokens[end - 1].span.1
  pad     = indent_of source start
  pattern = &source[tokens[i + 1].span.0..tokens[in_at - 1].span.1]
  expr    = &source[tokens[in_at + 1].span.0..last]
  held =
    | is_postfix_path tokens (in_at + 1) end = expr.to_string ()
    | _                                      = format! \-> "({expr})"
  nested = enclosing_fors source start
  cursor =
    | nested == 0 = "it".to_string ()
    | _           = format! \-> "it{nested}"
  Some (start, last, format! \-> "mut {cursor} = {held}.into_iter ()\n{pad}loop\n{pad}  Some {pattern} = {cursor}.next () else break")

is_postfix_path : &[Token] -> usize -> usize -> bool
is_postfix_path tokens from end =
  mut dotted = false
  mut j      = from
  loop
    | !(j < end) =
      break

    | &tokens[j].kind is TokenKind::Dot                                                                         =
      dotted := true
    | &tokens[j].kind is TokenKind::LParen && dotted && j + 1 < end && &tokens[j + 1].kind is TokenKind::RParen =
      j += 1
    | &tokens[j].kind is TokenKind::Ident _ or TokenKind::ColonColon                                            = ()
    | _                                                                                                         =
      return false
    j += 1
  from < end

enclosing_fors : &str -> usize -> usize
enclosing_fors source start =
  pad = indent_of source start
  before = &source[0..start - pad.len ()]
  lines : Vec (&str) = before.lines ().collect ()
  mut limit = pad.len ()
  mut found = 0
  mut it = lines.iter ().rev ()
  loop
    Some line = it.next () else break
    | line.trim ().is_empty () =
      continue
    body  = line.trim_start ()
    width = line.len () - body.len ()
    | width < limit =
      limit := width
      | body.starts_with "for " =
        found += 1
  found
```

`if_row` turns an `if` statement into a guard row, and `guard_statement` does the same
for a one-line guard.

```voltaic
pub(crate) if_row : &str -> &[Token] -> usize -> Option (usize, usize, String)
if_row source tokens i =
  | !opens_statement tokens i =
    return None
  start = tokens[i].span.0
  end   = line_end tokens $ i + 1
  | !opens_block tokens end =
    return None
  last = tokens[end - 1].span.1
  pad  = indent_of source start
  | names (&tokens[i]) "if" && end > i + 1 && !binds (&tokens[i + 1]) =
    condition = &source[tokens[i + 1].span.0..last]
    | follows_a_ladder source start pad =
      return Some (start - pad.len (), last, format! \-> "\n{pad}| {condition} =")
    return Some (start, last, format! \-> "| {condition} =")

  | tokens[i].kind != TokenKind::Kw Keyword::Else =
    return None

  | end == i + 1 =
    return Some (start, last, "| _ =".to_string ())

  | end > i + 2 && names (&tokens[i + 1]) "if" =
    condition = &source[tokens[i + 2].span.0..last]
    return Some (start, last, format! \-> "| {condition} =")
  None

opens_block : &[Token] -> usize -> bool
opens_block tokens end =
  mut k = end
  loop
    | !(k < tokens.len () && tokens[k].kind == TokenKind::Newline) =
      break
    k += 1
  k < tokens.len () && tokens[k].kind == TokenKind::Indent

follows_a_ladder : &str -> usize -> &str -> bool
follows_a_ladder source start pad =
  line_start         = start - pad.len ()
  before             = &source[0..line_start]
  lines : Vec (&str) = before.lines ().collect ()
  mut it = lines.iter ().rev ()
  loop
    Some line = it.next () else break
    | line.trim ().is_empty () =
      return false
    body  = line.trim_start ()
    width = line.len () - body.len ()
    | width > pad.len () =
      continue
    return width == pad.len () && (body.starts_with "if " || body.starts_with "else" || body.starts_with "| ")
  false

pub(crate) indent_of : &str -> usize -> &str
indent_of source start =
  head = &source[0..start]
  | head.rfind '\n' is Some at = &head[at + 1..head.len ()]
  | head.rfind '\n' is None    = head

pub(crate) binds : &Token -> bool
binds token =
  | &token.kind is TokenKind::Eq or TokenKind::ColonEq or TokenKind::Colon = true
  | _                                                                      = false

pub(crate) guard_statement : &str -> &[Token] -> usize -> Option (usize, usize, String)
guard_statement source tokens i =
  | !names (&tokens[i]) "guard" || !opens_statement tokens i =
    return None
  mut depth : i32 = 0
  mut tested      = None
  mut j           = i + 1
  loop
    | !(j < tokens.len ()) =
      break

    | &tokens[j].kind is TokenKind::Kw (Keyword::Is) && depth == 0 && tested.is_none ()                 =
      tested := Some j
    | &tokens[j].kind is TokenKind::Kw (Keyword::Else) && depth == 0                                    =
      is_at = tested?
      | is_at == i + 1 || j == is_at + 1 =
        return None
      scrutinee = &source[tokens[i + 1].span.0..tokens[is_at - 1].span.1]
      pattern   = &source[tokens[is_at + 1].span.0..tokens[j - 1].span.1]
      return Some (tokens[i].span.0, tokens[j].span.0, format! \-> "{pattern} = {scrutinee} ")
    | &tokens[j].kind is TokenKind::LParen or TokenKind::LBracket or TokenKind::LBrace                  =
      depth += 1
    | &tokens[j].kind is TokenKind::RParen or TokenKind::RBracket or TokenKind::RBrace                  =
      depth -= 1
    | &tokens[j].kind is TokenKind::Newline or TokenKind::Indent or TokenKind::Dedent or TokenKind::Eof =
      return None
    | _                                                                                                 = ()
    j += 1
  None
```

`unpiped` rewrites `x |> f` as an application of `f`, one pipeline per pass until none
is left, including inside string holes. `chain_start` finds where the left operand
begins.

```voltaic
pub unpiped : &str -> String
unpiped source =
  mut text   = source.to_string ()
  mut rounds = 0
  loop
    | rounds > 10000 =
      break
    rounds += 1
    Some next = unpiped_once $ &text else break
    text := next
  text

unpiped_once : &str -> Option String
unpiped_once source =
  Ok tokens = voltaic_lexer::lex source else return None
  pipe_among source $ &tokens

pipe_among : &str -> &[Token] -> Option String
pipe_among source tokens =
  mut i = 0
  loop
    | !(i < tokens.len ()) =
      break

    | i + 1 < tokens.len () && tokens[i].kind == TokenKind::Or && tokens[i + 1].kind == TokenKind::Gt && tokens[i].span.1 == tokens[i + 1].span.0 && pipe_edit source tokens i is Some done =
      return Some done

    | pipe_in_holes source (&tokens[i]) is Some done =
      return Some done
    i += 1
  None

pipe_in_holes : &str -> &Token -> Option String
pipe_in_holes source token =
  TokenKind::Str {
    parts,
    ..
  } = &token.kind else return None
  | !reads_in_place source token =
    return None
  mut walk = parts.iter ()
  loop
    Some part = walk.next () else break
    Some tokens = hole_tokens part else continue
    | pipe_among source ((closed tokens).as_slice ()) is Some done =
      return Some done
  None

pipe_edit : &str -> &[Token] -> usize -> Option String
pipe_edit source tokens i =
  after = tokens[i + 1].span.1
  rest  = source[after..source.len ()].trim_start_matches ' '
  | !rest.starts_with '.'    =
    return None
  | opens_statement tokens i =
    head  = source[0..tokens[i].span.0].trim_end ()
    stage = &source[tokens[i].span.0..source.len ()]
    return Some $ format! \-> "{head} {stage}"
  cut = source.len () - rest.len ()
  | !(i + 4 < tokens.len ()) || tokens[i + 2].kind != TokenKind::Dot =
    return None
  name_end = tokens[i + 3].span.1
  mut tail = source[cut..name_end].to_string ()
  | takes_no_arguments $ &tokens[i + 4] = tail.push_str " ()"
  tail.push_str (&source[name_end..source.len ()])
  from = tokens[chain_start tokens i].span.0
  head = &source[0..from]
  left = source[from..tokens[i].span.0].trim_end ()
  Some $ format! \-> "{head}({left}){tail}"

takes_no_arguments : &Token -> bool
takes_no_arguments token =
  | ends_line token                                                                                                                                              = true
  | &token.kind is TokenKind::RParen or TokenKind::RBracket or TokenKind::RBrace or TokenKind::Colon or TokenKind::Comma or TokenKind::Or or TokenKind::Question = true
  | _                                                                                                                                                            = names token "of"

chain_start : &[Token] -> usize -> usize
chain_start tokens i =
  mut depth = 0
  mut j     = i
  loop
    | j == 0 =
      break
    prev = &tokens[j - 1]

    | ends_line prev =
      break

    | depth == 0 && stops_operand prev =
      break

    | &prev.kind is TokenKind::RParen or TokenKind::RBracket or TokenKind::RBrace =
      depth += 1

    | &prev.kind is TokenKind::LParen or TokenKind::LBracket or TokenKind::LBrace =
      | depth == 0 =
        break
      depth -= 1
    j -= 1
  j

stops_operand : &Token -> bool
stops_operand token =
  | &token.kind is TokenKind::Eq or TokenKind::Arrow or TokenKind::FatArrow or TokenKind::Comma or TokenKind::Or or TokenKind::Kw _ = true
  | _                                                                                                                               = names token "if" || names token "case" || names token "of" || names token "while" || names token "until" || names token "guard" || names token "for"
```

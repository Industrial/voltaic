# `voltaic migrate --it`

`it_command` respells receiver equations that name their receiver `self` to use `it`,
the receiver's name in Voltaic. Like the other migrator passes, a file is rewritten only
when the result is canonical and builds to the same Rust, and an equation that already
binds `it` is left alone. It reports how many equations changed and why the rest were
kept.

```voltaic
@!voltaic::propagate

import voltaic_lexer::{Keyword, Token, TokenKind}

import crate::migrate_command::{compared, replace, settled}
import crate::receivers_command::ident_is

pub(crate) it_command : &[PathBuf] -> bool -> Result () String
it_command files dry_run =
  mut moved = 0
  mut changed = 0
  mut reasons : Vec String = Vec::new ()
  mut each = files.iter ()
  loop
    Some path = each.next () else break
    shown  = path.display ().to_string ()
    source = (std::fs::read_to_string path).map_err (\e -> format! \-> "error: cannot read {shown}: {e}")
    | it_one path (&source) dry_run is Ok result  =
      moved += result.0
      | result.0 > 0 =
        changed += 1
      reasons.extend result.1
    | it_one path (&source) dry_run is Err reason =
      println! \-> "{shown}: refused: {reason}"
      reasons.push $ format! \-> "file refused: {reason}"
  reasons.sort ()
  println! \-> "{moved} receiver equations respelled with `it` in {changed} files"
  mut at = 0
  loop
    Some reason = reasons.get at else break
    mut run = 0
    loop
      Some other = reasons.get (at + run) else break
      | other != reason =
        break
      run += 1
    println! \-> "kept: {reason}: {run}"
    at += run
  | dry_run = println! \-> "dry run: nothing was written"
  Ok ()
```

`it_one` respells one file: every equation at once when that passes the gate, and
otherwise one at a time, keeping those that pass.

```voltaic
it_one : &PathBuf -> &str -> bool -> Result (usize, Vec String) String
it_one path source dry_run =
  found = equations source
  mut left : Vec String = Vec::new ()
  mut wanted : Vec usize = Vec::new ()
  mut at = 0
  loop
    Some eq = found.get at else break
    | eq.captured = left.push $ format! \-> "`it` is already bound in `{eq.name}`"
    | _           = wanted.push at
    at += 1
  | wanted.is_empty () =
    return Ok (0, left)
  | !settled source    =
    return Err $ String::from "not a formatter fixpoint before the respell"
  mut allowed : Vec usize = Vec::new ()
  | gated path source (&found) (&wanted) is Ok _ = allowed.extend (wanted.clone ())
  | _                                            =
    mut pending = wanted.iter ()
    loop
      Some one = pending.next () else break
      mut trial = allowed.clone ()
      trial.push $ *one
      | gated path source (&found) (&trial) is Ok _    = allowed.push $ *one
      | gated path source (&found) (&trial) is Err why =
        name = found[*one].name.clone ()
        left.push $ format! \-> "respelling `{name}` is refused: {why}"
  | allowed.is_empty () =
    return Ok (0, left)
  migrated = (gated path source (&found) $ &allowed)?
  | !dry_run =
    (replace path (&migrated))?
    | (crate::sig_command::sidecar_path path).exists () = crate::sig_command::write_sidecar path
  Ok (allowed.len (), left)
```

An `Equation` is one receiver equation found in the source: its name, the edits that
respell it, and whether `it` is already bound in it. `gated` applies the chosen edits,
formats the result and compares its Rust with the original's, and `splice` applies edits
to a text.

```voltaic
data Equation
  name     String
  edits    (Vec (usize, usize, String))
  captured bool

gated : &std::path::Path -> &str -> &[Equation] -> &[usize] -> Result String String
gated path source found allowed =
  mut edits : Vec (usize, usize, String) = Vec::new ()
  mut each = allowed.iter ()
  loop
    Some at = each.next () else break
    edits.extend (found[*at].edits.clone ())
  spliced  = splice source $ &edits
  program  = (voltaic_parser::parse_source_accepting_self $ &spliced).map_err (\_ -> String::from "the rewritten source does not parse")
  migrated = voltaic_fmt::format (&program) (&spliced)
  | !settled (&migrated) =
    return Err $ String::from "the rewritten source is not a formatter fixpoint"
  note = (compared path source (&migrated))?
  | note.is_some () =
    return Err $ String::from "the generated Rust differs"
  Ok migrated

pub(crate) splice : &str -> &[(usize, usize, String)] -> String
splice source edits =
  mut out = String::new ()
  mut at  = 0
  mut each = edits.iter ()
  loop
    Some edit = each.next () else break
    | edit.0 < at =
      continue
    out.push_str (&source[at..edit.0])
    out.push_str (&edit.2)
    at := edit.1
  out.push_str (&source[at..source.len ()])
  out
```

`equations` lexes the source and finds each line that starts an equation with `self`
among its parameters. Its edits replace every `self` token, and every `{self` hole in a
string, from the head to the end of the equation. `head_at` skips a `pub` or
`pub(...)` before the name, and `string_edits` finds the holes.

```voltaic
equations : &str -> Vec Equation
equations source =
  mut found : Vec Equation = Vec::new ()
  Ok tokens = voltaic_lexer::lex source else return found
  mut i = 0
  loop
    | i >= tokens.len ()      =
      break
    | !opens_line (&tokens) i =
      i += 1
      continue
    mut j     = i
    mut depth = 0
    mut eq    = 0
    mut seen  = false
    loop
      | j >= tokens.len () || ends_line (&tokens[j])  =
        break
      | opens $ &tokens[j]                            =
        depth += 1
      | closes $ &tokens[j]                           =
        depth -= 1
      | tokens[j].kind == TokenKind::Eq && depth == 0 =
        eq := j
        seen := true
        break
      j += 1
    h = head_at (&tokens) i
    | !seen || h >= eq || !named (&tokens[h]) || !has_self (&tokens) h eq =
      i += 1
      continue
    indent = column source tokens[i].span.0
    mut edits : Vec (usize, usize, String) = Vec::new ()
    mut captured = false
    mut k = i
    loop
      | k >= tokens.len () || tokens[k].kind == TokenKind::Eof || k > eq && opens_line (&tokens) k && column source tokens[k].span.0 <= indent =
        break
      | ident_is (&tokens[k]) "self"                                                                                                           = edits.push (tokens[k].span.0, tokens[k].span.1, "it".to_string ())
      | &tokens[k].kind is TokenKind::Ident word && word == "it"                                                                               =
        captured := true
      | source[tokens[k].span.0..source.len ()].starts_with '"'                                                                                = edits.extend $ string_edits source tokens[k].span.0 tokens[k].span.1
      k += 1
    name =
      | &tokens[h].kind is TokenKind::Ident word = word.clone ()
      | _                                        = String::new ()
    found.push $ Equation {
      name,
      edits,
      captured,
    }
    i := k
  found

head_at : &[Token] -> usize -> usize
head_at tokens i =
  mut h = i
  | tokens[h].kind == TokenKind::Kw Keyword::Pub =
    h += 1
    | h < tokens.len () && tokens[h].kind == TokenKind::LParen =
      loop
        | h >= tokens.len () || tokens[h].kind == TokenKind::RParen =
          break
        h += 1
      h += 1
  h

pub(crate) string_edits : &str -> usize -> usize -> Vec (usize, usize, String)
string_edits source from to =
  mut out : Vec (usize, usize, String) = Vec::new ()
  text = &source[from..to]
  mut at = 0
  loop
    head = &text[at..text.len ()]
    Some found = head.find "{{self" else break
    start = at + found
    after = start + 5
    at := after
    tail = &text[after..text.len ()]
    | start > 0 && &text[start - 1..start] == "{{"                                  =
      continue
    | tail.chars ().next ().is_some_and (\c -> !(c.is_alphanumeric () || c == '_')) = out.push (from + start + 1, from + after, "it".to_string ())
  out
```

The token tests that read the layout: a name token, a span holding `self`, the tokens
that end or open a line, brackets, and the column of an offset.

```voltaic
pub(crate) named : &Token -> bool
named token =
  | &token.kind is TokenKind::Ident _ = true
  | _                                 = false

has_self : &[Token] -> usize -> usize -> bool
has_self tokens from to =
  mut j = from
  loop
    | j >= to                      =
      break
    | ident_is (&tokens[j]) "self" =
      return true
    j += 1
  false

structural : &Token -> bool
structural token =
  | &token.kind is TokenKind::Newline or TokenKind::Indent or TokenKind::Dedent = true
  | _                                                                           = false

pub(crate) ends_line : &Token -> bool
ends_line token =
  | &token.kind is TokenKind::Newline or TokenKind::Eof = true
  | _                                                   = structural token

pub(crate) opens_line : &[Token] -> usize -> bool
opens_line tokens i =
  | structural (&tokens[i]) || tokens[i].kind == TokenKind::Eof = false
  | i == 0                                                      = true
  | _                                                           = structural $ &tokens[i - 1]

pub(crate) opens : &Token -> bool
opens token =
  | &token.kind is TokenKind::LParen or TokenKind::LBracket or TokenKind::LBrace = true
  | _                                                                            = false

pub(crate) closes : &Token -> bool
closes token =
  | &token.kind is TokenKind::RParen or TokenKind::RBracket or TokenKind::RBrace = true
  | _                                                                            = false

pub(crate) column : &str -> usize -> usize
column source at =
  head = &source[0..at]
  | head.rfind '\n' is Some n = at - n - 1
  | _                         = at
```

# `voltaic migrate --receivers`

`receivers_command` drops a borrowed receiver from a member's signature, so
`current : &Self -> u32` becomes `current : u32`, and turns a member that takes its
receiver by value, or not first, back into a receiver equation. In a class it respells
the receiver as `Self`. Every respelling is kept only when the file is still canonical
and builds to the same Rust, and the others are reported with their reason. What the pass
is for is [`docs/MIGRATION.md`](<../../../docs/MIGRATION.md#self-is-no-longer-a-keyword-320>).

```voltaic
@!voltaic::propagate

import voltaic_lexer::{Keyword, Token, TokenKind}

import crate::it_command::{closes, column, ends_line, named, opens, opens_line, splice, string_edits}
import crate::members_command::members_compared
import crate::migrate_command::{replace, settled}

pub(crate) receivers_command : &[PathBuf] -> bool -> Result () String
receivers_command files dry_run =
  mut moved = 0
  mut changed = 0
  mut reasons : Vec String = Vec::new ()
  mut each = files.iter ()
  loop
    Some path = each.next () else break
    shown  = path.display ().to_string ()
    source = (std::fs::read_to_string path).map_err (\e -> format! \-> "error: cannot read {shown}: {e}")
    | receivers_one path (&source) dry_run is Ok result  =
      moved += result.0
      | result.0 > 0 =
        changed += 1
      reasons.extend result.1
    | receivers_one path (&source) dry_run is Err reason =
      println! \-> "{shown}: refused: {reason}"
      reasons.push $ format! \-> "file refused: {reason}"
  reasons.sort ()
  println! \-> "{moved} member receivers respelled in {changed} files"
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

A `Piece` is one member's respelling: its name, the short form of the edits, a plainer
fallback, and the reason it is refused, if it is.

```voltaic
data Piece
  name  String
  short (Vec (usize, usize, String))
  plain (Vec (usize, usize, String))
  why   (Option String)
```

`receivers_one` runs the class pass and then the data pass, and finishes with a wider
class pass over what is left. `remaining` is that last pass, and `classes_pass` applies
the class edits through the gate. `class_edits` finds each signature in a class whose
first argument is `self`, `&self` or `&mut self` followed by an arrow, and respells it
`Self`.

```voltaic
receivers_one : &PathBuf -> &str -> bool -> Result (usize, Vec String) String
receivers_one path source dry_run =
  classed = (classes_pass path source dry_run false)?
  | classed.0 > 0 && !dry_run =
    next = classed.1
    rest = (receivers_data path (&next) dry_run)?
    return Ok (classed.0 + rest.0 + (remaining path dry_run)?, rest.1)
  rest = (receivers_data path source dry_run)?
  Ok (classed.0 + rest.0 + (remaining path dry_run)?, rest.1)

remaining : &PathBuf -> bool -> Result usize String
remaining path dry_run =
  | dry_run =
    return Ok 0
  Ok after = std::fs::read_to_string path else return Ok 0
  done = (classes_pass path (&after) false true)?
  Ok done.0

classes_pass : &PathBuf -> &str -> bool -> bool -> Result (usize, String) String
classes_pass path source dry_run wide =
  edits = class_edits source wide
  | edits.is_empty () =
    return Ok (0, String::new ())
  | !settled source   =
    return Err $ String::from "not a formatter fixpoint before the respell"
  migrated = (gated path source $ &edits)?
  | !dry_run =
    (replace path (&migrated))?
    | (crate::sig_command::sidecar_path path).exists () = crate::sig_command::write_sidecar path
  Ok (edits.len (), migrated)

class_edits : &str -> bool -> Vec (usize, usize, String)
class_edits source wide =
  mut found : Vec (usize, usize, String) = Vec::new ()
  Ok tokens = voltaic_lexer::lex source else return found
  mut in_class = false
  mut i        = 0
  loop
    | i >= tokens.len ()      =
      break
    | !opens_line (&tokens) i =
      i += 1
      continue
    mut e = i
    loop
      | e >= tokens.len () || ends_line (&tokens[e]) =
        break
      e += 1
    | !wide && column source tokens[i].span.0 == 0 =
      in_class := tokens[i].kind == TokenKind::Kw Keyword::Class || tokens[i].kind == TokenKind::Kw Keyword::Pub && i + 1 < e && tokens[i + 1].kind == TokenKind::Kw Keyword::Class
    | in_class || wide                             =
      mut c     = i
      mut depth = 0
      mut colon = false
      loop
        | c >= e                                           =
          break
        | opens $ &tokens[c]                               =
          depth += 1
        | closes $ &tokens[c]                              =
          depth -= 1
        | tokens[c].kind == TokenKind::Eq && depth == 0    =
          break
        | tokens[c].kind == TokenKind::Colon && depth == 0 =
          colon := true
          break
        c += 1
      | colon && c > i && named (&tokens[c - 1]) && c + 3 < e =
        a = c + 1
        at =
          | ident_is (&tokens[a]) "self" && tokens[a + 1].kind == TokenKind::Arrow                                                                                             = a
          | tokens[a].kind == TokenKind::Amp && ident_is (&tokens[a + 1]) "self" && tokens[a + 2].kind == TokenKind::Arrow                                                     = a + 1
          | tokens[a].kind == TokenKind::Amp && tokens[a + 1].kind == TokenKind::Kw Keyword::Mut && ident_is (&tokens[a + 2]) "self" && tokens[a + 3].kind == TokenKind::Arrow = a + 2
          | _                                                                                                                                                                  = 0
        | at > 0 = found.push (tokens[at].span.0, tokens[at].span.1, String::from "Self")
    i := e + 1
  found
```

`receivers_data` respells the members of data blocks: all at once when the gate allows
it, otherwise one at a time, trying the short form and then the plain one. `gated`
applies edits, formats, and compares the generated Rust as `--members` does.

```voltaic
receivers_data : &PathBuf -> &str -> bool -> Result (usize, Vec String) String
receivers_data path source dry_run =
  found = pieces source
  mut left : Vec String = Vec::new ()
  mut wanted : Vec usize = Vec::new ()
  mut at = 0
  loop
    Some piece = found.get at else break
    | &piece.why is Some reason = left.push $ format! \-> "`{piece.name}`: {reason}"
    | _                         = wanted.push at
    at += 1
  | wanted.is_empty () =
    return Ok (0, left)
  | !settled source    =
    return Err $ String::from "not a formatter fixpoint before the respell"
  mut chosen : Vec (usize, usize, String) = Vec::new ()
  mut count = 0
  mut every : Vec (usize, usize, String) = Vec::new ()
  mut pending = wanted.iter ()
  loop
    Some one = pending.next () else break
    every.extend $ found[*one].short.clone ()
  | gated path source (&every) is Ok _ =
    chosen.extend every
    count := wanted.len ()
  | _                                  =
    mut walk = wanted.iter ()
    loop
      Some one = walk.next () else break
      mut trial = chosen.clone ()
      trial.extend $ found[*one].short.clone ()
      mut other = chosen.clone ()
      other.extend $ found[*one].plain.clone ()
      name = found[*one].name.clone ()
      | (gated path source $ &trial).is_ok () =
        chosen := trial
        count += 1
      | (gated path source $ &other).is_ok () =
        chosen := other
        count += 1
      | gated path source (&other) is Err why = left.push $ format! \-> "`{name}`: respelling is refused: {why}"
  | chosen.is_empty () =
    return Ok (0, left)
  migrated = (gated path source $ &chosen)?
  | !dry_run =
    (replace path (&migrated))?
    | (crate::sig_command::sidecar_path path).exists () = crate::sig_command::write_sidecar path
  Ok (count, left)

gated : &std::path::Path -> &str -> &[(usize, usize, String)] -> Result String String
gated path source edits =
  mut sorted = edits.to_vec ()
  sorted.sort_by_key (\e -> (e.0, e.1))
  spliced  = splice source (&sorted)
  program  = (voltaic_parser::parse_source_accepting_self $ &spliced).map_err (\_ -> String::from "the rewritten source does not parse")
  migrated = voltaic_fmt::format (&program) (&spliced)
  | !settled (&migrated) =
    return Err $ String::from "the rewritten source is not a formatter fixpoint"
  note = (members_compared path source (&migrated))?
  | note.is_some () =
    return Err $ String::from "the generated Rust differs"
  Ok migrated
```

A `Sig` is a member's signature as tokens: its name, whether it is public, the spans of
its arguments, which one is the receiver, and whether it is borrowed. `pieces` finds each
signature with its equations and builds a piece for it, or the reason it stays.
`signature` reads one.

```voltaic
data Sig
  name   String
  public bool
  chunks (Vec (usize, usize))
  recv   usize
  by_ref bool
  odd    bool

pieces : &str -> Vec Piece
pieces source =
  mut found : Vec Piece = Vec::new ()
  Ok tokens = voltaic_lexer::lex source else return found
  mut i = 0
  loop
    | i >= tokens.len ()      =
      break
    | !opens_line (&tokens) i =
      i += 1
      continue
    mut e = i
    loop
      | e >= tokens.len () || ends_line (&tokens[e]) =
        break
      e += 1
    | signature (&tokens) i e is Some sig = found.push $ piece source (&tokens) i e $ &sig
    i := e + 1
  found

signature : &[Token] -> usize -> usize -> Option Sig
signature tokens from to =
  mut c     = from
  mut depth = 0
  mut colon = false
  loop
    | c >= to                                          =
      break
    | opens $ &tokens[c]                               =
      depth += 1
    | closes $ &tokens[c]                              =
      depth -= 1
    | tokens[c].kind == TokenKind::Colon && depth == 0 =
      colon := true
      break
    c += 1
  | !colon || c == from || !named (&tokens[c - 1]) =
    return None
  public = c - 1 > from
  | public && tokens[from].kind != TokenKind::Kw Keyword::Pub =
    return None
  mut selfs = 0
  mut j = c + 1
  mut start = c + 1
  mut chunks : Vec (usize, usize) = Vec::new ()
  mut level = 0
  loop
    | j >= to                                          =
      break
    | opens $ &tokens[j]                               =
      level += 1
    | closes $ &tokens[j]                              =
      level -= 1
    | ident_is (&tokens[j]) "self"                     =
      selfs += 1
    | tokens[j].kind == TokenKind::Arrow && level == 0 =
      chunks.push (start, j)
      start := j + 1
    j += 1
  chunks.push (start, to)
  | selfs == 0 =
    return None
  name =
    | &tokens[c - 1].kind is TokenKind::Ident word = word.clone ()
    | _                                            = String::new ()
  mut recv   = chunks.len ()
  mut by_ref = false
  mut n      = 0
  loop
    | n + 1 >= chunks.len () =
      break
    a = chunks[n].0
    b = chunks[n].1
    | b - a == 1 && ident_is (&tokens[a]) "self"                                                                                                                                                                                   =
      recv := n
    | b - a == 2 && tokens[a].kind == TokenKind::Amp && ident_is (&tokens[a + 1]) "self" || b - a == 3 && tokens[a].kind == TokenKind::Amp && tokens[a + 1].kind == TokenKind::Kw Keyword::Mut && ident_is (&tokens[a + 2]) "self" =
      recv := n
      by_ref := true
    n += 1
  odd = recv == chunks.len () || selfs != 1
  Some (Sig {
    name,
    public,
    chunks,
    recv,
    by_ref,
    odd,
  })
```

`refused` is a piece that stays, and `piece` chooses between `ref_piece` and
`owned_piece` by how the receiver is taken. `equals`, `ident_is`, `units`, `body_end`,
`bound_elsewhere` and `method_next` read the equations that follow a signature.

```voltaic
refused : &str -> String -> Piece
refused name why = Piece {
  name = name.to_string (),
  short = Vec::new (),
  plain = Vec::new (),
  why = Some why,
}

piece : &str -> &[Token] -> usize -> usize -> &Sig -> Piece
piece source tokens from to sig =
  indent = column source tokens[from].span.0
  | sig.odd =
    return refused (&sig.name) $ String::from "the receiver is spelled in an unusual way"
  mut heads : Vec usize = Vec::new ()
  mut k = to
  loop
    | k >= tokens.len () || tokens[k].kind == TokenKind::Eof                                               =
      break
    | !opens_line tokens k || column source tokens[k].span.0 > indent                                      =
      k += 1
      continue
    | column source tokens[k].span.0 == indent && ident_is (&tokens[k]) (&sig.name) && equals tokens k > 0 =
      heads.push k
      k += 1
      continue
    break
  region = k
  | sig.by_ref =
    return ref_piece source tokens sig (&heads) region
  owned_piece source tokens from sig (&heads) region

equals : &[Token] -> usize -> usize
equals tokens from =
  mut j     = from
  mut depth = 0
  loop
    | j >= tokens.len () || ends_line (&tokens[j])  =
      return 0
    | opens $ &tokens[j]                            =
      depth += 1
    | closes $ &tokens[j]                           =
      depth -= 1
    | tokens[j].kind == TokenKind::Eq && depth == 0 =
      return j
    j += 1

pub(crate) ident_is : &Token -> &str -> bool
ident_is token text =
  | &token.kind is TokenKind::Ident word = word == text
  | _                                    = false

units : &[Token] -> usize -> usize -> Vec (usize, usize)
units tokens from to =
  mut out : Vec (usize, usize) = Vec::new ()
  mut j = from
  loop
    | j >= to =
      break
    mut end = j + 1
    | opens $ &tokens[j] =
      mut depth = 1
      loop
        | end >= to || depth == 0 =
          break
        | opens $ &tokens[end]    =
          depth += 1
        | closes $ &tokens[end]   =
          depth -= 1
        end += 1
    out.push (j, end)
    j := end
  out

body_end : &[usize] -> usize -> usize -> usize
body_end heads at region =
  | heads.get (at + 1) is Some next = *next
  | _                               = region

bound_elsewhere : &[Token] -> usize -> usize -> &str -> usize -> bool
bound_elsewhere tokens from to word skip =
  mut j = from
  loop
    | j >= to                                                                                     =
      break
    | j != skip && ident_is (&tokens[j]) word && !(j > 0 && tokens[j - 1].kind == TokenKind::Dot) =
      return true
    j += 1
  false

method_next : &[Token] -> usize -> bool
method_next tokens at =
  | at >= tokens.len ()                                                                                                                                 = false
  | &tokens[at].kind is TokenKind::Ident _ or TokenKind::Int _ or TokenKind::Float _ or TokenKind::Str { .. } or TokenKind::Char _ or TokenKind::LParen = true
  | _                                                                                                                                                   = false
```

`ref_piece` removes a borrowed receiver from the signature and drops it from each
equation's head, writing `it` for its uses. `line_start` is the start of an offset's
line.

```voltaic
ref_piece : &str -> &[Token] -> &Sig -> &[usize] -> usize -> Piece
ref_piece source tokens sig heads region =
  nargs = sig.chunks.len () - 1
  mut short : Vec (usize, usize, String) = Vec::new ()
  mut plain : Vec (usize, usize, String) = Vec::new ()
  a = sig.chunks[sig.recv].0
  b = sig.chunks[sig.recv + 1].0
  cut = (tokens[a].span.0, tokens[b].span.0, String::new ())
  short.push (cut.clone ())
  plain.push cut
  mut at = 0
  loop
    Some head = heads.get at else break
    end      = body_end heads at region
    q        = equals tokens $ *head
    params   = units tokens (*head + 1) q
    explicit = params.len () == nargs
    | !explicit && params.len () + 1 != nargs =
      return refused (&sig.name) $ String::from "the parameters do not match the signature"
    mut skip = tokens.len ()
    | explicit =
      u = params[sig.recv]
      | u.1 - u.0 != 1 || !(ident_is (&tokens[u.0]) "self" || ident_is (&tokens[u.0]) "it" || ident_is (&tokens[u.0]) "_") =
        return refused (&sig.name) $ String::from "the receiver is named otherwise"
      skip := u.0
      stop =
        | sig.recv + 1 < params.len () = tokens[params[sig.recv + 1].0].span.0
        | _                            = tokens[q].span.0
      drop = (tokens[u.0].span.0, stop, String::new ())
      short.push (drop.clone ())
      plain.push drop
    mut used = false
    mut j    = q + 1
    loop
      | j >= end                                                =
        break
      | ident_is (&tokens[j]) "self"                            =
        used := true
        plain.push (tokens[j].span.0, tokens[j].span.1, "it".to_string ())
        | j + 2 < tokens.len () && tokens[j + 1].kind == TokenKind::Dot && &tokens[j + 2].kind is TokenKind::Ident field && !method_next tokens (j + 3) && !bound_elsewhere tokens (*head) end field (j + 2) = short.push (tokens[j].span.0, tokens[j + 2].span.0, String::new ())
        | _                                                                                                                                                                                                  = short.push (tokens[j].span.0, tokens[j].span.1, "it".to_string ())
      | source[tokens[j].span.0..source.len ()].starts_with '"' =
        found = string_edits source tokens[j].span.0 tokens[j].span.1
        | !found.is_empty () =
          used := true
        short.extend (found.clone ())
        plain.extend found
      j += 1
    | used && bound_elsewhere tokens (*head + 1) end "it" skip && !(explicit && ident_is (&tokens[skip]) "it") =
      return refused (&sig.name) $ String::from "`it` is already bound"
    at += 1
  Piece {
    name = sig.name.clone (),
    short,
    plain,
    why = None,
  }

line_start : &str -> usize -> usize
line_start source at =
  | source[0..at].rfind '\n' is Some n = n + 1
  | _                                  = 0
```

`owned_piece` turns a member that takes its receiver by value into a receiver equation.
It refuses a public member, a member outside a plain `data` block, and one whose fields
a local would hide, which `hides` checks.

```voltaic
owned_piece : &str -> &[Token] -> usize -> &Sig -> &[usize] -> usize -> Piece
owned_piece source tokens from sig heads region =
  nargs  = sig.chunks.len () - 1
  indent = column source tokens[from].span.0
  | sig.public  =
    return refused (&sig.name) $ String::from "an owned receiver on a pub member stays"
  | indent != 2 =
    return refused (&sig.name) $ String::from "an owned receiver outside a plain data block stays"
  mut top = from
  loop
    | top == 0 || opens_line tokens top && column source tokens[top].span.0 == 0 =
      break
    top -= 1
  | tokens[top].kind != TokenKind::Kw Keyword::Data || top + 2 >= tokens.len () || !ends_line (&tokens[top + 2]) =
    return refused (&sig.name) $ String::from "an owned receiver outside a plain data block stays"
  ty =
    | &tokens[top + 1].kind is TokenKind::Ident word = word.clone ()
    | _                                              = String::new ()
  | ty.is_empty () =
    return refused (&sig.name) $ String::from "the type is not a plain name"
  mut item = region
  loop
    | item >= tokens.len () || tokens[item].kind == TokenKind::Eof || opens_line tokens item && column source tokens[item].span.0 == 0 =
      break
    item += 1
  item_at =
    | item < tokens.len () && tokens[item].kind != TokenKind::Eof = line_start source tokens[item].span.0
    | _                                                           = source.len ()
  region_at =
    | region < tokens.len () && tokens[region].kind != TokenKind::Eof = line_start source tokens[region].span.0
    | _                                                               = source.len ()
  begin = line_start source tokens[from].span.0
  mut fields : Vec String = Vec::new ()
  mut f = top + 1
  loop
    | f >= item                                                  =
      break
    | opens_line tokens f && column source tokens[f].span.0 == 2 =
      mut g = f
      | tokens[g].kind == TokenKind::Kw Keyword::Pub =
        g += 1
      mut plain_field = true
      mut h           = g
      loop
        | h >= tokens.len () || ends_line (&tokens[h])                          =
          break
        | tokens[h].kind == TokenKind::Colon || tokens[h].kind == TokenKind::Eq =
          plain_field := false
        h += 1
      | plain_field && &tokens[g].kind is TokenKind::Ident word = fields.push $ word.clone ()
    f += 1
  mut local : Vec (usize, usize, String) = Vec::new ()
  recv_chunk = sig.chunks[sig.recv]
  local.push (tokens[recv_chunk.0].span.0 - begin, tokens[recv_chunk.0].span.1 - begin, ty.clone ())
  mut at = 0
  loop
    Some head = heads.get at else break
    end      = body_end heads at region
    q        = equals tokens $ *head
    params   = units tokens (*head + 1) q
    explicit = params.len () == nargs
    | !explicit && params.len () + 1 != nargs =
      return refused (&sig.name) $ String::from "the parameters do not match the signature"
    mut skip = tokens.len ()
    receiver = format! \-> "(it {ty})"
    | explicit =
      u = params[sig.recv]
      | u.1 - u.0 != 1 || !(ident_is (&tokens[u.0]) "self" || ident_is (&tokens[u.0]) "it") =
        return refused (&sig.name) $ String::from "the receiver is named otherwise"
      skip := u.0
      local.push (tokens[u.0].span.0 - begin, tokens[u.0].span.1 - begin, receiver)
    | _        =
      place =
        | sig.recv < params.len () = tokens[params[sig.recv].0].span.0
        | _                        = tokens[q].span.0
      local.push (place - begin, place - begin, format! \-> "{receiver} ")
    mut j = q + 1
    loop
      | j >= end                                                                                                                                                                                                                                                             =
        break
      | ident_is (&tokens[j]) "self"                                                                                                                                                                                                                                         = local.push (tokens[j].span.0 - begin, tokens[j].span.1 - begin, "it".to_string ())
      | &tokens[j].kind is TokenKind::Ident word && fields.contains (&word.clone ()) && !explicit && !(tokens[j - 1].kind == TokenKind::Dot) && !(tokens[j + 1].kind == TokenKind::Eq || tokens[j + 1].kind == TokenKind::ColonEq || tokens[j + 1].kind == TokenKind::Colon) = local.push (tokens[j].span.0 - begin, tokens[j].span.0 - begin, "it.".to_string ())
      | source[tokens[j].span.0..source.len ()].starts_with '"'                                                                                                                                                                                                              =
        found = string_edits source tokens[j].span.0 tokens[j].span.1
        mut each = found.iter ()
        loop
          Some one = each.next () else break
          local.push (one.0 - begin, one.1 - begin, one.2.clone ())
      j += 1
    | !explicit && hides tokens (*head + 1) q (&fields)                                                =
      return refused (&sig.name) $ String::from "a parameter hides a field"
    | bound_elsewhere tokens (*head + 1) end "it" skip && !(explicit && ident_is (&tokens[skip]) "it") =
      return refused (&sig.name) $ String::from "`it` is already bound"
    at += 1
  text      = splice (&source[begin..region_at]) (&local)
  mut moved = String::from "\n"
  mut each = text.lines ()
  loop
    Some line = each.next () else break
    | line.starts_with "  " = moved.push_str (&line[2..line.len ()])
    | _                     = moved.push_str line
    moved.push '\n'
  edits : Vec (usize, usize, String) = Vec::from ([(begin, region_at, String::new ()), (item_at, item_at, moved)])
  Piece {
    name = sig.name.clone (),
    short = edits.clone (),
    plain = edits,
    why = None,
  }

hides : &[Token] -> usize -> usize -> &[String] -> bool
hides tokens from to fields =
  mut j = from
  loop
    | j >= to                                                                      =
      break
    | &tokens[j].kind is TokenKind::Ident word && fields.contains (&word.clone ()) =
      return true
    j += 1
  false
```

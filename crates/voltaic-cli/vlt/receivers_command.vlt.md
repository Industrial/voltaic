# `voltaic migrate --receivers`

`receivers_command` drops a borrowed receiver from a member's signature, so
`current : &Self -> u32` becomes `current : u32`, and turns a member that takes its
receiver by value, or not first, back into a receiver equation. In a class it respells
the receiver as `Self`. Every respelling is kept only when the file is still canonical
and builds to the same Rust, and the others are reported with their reason. What the pass
is for is [`docs/MIGRATION.md`](<../../../docs/MIGRATION.md#self-is-no-longer-a-keyword-320>).

```voltaic
import voltaic_lexer.{Keyword, Token, TokenKind}

import crate.it_command.{closes, column, ends_line, named, opens, opens_line, splice, string_edits}
import crate.members_command.members_compared
import crate.migrate_command.{replace, settled}

pub(crate) receivers_command : &[PathBuf] -> bool -> Result () String
receivers_command files dry_run =
  moved = 0
  changed = 0
  reasons : Vec String = Vec.new!
  each = files.iter!
  loop
    Some path = each.next! else break
    shown  = path.display!.to_string!
    source = (std.fs.read_to_string path).map_err (e -> format "error: cannot read {shown}: {e}")
    | receivers_one path (&source) dry_run is Ok result  =
      moved += result.0
      | result.0 > 0 =
        changed += 1
      reasons.extend result.1
    | receivers_one path (&source) dry_run is Err reason =
      print "{shown}: refused: {reason}"
      reasons.push $ format "file refused: {reason}"
  reasons.sort!
  print "{moved} member receivers respelled in {changed} files"
  at = 0
  loop
    Some reason = reasons.get at else break
    mut run = 0
    loop
      Some other = reasons.get (at + run) else break
      | other != reason =
        break
      run += 1
    print "kept: {reason}: {run}"
    at += run
  | dry_run = print "dry run: nothing was written"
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
  classed = classes_pass path source dry_run false
  | classed.0 > 0 and not dry_run =
    next = classed.1
    rest = receivers_data path (&next) dry_run
    Ok (classed.0 + rest.0 + remaining path dry_run, rest.1)
  | _                             =
    rest = receivers_data path source dry_run
    Ok (classed.0 + rest.0 + remaining path dry_run, rest.1)

remaining : &PathBuf -> bool -> Result usize String
remaining path dry_run =
  | dry_run = Ok 0
  | _       =
    | std.fs.read_to_string path is Ok after =
      done = classes_pass path (&after) false true
      Ok done.0
    | _                                      = Ok 0

classes_pass : &PathBuf -> &str -> bool -> bool -> Result (usize, String) String
classes_pass path source dry_run wide =
  edits = class_edits source wide
  | edits.is_empty!    = Ok (0, String.new!)
  | not settled source = Err $ String.from "not a formatter fixpoint before the respell"
  | _                  =
    migrated = gated path source $ edits
    | not dry_run =
      (replace path (&migrated))?
      | (crate.sig_command.sidecar_path path).exists! = crate.sig_command.write_sidecar path
    Ok (edits.len!, migrated)

class_edits : &str -> bool -> Vec (usize, usize, String)
class_edits source wide =
  found : Vec (usize, usize, String) = Vec.new!
  | (voltaic_lexer.lex source).map (lexed -> voltaic_parser.contextual_keywords $ &lexed) is Ok tokens =
    in_class = false
    i        = 0
    loop
      | i >= tokens.len!           =
        break
      | not opens_line (&tokens) i =
        i += 1
        ()
      | _                          =
        mut e = i
        loop
          | e >= tokens.len! or ends_line (&tokens[e]) =
            break
          e += 1
        | not wide and column source tokens[i].span.0 == 0 =
          in_class = tokens[i].kind == TokenKind.Kw Keyword.Class or tokens[i].kind == TokenKind.Kw Keyword.Pub and i + 1 < e and tokens[i + 1].kind == TokenKind.Kw Keyword.Class
        | in_class or wide                                 =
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
            | tokens[c].kind == TokenKind.Eq and depth == 0    =
              break
            | tokens[c].kind == TokenKind.Colon and depth == 0 =
              colon = true
              break
            c += 1
          | colon and c > i and named (&tokens[c - 1]) and c + 3 < e =
            a = c + 1
            at =
              | ident_is (&tokens[a]) "self" and tokens[a + 1].kind == TokenKind.Arrow                                                                                            = a
              | tokens[a].kind == TokenKind.Amp and ident_is (&tokens[a + 1]) "self" and tokens[a + 2].kind == TokenKind.Arrow                                                    = a + 1
              | tokens[a].kind == TokenKind.Amp and tokens[a + 1].kind == TokenKind.Kw Keyword.Mut and ident_is (&tokens[a + 2]) "self" and tokens[a + 3].kind == TokenKind.Arrow = a + 2
              | _                                                                                                                                                                 = 0
            | at > 0 = found.push (tokens[at].span.0, tokens[at].span.1, String.from "Self")
        i = e + 1
    found
  | _                                                                                                  = found
```

`receivers_data` respells the members of data blocks: all at once when the gate allows
it, otherwise one at a time, trying the short form and then the plain one. `gated`
applies edits, formats, and compares the generated Rust as `--members` does.

```voltaic
receivers_data : &PathBuf -> &str -> bool -> Result (usize, Vec String) String
receivers_data path source dry_run =
  found = pieces source
  left : Vec String = Vec.new!
  wanted : Vec usize = Vec.new!
  at = 0
  loop
    Some piece = found.get at else break
    | &piece.why is Some reason = left.push $ format "`{piece.name}`: {reason}"
    | _                         = wanted.push at
    at += 1
  | wanted.is_empty!   = Ok (0, left)
  | not settled source = Err $ String.from "not a formatter fixpoint before the respell"
  | _                  =
    chosen : Vec (usize, usize, String) = Vec.new!
    count = 0
    every : Vec (usize, usize, String) = Vec.new!
    pending = wanted.iter!
    loop
      Some one = pending.next! else break
      every.extend $ found[*one].short.clone!
    | gated path source every is Ok _ =
      chosen.extend every
      count = wanted.len!
    | _                               =
      walk = wanted.iter!
      loop
        Some one = walk.next! else break
        mut trial = chosen.clone!
        trial.extend $ found[*one].short.clone!
        mut other = chosen.clone!
        other.extend $ found[*one].plain.clone!
        name = found[*one].name.clone!
        | (gated path source $ &trial).is_ok!   =
          chosen = trial
          count += 1
        | (gated path source $ &other).is_ok!   =
          chosen = other
          count += 1
        | gated path source (&other) is Err why = left.push $ format "`{name}`: respelling is refused: {why}"
    | chosen.is_empty! = Ok (0, left)
    | _                =
      migrated = gated path source $ chosen
      | not dry_run =
        (replace path (&migrated))?
        | (crate.sig_command.sidecar_path path).exists! = crate.sig_command.write_sidecar path
      Ok (count, left)

gated : &std.path.Path -> &str -> &[(usize, usize, String)] -> Result String String
gated path source edits =
  mut sorted = edits.to_vec!
  sorted.sort_by_key (e -> (e.0, e.1))
  spliced  = splice source (&sorted)
  program  = (voltaic_parser.parse_source_accepting_self $ &spliced).map_err (_ -> String.from "the rewritten source does not parse")
  migrated = voltaic_fmt.format (&program) (&spliced)
  | not settled (&migrated) = Err $ String.from "the rewritten source is not a formatter fixpoint"
  | _                       =
    note = members_compared path source (&migrated)
    | note.is_some! = Err $ String.from "the generated Rust differs"
    | _             = Ok migrated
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
  found : Vec Piece = Vec.new!
  | (voltaic_lexer.lex source).map (lexed -> voltaic_parser.contextual_keywords $ &lexed) is Ok tokens =
    i = 0
    loop
      | i >= tokens.len!           =
        break
      | not opens_line (&tokens) i =
        i += 1
        ()
      | _                          =
        mut e = i
        loop
          | e >= tokens.len! or ends_line (&tokens[e]) =
            break
          e += 1
        | signature (&tokens) i e is Some sig = found.push $ piece source (&tokens) i e $ &sig
        i = e + 1
    found
  | _                                                                                                  = found

signature : &[Token] -> usize -> usize -> Option Sig
signature tokens from to =
  c     = from
  depth = 0
  colon = false
  loop
    | c >= to                                          =
      break
    | opens $ &tokens[c]                               =
      depth += 1
    | closes $ &tokens[c]                              =
      depth -= 1
    | tokens[c].kind == TokenKind.Colon and depth == 0 =
      colon = true
      break
    c += 1
  | not colon or c == from or not named (&tokens[c - 1]) = None
  | _                                                    =
    public = c - 1 > from
    | public and tokens[from].kind != TokenKind.Kw Keyword.Pub = None
    | _                                                        =
      selfs = 0
      j = c + 1
      start = c + 1
      chunks : Vec (usize, usize) = Vec.new!
      level = 0
      loop
        | j >= to                                          =
          break
        | opens $ &tokens[j]                               =
          level += 1
        | closes $ &tokens[j]                              =
          level -= 1
        | ident_is (&tokens[j]) "self"                     =
          selfs += 1
        | tokens[j].kind == TokenKind.Arrow and level == 0 =
          chunks.push (start, j)
          start = j + 1
        j += 1
      chunks.push (start, to)
      | selfs == 0 = None
      | _          =
        name =
          | &tokens[c - 1].kind is TokenKind.Ident word = word.clone!
          | _                                           = String.new!
        recv   = chunks.len!
        by_ref = false
        n      = 0
        loop
          | n + 1 >= chunks.len! =
            break
          a = chunks[n].0
          b = chunks[n].1
          | b - a == 1 and ident_is (&tokens[a]) "self"                                                                                                                                                                                   =
            recv = n
          | b - a == 2 and tokens[a].kind == TokenKind.Amp and ident_is (&tokens[a + 1]) "self" or b - a == 3 and tokens[a].kind == TokenKind.Amp and tokens[a + 1].kind == TokenKind.Kw Keyword.Mut and ident_is (&tokens[a + 2]) "self" =
            recv   = n
            by_ref = true
          n += 1
        odd = recv == chunks.len! or selfs != 1
        Some (Sig name: name public: public chunks: chunks recv: recv by_ref: by_ref odd: odd)
```

`refused` is a piece that stays, and `piece` chooses between `ref_piece` and
`owned_piece` by how the receiver is taken. `equals` (with `nesting` and `depth_step`), `ident_is`,
`units`, `body_end`, `bound_elsewhere` and `method_next` read the equations that follow a
signature.

```voltaic
refused : &str -> String -> Piece
refused name why = Piece
  name: name.to_string!
  short: Vec.new!
  plain: Vec.new!
  why: Some why

piece : &str -> &[Token] -> usize -> usize -> &Sig -> Piece
piece source tokens from to sig =
  indent = column source tokens[from].span.0
  | sig.odd = refused (&sig.name) $ String.from "the receiver is spelled in an unusual way"
  | _       =
    heads : Vec usize = Vec.new!
    k = to
    loop
      | k >= tokens.len! or tokens[k].kind == TokenKind.Eof                                                    =
        break
      | not opens_line tokens k or column source tokens[k].span.0 > indent                                     =
        k += 1
        ()
      | column source tokens[k].span.0 == indent and ident_is (&tokens[k]) (&sig.name) and equals tokens k > 0 =
        heads.push k
        k += 1
        ()
      | _                                                                                                      =
        break
    region = k
    | sig.by_ref = ref_piece source tokens sig heads region
    | _          = owned_piece source tokens from sig heads region

equals : &[Token] -> usize -> usize
equals tokens from =
  end =
    | (from..tokens.len!).position (j -> ends_line $ &tokens[j]) is Some k = from + k
    | _                                                                    = tokens.len!
  | (from..end).position (j -> tokens[j].kind == TokenKind.Eq and nesting (&tokens[from..j]) == 0) is Some k = from + k
  | _                                                                                                        = 0

nesting : &[Token] -> i32
nesting tokens = (tokens.iter!.map (token -> depth_step token)).sum!

depth_step : &Token -> i32
depth_step token =
  | opens token  = 1
  | closes token = -1
  | _            = 0

pub(crate) ident_is : &Token -> &str -> bool
ident_is token text =
  | &token.kind is TokenKind.Ident word = word == text
  | _                                   = false

units : &[Token] -> usize -> usize -> Vec (usize, usize)
units tokens from to =
  out : Vec (usize, usize) = Vec.new!
  j = from
  loop
    | j >= to =
      break
    mut end = j + 1
    | opens $ &tokens[j] =
      mut depth = 1
      loop
        | end >= to or depth == 0 =
          break
        | opens $ &tokens[end]    =
          depth += 1
        | closes $ &tokens[end]   =
          depth -= 1
        end += 1
    out.push (j, end)
    j = end
  out

body_end : &[usize] -> usize -> usize -> usize
body_end heads at region =
  | heads.get (at + 1) is Some next = *next
  | _                               = region

bound_elsewhere : &[Token] -> usize -> usize -> &str -> usize -> bool
bound_elsewhere tokens from to word skip = (from..to).any (j -> j != skip and ident_is (&tokens[j]) word and not (j > 0 and tokens[j - 1].kind == TokenKind.Dot))

method_next : &[Token] -> usize -> bool
method_next tokens at =
  | at >= tokens.len!                                                                                                                             = false
  | &tokens[at].kind is TokenKind.Ident _ or TokenKind.Int _ or TokenKind.Float _ or TokenKind.Str { .. } or TokenKind.Char _ or TokenKind.LParen = true
  | _                                                                                                                                             = false
```

`ref_piece` removes a borrowed receiver from the signature and drops it from each
equation's head, writing `it` for its uses; `ref_head` makes one equation's edits, or the
reason it stays, and `receiver_named` checks how an equation names its receiver.
`line_start` is the start of an offset's line.

```voltaic
ref_piece : &str -> &[Token] -> &Sig -> &[usize] -> usize -> Piece
ref_piece source tokens sig heads region =
  a = sig.chunks[sig.recv].0
  b = sig.chunks[sig.recv + 1].0
  cut = (tokens[a].span.0, tokens[b].span.0, String.new!)
  each : Result (Vec (Vec (usize, usize, String), Vec (usize, usize, String))) String = ((0..heads.len!).map (at -> ref_head source tokens sig heads region at)).collect!
  | each is Err reason = refused (&sig.name) reason
  | each is Ok parts   =
    short : Vec (usize, usize, String) = vec $ cut.clone!
    plain : Vec (usize, usize, String) = vec cut
    walk = parts.into_iter!
    loop
      Some part = walk.next! else break
      short.extend part.0
      plain.extend part.1
    Piece name: sig.name.clone! short: short plain: plain why: None

ref_head : &str -> &[Token] -> &Sig -> &[usize] -> usize -> usize -> Result (Vec (usize, usize, String), Vec (usize, usize, String)) String
ref_head source tokens sig heads region at =
  nargs    = sig.chunks.len! - 1
  head     = heads[at]
  end      = body_end heads at region
  q        = equals tokens head
  params   = units tokens (head + 1) q
  explicit = params.len! == nargs
  | not explicit and params.len! + 1 != nargs                    = Err $ String.from "the parameters do not match the signature"
  | explicit and not receiver_named tokens params[sig.recv] true = Err $ String.from "the receiver is named otherwise"
  | _                                                            =
    short : Vec (usize, usize, String) = Vec.new!
    plain : Vec (usize, usize, String) = Vec.new!
    skip =
      | explicit = params[sig.recv].0
      | _        = tokens.len!
    | explicit =
      u = params[sig.recv]
      stop =
        | sig.recv + 1 < params.len! = tokens[params[sig.recv + 1].0].span.0
        | _                          = tokens[q].span.0
      drop = (tokens[u.0].span.0, stop, String.new!)
      short.push drop.clone!
      plain.push drop
    mut used = false
    mut j    = q + 1
    loop
      | j >= end                                              =
        break
      | ident_is (&tokens[j]) "self"                          =
        used = true
        plain.push (tokens[j].span.0, tokens[j].span.1, "it".to_string!)
        | j + 2 < tokens.len! and tokens[j + 1].kind == TokenKind.Dot and &tokens[j + 2].kind is TokenKind.Ident field and not method_next tokens (j + 3) and not bound_elsewhere tokens head end field (j + 2) = short.push (tokens[j].span.0, tokens[j + 2].span.0, String.new!)
        | _                                                                                                                                                                                                     = short.push (tokens[j].span.0, tokens[j].span.1, "it".to_string!)
      | source[tokens[j].span.0..source.len!].starts_with '"' =
        found = string_edits source tokens[j].span.0 tokens[j].span.1
        | not found.is_empty! =
          used = true
        short.extend found.clone!
        plain.extend found
      j += 1
    | used and bound_elsewhere tokens (head + 1) end "it" skip and not (explicit and ident_is (&tokens[skip]) "it") = Err $ String.from "`it` is already bound"
    | _                                                                                                             = Ok (short, plain)

receiver_named : &[Token] -> (usize, usize) -> bool -> bool
receiver_named tokens u blank = u.1 - u.0 == 1 and (ident_is (&tokens[u.0]) "self" or ident_is (&tokens[u.0]) "it" or blank and ident_is (&tokens[u.0]) "_")

line_start : &str -> usize -> usize
line_start source at =
  | source[0..at].rfind '\n' is Some n = n + 1
  | _                                  = 0
```

`owned_piece` turns a member that takes its receiver by value into a receiver equation,
with `owned_head` making one equation's edits. It refuses a public member, a member
outside a plain `data` block, and one whose fields a local would hide, which `hides` and
`field_named` check.

```voltaic
owned_piece : &str -> &[Token] -> usize -> &Sig -> &[usize] -> usize -> Piece
owned_piece source tokens from sig heads region =
  indent = column source tokens[from].span.0
  | sig.public  = refused (&sig.name) $ String.from "an owned receiver on a pub member stays"
  | indent != 2 = refused (&sig.name) $ String.from "an owned receiver outside a plain data block stays"
  | _           =
    top = from
    loop
      | top == 0 or opens_line tokens top and column source tokens[top].span.0 == 0 =
        break
      top -= 1
    | tokens[top].kind != TokenKind.Kw Keyword.Data or top + 2 >= tokens.len! or not ends_line (&tokens[top + 2]) = refused (&sig.name) $ String.from "an owned receiver outside a plain data block stays"
    | _                                                                                                           =
      ty =
        | &tokens[top + 1].kind is TokenKind.Ident word = word.clone!
        | _                                             = String.new!
      | ty.is_empty! = refused (&sig.name) $ String.from "the type is not a plain name"
      | _            =
        item = region
        loop
          | item >= tokens.len! or tokens[item].kind == TokenKind.Eof or opens_line tokens item and column source tokens[item].span.0 == 0 =
            break
          item += 1
        item_at =
          | item < tokens.len! and tokens[item].kind != TokenKind.Eof = line_start source tokens[item].span.0
          | _                                                         = source.len!
        region_at =
          | region < tokens.len! and tokens[region].kind != TokenKind.Eof = line_start source tokens[region].span.0
          | _                                                             = source.len!
        begin = line_start source tokens[from].span.0
        fields : Vec String = Vec.new!
        f = top + 1
        loop
          | f >= item                                                   =
            break
          | opens_line tokens f and column source tokens[f].span.0 == 2 =
            mut g = f
            | tokens[g].kind == TokenKind.Kw Keyword.Pub =
              g += 1
            mut plain_field = true
            mut h           = g
            loop
              | h >= tokens.len! or ends_line (&tokens[h])                          =
                break
              | tokens[h].kind == TokenKind.Colon or tokens[h].kind == TokenKind.Eq =
                plain_field = false
              h += 1
            | plain_field and &tokens[g].kind is TokenKind.Ident word = fields.push $ word.clone!
          f += 1
        each : Result (Vec (Vec (usize, usize, String))) String = ((0..heads.len!).map (at -> owned_head source tokens sig heads region at begin (&ty) fields.as_slice!)).collect!
        | each is Err reason = refused (&sig.name) reason
        | each is Ok parts   =
          recv_chunk = sig.chunks[sig.recv]
          local : Vec (usize, usize, String) = vec (tokens[recv_chunk.0].span.0 - begin, tokens[recv_chunk.0].span.1 - begin, ty.clone!)
          walk = parts.into_iter!
          loop
            Some part = walk.next! else break
            local.extend part
          text  = splice (&source[begin..region_at]) local
          moved = String.from "\n"
          rows = text.lines!
          loop
            Some line = rows.next! else break
            | line.starts_with "  " = moved.push_str (&line[2..line.len!])
            | _                     = moved.push_str line
            moved.push '\n'
          edits : Vec (usize, usize, String) = Vec.from ([(begin, region_at, String.new!), (item_at, item_at, moved)])
          Piece name: sig.name.clone! short: edits.clone! plain: edits why: None

owned_head : &str -> &[Token] -> &Sig -> &[usize] -> usize -> usize -> usize -> &str -> &[String] -> Result (Vec (usize, usize, String)) String
owned_head source tokens sig heads region at begin ty fields =
  nargs    = sig.chunks.len! - 1
  head     = heads[at]
  end      = body_end heads at region
  q        = equals tokens head
  params   = units tokens (head + 1) q
  explicit = params.len! == nargs
  | not explicit and params.len! + 1 != nargs                     = Err $ String.from "the parameters do not match the signature"
  | explicit and not receiver_named tokens params[sig.recv] false = Err $ String.from "the receiver is named otherwise"
  | _                                                             =
    local : Vec (usize, usize, String) = Vec.new!
    receiver = format "(it {ty})"
    skip =
      | explicit = params[sig.recv].0
      | _        = tokens.len!
    | explicit =
      u = params[sig.recv]
      local.push (tokens[u.0].span.0 - begin, tokens[u.0].span.1 - begin, receiver)
    | _        =
      place =
        | sig.recv < params.len! = tokens[params[sig.recv].0].span.0
        | _                      = tokens[q].span.0
      local.push (place - begin, place - begin, format "{receiver} ")
    mut j = q + 1
    loop
      | j >= end                                                                                                                                                                                                                                                                   =
        break
      | ident_is (&tokens[j]) "self"                                                                                                                                                                                                                                               = local.push (tokens[j].span.0 - begin, tokens[j].span.1 - begin, "it".to_string!)
      | &tokens[j].kind is TokenKind.Ident word and fields.contains (&word.clone!) and not explicit and not (tokens[j - 1].kind == TokenKind.Dot) and not (tokens[j + 1].kind == TokenKind.Eq or tokens[j + 1].kind == TokenKind.ColonEq or tokens[j + 1].kind == TokenKind.Colon) = local.push (tokens[j].span.0 - begin, tokens[j].span.0 - begin, "it.".to_string!)
      | source[tokens[j].span.0..source.len!].starts_with '"'                                                                                                                                                                                                                      =
        found = string_edits source tokens[j].span.0 tokens[j].span.1
        each = found.iter!
        loop
          Some one = each.next! else break
          local.push (one.0 - begin, one.1 - begin, one.2.clone!)
      j += 1
    | not explicit and hides tokens (head + 1) q fields                                                    = Err $ String.from "a parameter hides a field"
    | bound_elsewhere tokens (head + 1) end "it" skip and not (explicit and ident_is (&tokens[skip]) "it") = Err $ String.from "`it` is already bound"
    | _                                                                                                    = Ok local

hides : &[Token] -> usize -> usize -> &[String] -> bool
hides tokens from to fields = (from..to).any (j -> field_named (&tokens[j]) fields)

field_named : &Token -> &[String] -> bool
field_named token fields =
  | &token.kind is TokenKind.Ident word = fields.contains (&word.clone!)
  | _                                   = false
```

# Members inside a record

A `data` declaration may hold a class's members under the class name, indented inside the
record, and its own methods, which read the fields by name and the record as `it`. The
parser rewrites each such member's tokens into an ordinary instance member or method
before parsing it, so the rest of the compiler sees what it would have seen written out.
`class_line` recognises a class name opening an indented block.

```voltaic
@!voltaic::propagate

import voltaic_lexer::Span

import crate::ParseError
import crate::datatype::{lowercase_name, member_line, split_visibility, upper_name, vis_width}
import crate::expr::starts_an_operand
import crate::operand::bare_lambda_arrow
import crate::signature::type_vars
import crate::typestate::{owner_args, refuse_state_field, state_args}

pub(crate) class_line : &Parser -> bool
class_line p =
  | !(upper_name $ &p.peek ().kind) =
    return false
  mut i : usize = 1
  loop
    Some t = p.peek_at i else return false
    | t.kind == TokenKind::Newline                                                      =
      return (p.peek_at (i + 1)).is_some_and (\n -> n.kind == TokenKind::Indent)
    | t.kind == TokenKind::Eof || t.kind == TokenKind::Eq || t.kind == TokenKind::Colon =
      return false
    i += 1
```

`class_block` reads that block and queues an instance for it. `take_member` cuts one
member's tokens, and `synthetic` makes a token the rewrite inserts.

```voltaic
pub(crate) class_block : &mut Parser -> &[FieldDecl] -> ()
class_block p fields =
  from = p.queued.len ()
  Ok header = p.type_expr "expected the class name" else return ()
  named = header.text.clone ()
  state = state_args p (&named) (&field_args fields)
  args =
    | &state is Some held = held.clone ()
    | _                   = owner_args p (&field_args fields)
  p.advance ()
  p.advance ()
  loop
    p.skip_separators ()
    | p.check (&TokenKind::Dedent) || p.check (&TokenKind::Eof) =
      break
    | member_line p || signature_line p                         =
      lower_member p fields $ &args
      continue
    | state.is_some ()                                          = refuse_state_field p (&named)
    | _                                                         = p.r#errors.push $ ParseError::r#with Code::ExpectedName "expected a member of the class" (p.peek_span ())
    take_member p
  _      = p.expect (&TokenKind::Dedent) "expected the class block to end"
  mut at = from
  loop
    | at >= p.queued.len ()               =
      break
    | &mut p.queued[at] is Item::Fn found =
      found.class_block := Some $ named.clone ()
    at += 1
  ()

take_member : &mut Parser -> Vec Token
take_member p =
  mut taken         = Vec::new ()
  mut depth : usize = 0
  loop
    t         = p.peek ().clone ()
    ends_line = t.kind == TokenKind::Newline && depth == 0 && !(p.peek_at 1).is_some_and (\n -> n.kind == TokenKind::Indent)
    | t.kind == TokenKind::Eof || t.kind == TokenKind::Dedent && depth == 0 || ends_line =
      break

    | t.kind == TokenKind::Indent =
      depth += 1

    | t.kind == TokenKind::Dedent =
      depth -= 1
    taken.push (t.clone ())
    p.advance ()
    carries_on = (p.peek_at 0).is_some_and (\n -> n.kind == TokenKind::RParen || n.kind == TokenKind::RBracket || n.kind == TokenKind::RBrace || n.kind == TokenKind::Comma)
    | depth == 0 && t.kind == TokenKind::Dedent && !carries_on =
      break
  taken

pub(crate) synthetic : TokenKind -> Span -> bool -> Token
synthetic kind span ws_before = Token {
  kind,
  span,
  ws_before,
  fresh_line = false,
  leading = Vec::new (),
  trailing = None,
}
```

`receiver_slot` and `receiver_at` find where the receiver goes in a member's signature;
`field_args`, `constructor_args`, `separator` and `owner_type` build the pieces inserted.

```voltaic
receiver_slot : &[Token] -> usize
receiver_slot head =
  mut depth : usize  = 0
  mut arrows : usize = 0
  mut index : usize  = 0
  loop
    Some t = head.get index else break
    index += 1
    | t.kind == TokenKind::LParen || t.kind == TokenKind::LBracket =
      depth += 1
    | t.kind == TokenKind::RParen || t.kind == TokenKind::RBracket =
      depth := depth.saturating_sub 1
    | t.kind == TokenKind::Arrow && depth == 0                     =
      arrows += 1
    | t.kind == TokenKind::Kw Keyword::SelfValue && depth == 0     =
      return arrows
  0

receiver_at : &[Token] -> usize -> usize
receiver_at taken slot =
  mut index : usize = 1
  mut left : usize  = slot
  loop
    | left == 0 =
      break
    Some t = taken.get index else break
    | t.kind == TokenKind::Eq                                      =
      break
    | t.kind == TokenKind::LParen || t.kind == TokenKind::LBracket =
      mut depth : usize = 0
      loop
        Some u = taken.get index else break
        index += 1
        | u.kind == TokenKind::LParen || u.kind == TokenKind::LBracket =
          depth += 1
        | u.kind == TokenKind::RParen || u.kind == TokenKind::RBracket =
          depth := depth.saturating_sub 1

        | depth == 0 =
          break
    | _                                                            =
      index += 1
    left -= 1
  index

pub(crate) field_args : &[FieldDecl] -> Vec String
field_args fields =
  refs : Vec (&str) = (fields.iter ().map (\f -> f.ty.text.as_str ())).collect ()
  type_vars $ &refs

pub(crate) constructor_args : &[Constructor] -> Vec String
constructor_args constructors =
  mut texts : Vec String = Vec::new ()
  mut it = constructors.iter ()
  loop
    Some c = it.next () else break
    | &c.fields is ConstructorFields::Unit      = ()
    | &c.fields is ConstructorFields::Tuple ts  = texts.extend (ts.iter ().map (\t -> t.text.clone ()))
    | &c.fields is ConstructorFields::Record fs = texts.extend (fs.iter ().map (\f -> f.ty.text.clone ()))
  refs : Vec (&str) = (texts.iter ().map String::as_str).collect ()
  type_vars $ &refs

separator : usize -> Span -> Vec Token
separator at span =
  | at > 0 =
    return vec! \-> synthetic TokenKind::Comma span false
  Vec::new ()

owner_type : &str -> &[String] -> Span -> Vec Token
owner_type owner args span =
  mut out = vec! \-> synthetic (TokenKind::Ident $ owner.to_string ()) span true
  lifetimes : Vec String = (args.iter ().filter (\a -> a.starts_with '\'')).cloned ().collect ()
  vars : Vec String = (args.iter ().filter (\a -> !a.starts_with '\'')).cloned ().collect ()
  | !lifetimes.is_empty () =
    out.push $ synthetic TokenKind::Lt span false
    mut at : usize = 0
    loop
      Some a = lifetimes.get at else break
      out.extend $ separator at span
      out.push $ synthetic (TokenKind::Label $ (a.trim_start_matches '\'').to_string ()) span false
      at += 1
    out.push $ synthetic TokenKind::Gt span false
  mut seen : usize = 0
  loop
    Some v = vars.get seen else break
    out.push $ synthetic (TokenKind::Ident $ v.clone ()) span true
    seen += 1
  out
```

`member_tokens` is the rewrite: it adds the owner type to the signature, binds the
receiver, and turns a bare field name in the body into a read of the receiver's field, except
where it labels: a field of a braced record, `name = …`, or a glued `name:`, which names a
field of a construction or a parameter of a call ([doc 141 §2](<../../../docs/141 - Names, Records and Declarations.md#2-515--a-record-is-built-like-a-labelled-call>)). The
helpers after it handle `it`, names a local binding hides, and fields named inside string
interpolations. A lambda's parameters hide a field whether it is written `\x ->` or, in the
4.0 spelling, `x ->` at the start of a slot (`opens_a_slot`, then the parser's own slot scan);
and a pattern's binders end at an `and` that joins a condition as they do at `&&`
(`joins_with_and`), per [doc 139 §3–§4](<../../../docs/139 - Voltaic 4 Tokens.md>).

```voltaic
member_tokens : &[Token] -> &str -> &[String] -> &[FieldDecl] -> usize -> Result (Vec Token) ParseError
member_tokens taken owner args fields slot =
  Some head = taken.first () else return Ok $ Vec::new ()
  mut out = vec! \-> head.clone ()
  at = receiver_at taken slot
  mut in_head = true
  mut hidden : Vec (String, usize, usize, usize) = Vec::new ()
  mut skips : Vec usize = Vec::new ()
  mut depth : usize = 0
  mut parens : usize = 0
  mut braces : usize = 0
  mut index : usize = 1
  loop
    Some t = taken.get index else break
    | index == at =
      out.push $ synthetic TokenKind::LParen t.span true
      out.push $ synthetic (TokenKind::Kw Keyword::SelfValue) t.span false
      out.extend $ owner_type owner args t.span
      out.push $ synthetic TokenKind::RParen t.span false

    | t.kind == TokenKind::Indent                                                                              =
      depth += 1
    | t.kind == TokenKind::Dedent                                                                              =
      depth := depth.saturating_sub 1
      hidden.retain (\h -> h.1 <= depth)
    | t.kind == TokenKind::Newline && !(taken.get (index + 1)).is_some_and (\n -> n.kind == TokenKind::Indent) = hidden.retain (\h -> h.1 <= depth)
    | t.kind == TokenKind::LParen || t.kind == TokenKind::LBracket                                             =
      parens += 1
    | t.kind == TokenKind::RParen || t.kind == TokenKind::RBracket                                             =
      parens := parens.saturating_sub 1
      hidden.retain (\h -> h.2 <= parens)
    | t.kind == TokenKind::LBrace                                                                              =
      braces += 1
    | t.kind == TokenKind::RBrace                                                                              =
      braces := braces.saturating_sub 1

    | !in_head =
      before = (taken.get (index - 1)).map_or TokenKind::Newline (\q -> q.kind.clone ())
      starts = braces == 0 && (before == TokenKind::Newline || before == TokenKind::Indent || before == TokenKind::Dedent || before == TokenKind::Eq)
      found = binders taken index starts fields
      mut at_found : usize = 0
      loop
        Some b = found.get at_found else break
        at_found += 1
        name = taken[b.0].kind.clone ()
        | name is TokenKind::Ident text =
          hidden.push $ (text.clone (), depth + b.2, parens, b.1)
          skips.push b.0

    named = match_field (&t.kind) fields
    after_dot = index > 0 && (taken.get (index - 1)).is_some_and (\q -> q.kind == TokenKind::Dot || q.kind == TokenKind::ColonColon || q.kind == TokenKind::At)
    labelled  = braces > 0 && (taken.get (index + 1)).is_some_and (\n -> n.kind == TokenKind::Eq) || (taken.get (index + 1)).is_some_and (\n -> n.kind == TokenKind::Colon && !n.ws_before)
    covered   = skips.contains (&index) || hides (&hidden) (&t.kind) index
    | t.kind == TokenKind::Eq                              =
      in_head := false
      out.push (t.clone ())
    | &t.kind is TokenKind::Str { parts, raw } && !in_head =
      mut shown = t.clone ()
      shown.kind := TokenKind::Str {
        parts = hole_parts parts $ &visible fields (&hidden) index,
        raw = raw.clone (),
      }
      out.push shown
    | named && !after_dot && in_head                       =
      | &t.kind is TokenKind::Ident text = hidden.push $ (text.clone (), 0, 0, 0)
      out.push (t.clone ())
    | named && !after_dot && !labelled && !covered         =
      out.push $ synthetic (TokenKind::Kw Keyword::SelfValue) t.span t.ws_before
      out.push $ synthetic TokenKind::Dot t.span false
      out.push $ synthetic (t.kind.clone ()) t.span false
    | _                                                    = out.push (t.clone ())
    index += 1
  | it_bound taken =
    return Ok out
  Ok $ it_self $ &out

it_named : &TokenKind -> bool
it_named (TokenKind::Ident text) = text.as_str () == "it"
it_named _ = false

it_bound : &[Token] -> bool
it_bound taken =
  mut in_head       = true
  mut in_guard      = false
  mut index : usize = 0
  loop
    Some t = taken.get index else break
    | t.kind == TokenKind::Eq || t.kind == TokenKind::Or                                         =
      in_head := false
      in_guard := t.kind == TokenKind::Or
    | t.kind == TokenKind::Newline || t.kind == TokenKind::Indent || t.kind == TokenKind::Dedent =
      in_guard := false
    | it_named (&t.kind) && (in_head || it_binding taken index in_guard)                         =
      return true
    index += 1
  false

it_binding : &[Token] -> usize -> bool -> bool
it_binding taken index in_guard =
  borrow = index > 1 && (taken.get (index - 2)).is_some_and (\q -> q.kind == TokenKind::Amp || q.kind == TokenKind::AndAnd)
  behind = index > 0 && (taken.get (index - 1)).is_some_and (\q -> q.kind == TokenKind::Kw Keyword::Mut && !borrow || q.kind == TokenKind::Backslash)
  ahead  = !in_guard && (taken.get (index + 1)).is_some_and (\n -> n.kind == TokenKind::Eq || n.kind == TokenKind::ColonEq)
  behind || ahead

it_self : &[Token] -> Vec Token
it_self taken =
  mut out : Vec Token = Vec::new ()
  mut index : usize   = 0
  loop
    Some t = taken.get index else break
    after_dot = index > 0 && (taken.get (index - 1)).is_some_and (\q -> q.kind == TokenKind::Dot || q.kind == TokenKind::ColonColon || q.kind == TokenKind::At)
    | &t.kind is TokenKind::Str { parts, raw } =
      mut shown = t.clone ()
      shown.kind := TokenKind::Str {
        parts = it_parts parts,
        raw = raw.clone (),
      }
      out.push shown
    | it_named (&t.kind) && !after_dot         = out.push $ synthetic (TokenKind::Kw Keyword::SelfValue) t.span t.ws_before
    | _                                        = out.push (t.clone ())
    index += 1
  out

it_parts : &[StrPart] -> Vec StrPart
it_parts parts =
  mut out : Vec StrPart = Vec::new ()
  mut walk = parts.iter ()
  loop
    Some part = walk.next () else break
    | part is StrPart::Interp { tokens, spec } = out.push $ StrPart::Interp {
      tokens = it_self tokens,
      spec = spec.clone (),
    }
    | _                                        = out.push $ part.clone ()
  out

hides : &[(String, usize, usize, usize)] -> &TokenKind -> usize -> bool
hides hidden (TokenKind::Ident text) index = hidden.iter ().any (\h -> &h.0 == text && h.3 <= index)
hides _ _ _ = false

visible : &[FieldDecl] -> &[(String, usize, usize, usize)] -> usize -> Vec FieldDecl
visible fields hidden index = (fields.iter ().filter (\f -> !hidden.iter ().any (\h -> h.0 == f.name.text && h.3 <= index))).cloned ().collect ()

binder_at : &[Token] -> usize -> &[FieldDecl] -> bool
binder_at taken index fields =
  Some t = taken.get index else return false
  named  = match_field (&t.kind) fields
  after  = index > 0 && (taken.get (index - 1)).is_some_and (\q -> q.kind == TokenKind::Dot || q.kind == TokenKind::ColonColon || q.kind == TokenKind::At)
  before = (taken.get (index + 1)).is_some_and (\n -> n.kind == TokenKind::Dot || n.kind == TokenKind::ColonColon)
  named && !after && !before

opens_a_slot : &[Token] -> usize -> bool
opens_a_slot taken index =
  | index == 0 = false
  | _          = (taken.get (index - 1)).is_some_and (\q -> q.kind == TokenKind::LParen || q.kind == TokenKind::LBracket || q.kind == TokenKind::Comma || q.kind == TokenKind::Eq || q.kind == TokenKind::Dollar || q.kind == TokenKind::Arrow || q.kind == TokenKind::Kw Keyword::Move)

joins_with_and : &[Token] -> usize -> bool
joins_with_and taken at =
  | at > 0 && taken[at - 1].kind == TokenKind::Dot                                     = false
  | (taken.get at).is_some_and (\t -> t.kind == TokenKind::Ident ("and".to_string ())) = (taken.get (at + 1)).is_some_and (\n -> starts_an_operand $ &n.kind)
  | _                                                                                  = false

binders : &[Token] -> usize -> bool -> &[FieldDecl] -> Vec (usize, usize, usize)
binders taken index starts fields =
  Some first = taken.get index else return Vec::new ()
  | first.kind == TokenKind::Backslash                                                       =
    mut found : Vec (usize, usize, usize) = Vec::new ()
    mut at = index + 1
    loop
      Some t = taken.get at else return Vec::new ()
      | t.kind == TokenKind::Arrow   =
        break
      | t.kind == TokenKind::Newline =
        return Vec::new ()
      | binder_at taken at fields    = found.push $ (at, at, 1)
      at += 1
    mut spread : Vec (usize, usize, usize) = Vec::new ()
    loop
      Some f = found.get (spread.len ()) else break
      spread.push $ (f.0, at, 1)
    return spread
  | opens_a_slot taken index && (bare_lambda_arrow $ (taken.split_at index).1) is Some arrow =
    stop = index + arrow
    mut spread : Vec (usize, usize, usize) = Vec::new ()
    mut at = index
    loop
      | !(at < stop)              =
        break
      | binder_at taken at fields = spread.push $ (at, stop, 1)
      at += 1
    return spread
  | !starts                                                                                  =
    return Vec::new ()
  | first.kind == TokenKind::Or                                                              =
    mut found : Vec (usize, usize, usize) = Vec::new ()
    mut in_pattern = false
    mut inner : usize = 0
    mut at = index + 1
    loop
      Some t = taken.get at else break
      | t.kind == TokenKind::LBrace                                                                                                         =
        inner += 1
      | t.kind == TokenKind::RBrace                                                                                                         =
        inner := inner.saturating_sub 1
      | t.kind == TokenKind::Eq && inner == 0 || t.kind == TokenKind::Newline || t.kind == TokenKind::Indent || t.kind == TokenKind::Dedent =
        break
      | t.kind == TokenKind::Kw Keyword::Is                                                                                                 =
        in_pattern := true
      | (t.kind == TokenKind::AndAnd || t.kind == TokenKind::OrOr || joins_with_and taken at) && inner == 0                                 =
        in_pattern := false
      | in_pattern && binder_at taken at fields && !(inner > 0 && (taken.get (at + 1)).is_some_and (\n -> n.kind == TokenKind::Eq))         = found.push $ (at, at, 1)
      at += 1
    return found
  mut found : Vec (usize, usize, usize) = Vec::new ()
  mut inner : usize = 0
  mut typed = false
  mut at = index
  loop
    Some t = taken.get at else return Vec::new ()
    | t.kind == TokenKind::LBrace                                                                                                                                              =
      inner += 1
    | t.kind == TokenKind::RBrace                                                                                                                                              =
      inner := inner.saturating_sub 1
    | t.kind == TokenKind::Eq && inner == 0                                                                                                                                    =
      break
    | inner == 0 && (t.kind == TokenKind::ColonEq || t.kind == TokenKind::Newline || t.kind == TokenKind::Indent || t.kind == TokenKind::Dedent || t.kind == TokenKind::Arrow) =
      return Vec::new ()
    | t.kind == TokenKind::Colon && inner == 0                                                                                                                                 =
      typed := true
    | !typed && binder_at taken at fields && !(inner > 0 && (taken.get (at + 1)).is_some_and (\n -> n.kind == TokenKind::Eq))                                                  = found.push $ (at, at, 0)
    at += 1
  mut settled : Vec (usize, usize, usize) = Vec::new ()
  loop
    Some f = found.get (settled.len ()) else break
    settled.push $ (f.0, at, 0)
  settled

hole_parts : &[StrPart] -> &[FieldDecl] -> Vec StrPart
hole_parts parts fields =
  mut out : Vec StrPart = Vec::new ()
  mut it = parts.iter ()
  loop
    Some part = it.next () else break
    | part is StrPart::Interp { tokens, spec } = out.push $ StrPart::Interp {
      tokens = hole_tokens tokens fields,
      spec = spec.clone (),
    }
    | _                                        = out.push $ part.clone ()
  out

hole_tokens : &[Token] -> &[FieldDecl] -> Vec Token
hole_tokens taken fields =
  mut out : Vec Token = Vec::new ()
  mut index : usize   = 0
  loop
    Some t = taken.get index else break
    named     = match_field (&t.kind) fields
    after_dot = index > 0 && (taken.get (index - 1)).is_some_and (\q -> q.kind == TokenKind::Dot || q.kind == TokenKind::ColonColon || q.kind == TokenKind::At)
    labelled  = (taken.get (index + 1)).is_some_and (\n -> n.kind == TokenKind::Eq)
    | &t.kind is TokenKind::Str { parts, raw } =
      mut shown = t.clone ()
      shown.kind := TokenKind::Str {
        parts = hole_parts parts fields,
        raw = raw.clone (),
      }
      out.push shown
    | named && !after_dot && !labelled         =
      out.push $ synthetic (TokenKind::Kw Keyword::SelfValue) t.span t.ws_before
      out.push $ synthetic TokenKind::Dot t.span false
      out.push $ synthetic (t.kind.clone ()) t.span false
    | _                                        = out.push (t.clone ())
    index += 1
  out

match_field : &TokenKind -> &[FieldDecl] -> bool
match_field (TokenKind::Ident text) fields = fields.iter ().any (\f -> &f.name.text == text)
match_field _ _ = false
```

`signature_line` recognises `name :` at the start of a member, and `lower_member` rewrites
and parses one method of the record itself.

```voltaic
pub(crate) signature_line : &Parser -> bool
signature_line p =
  at    = vis_width p
  named = (p.peek_at at).is_some_and (\t -> lowercase_name $ &t.kind)
  named && (p.peek_at (at + 1)).is_some_and (\t -> t.kind == TokenKind::Colon)

pub(crate) lower_member : &mut Parser -> &[FieldDecl] -> &[String] -> ()
lower_member p fields args =
  owner = p.member_owner.clone ().unwrap_or_default ()
  mut head : Vec Token = Vec::new ()
  mut public = false
  mut chosen = Visibility::Private
  mut public_start : usize = 0
  | signature_line p =
    head := take_member p
    | split_visibility (&mut head) is Some found =
      chosen := found.0
      public_start := found.1
      public := true
    p.skip_separators ()
    | !member_line p =
      p.r#errors.push $ ParseError::r#with Code::ExpectedName ("expected the member's equation after its signature".to_string ()) (p.peek_span ())
      return ()
    Some first = head.first () else return ()
    head.push $ synthetic TokenKind::Newline first.span false
  mut taken = take_member p
  | split_visibility (&mut taken) is Some found =
    chosen := found.0
    public_start := found.1
    public := true
  built = member_tokens (&taken) (&owner) args fields $ receiver_slot $ &head
  | built is Err e =
    p.r#errors.push (e.clone ())
    return ()
  Ok rest = built else return ()
  implicit = head.len () > 1 && !head.iter ().any (\t -> t.kind == TokenKind::Kw Keyword::SelfValue)
  mut toks = head
  toks.extend rest
  end = taken.last ().map_or 0 (\t -> t.span.1)
  toks.push $ synthetic TokenKind::Eof (end, end) false
  mut sub = Parser::new $ &toks
  sub.fixities := p.fixities.clone ()
  sub.legacy_data := p.legacy_data
  sub.implicit_receiver := implicit
  found = sub.function (&[])
  p.labels.append (&mut sub.labels)
  | found is Ok decl =
    mut marked = decl.clone ()
    marked.member := true
    | public =
      marked.visibility := chosen.clone ()
      marked.span := (public_start, marked.span.1)
    p.queued.push $ Item::Fn marked
  | found is Err e   = p.r#errors.push (e.clone ())
  p.r#errors.extend (sub.r#errors.split_off 0)
  ()
```

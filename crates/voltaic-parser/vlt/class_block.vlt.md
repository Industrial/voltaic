# Members inside a record

A `data` declaration may hold a class's members under the class name, indented inside the
record, and its own methods, which read the fields by name and the record as `it`. The
parser rewrites each such member's tokens into an ordinary instance member or method
before parsing it, so the rest of the compiler sees what it would have seen written out.
`class_line` recognises a class name opening an indented block, or standing alone on its
line: a class with no members to write, `Error` under `data Diagnostic`, which emits an
empty `impl` ([#523](<../../../docs/141 - Names, Records and Declarations.md#41-the-40-spelling>)).
A lone `Self` is not one, since an inherent block with nothing in it says nothing.

```voltaic
import voltaic_lexer.Span

import crate.ParseError
import crate.datatype.{lowercase_name, member_line, split_visibility, upper_name, vis_width}
import crate.expr.starts_an_operand
import crate.operand.bare_lambda_arrow
import crate.signature.type_vars
import crate.type_class.instance_decl
import crate.typestate.{owner_args, refuse_state_field, state_args}

pub(crate) class_line : &Parser -> bool
class_line p =
  pathed =
    | &p.peek!.kind is TokenKind.Ident _ = (p.peek_at 1).is_some_and (t -> (t.kind == TokenKind.Dot or t.kind == TokenKind.ColonColon) and not t.ws_before)
    | _                                  = false
  | not (upper_name (&p.peek!.kind) or p.check (&TokenKind.Kw Keyword.SelfType) or pathed) = false
  | _                                                                                      =
    i : usize = 1
    'done
      loop
        Some t = p.peek_at i else break 'done false
        | t.kind == TokenKind.Newline                                                    =
          break 'done ~(p.peek_at (i + 1)).is_some_and (n -> n.kind == TokenKind.Indent) or not p.check (&TokenKind.Kw Keyword.SelfType)
        | t.kind == TokenKind.Eof or t.kind == TokenKind.Eq or t.kind == TokenKind.Colon =
          break 'done false
        i += 1
```

A block under its type is also how Voltaic 4 writes every same-file instance the class
machinery above cannot attach: a foreign class (`std.fmt.Display`, or a bare name no `class`
in this file declares that the file imports or Rust's prelude holds, so a misspelt class
of this file is still `VLT0310`), a constrained one (`Display a => Display`), and the inherent impl
that carries an attribute, written `Self`
([#523](<../../../docs/141 - Names, Records and Declarations.md#41-the-40-spelling>)).
`instance_like` tells such a header from one the class machinery reads, including a
state-indexed block, and `declared_class` looks for a `class` of that name anywhere in the
file and `imported_name` for an `import` that names it. `instance_block` then writes what 3.x wrote by hand, an `instance` with the header,
the type and its arguments, and its members, and parses it as one: the emitted `impl` is
the one `instance` emits ([doc 141 §4.3](<../../../docs/141 - Names, Records and Declarations.md#43-the-lowering>)).
A member whose signature takes the receiver (`&Self ->`) gets the receiver `it` and reads
the fields by name, as a record's own members do; any other line goes through as written.
Members carry their signatures, because a foreign class has no head in this file to lend
them. An imported class whose block writes no signature at all (`writes_signatures`) is a
Voltaic class of another file or crate instead: its members are lowered like a same-file
class's, and the driver signs them from the requirements the class's sidecar publishes (#530).

```voltaic
instance_like : &mut Parser -> &[String] -> bool
instance_like p vars =
  i : usize = 0
  'done
    loop
      Some t = p.peek_at i else break 'done false
      | t.kind == TokenKind.Newline =
        break

      | t.kind == TokenKind.FatArrow or t.kind == TokenKind.Dot or t.kind == TokenKind.ColonColon or t.kind == TokenKind.Kw Keyword.SelfType =
        break 'done true
      i += 1
    | p.peek_at 0 is Some first =
      | &first.kind is TokenKind.Ident named =
        owned = named.clone!
        | (state_args p (&owned) vars).is_some! or declared_class p (&owned) = false
        | _                                                                  = PRELUDE_TRAITS.contains (&owned.as_str!) or imported_name p (&owned) and writes_signatures p i
      | _                                    = false
    | _                         = false

writes_signatures : &Parser -> usize -> bool
writes_signatures p from =
  i     = from + 1
  depth = 0
  start = false
  'done
    loop
      Some t = p.peek_at i else break 'done false
      | t.kind == TokenKind.Indent                =
        depth += 1
        start = depth == 1
      | t.kind == TokenKind.Dedent and depth <= 1 =
        break 'done false
      | t.kind == TokenKind.Dedent                =
        depth -= 1
      | t.kind == TokenKind.Newline               =
        start = depth == 1
      | start                                     =
        | (p.peek_at (i + 1)).is_some_and (n -> n.kind == TokenKind.Colon) =
          break 'done true
        start = false
      | _                                         = ()
      i += 1

PRELUDE_TRAITS : [&str; 29] = ["Clone", "Copy", "Default", "Drop", "Eq", "PartialEq", "Ord", "PartialOrd", "Iterator", "IntoIterator", "DoubleEndedIterator", "ExactSizeIterator", "Extend", "From", "Into", "TryFrom", "TryInto", "FromIterator", "AsRef", "AsMut", "ToString", "ToOwned", "Send", "Sync", "Sized", "Unpin", "Fn", "FnMut", "FnOnce"]

imported_name : &mut Parser -> &str -> bool
imported_name p name =
  mark = p.position!
  p.rewind 0
  i : usize = 0
  importing = false
  found     = false
  wanted    = TokenKind.Ident $ name.to_string!
  loop
    Some t = p.peek_at i else break
    | t.kind == TokenKind.Kw Keyword.Import =
      importing = true
    | t.kind == TokenKind.Newline           =
      importing = false
    | importing and t.kind == wanted        =
      found = true
      break
    | _                                     = ()
    i += 1
  p.rewind mark
  found

declared_class : &mut Parser -> &str -> bool
declared_class p name =
  mark = p.position!
  p.rewind 0
  i : usize = 0
  found     = false
  loop
    Some t = p.peek_at i else break
    | t.kind == TokenKind.Kw Keyword.Class and class_named p (i + 1) == Some name.to_string! =
      found = true
      break
    i += 1
  p.rewind mark
  found

class_named : &Parser -> usize -> Option String
class_named p from =
  i = from
  named : Option String = None
  loop
    Some t = p.peek_at i else break
    | t.kind == TokenKind.Newline or t.kind == TokenKind.Indent or t.kind == TokenKind.Eof =
      break

    | t.kind == TokenKind.FatArrow                       =
      named = None
    | &t.kind is TokenKind.Ident text and named.is_none! =
      named = Some $ text.clone!
    | _                                                  = ()
    i += 1
  named

instance_block : &mut Parser -> &[FieldDecl] -> &[String] -> ()
instance_block p fields vars =
  leading = p.peek_leading!
  start = p.peek_span!
  owner = p.member_owner.clone!.unwrap_or_default!
  args = owner_args p vars
  header : Vec Token = Vec.new!
  loop
    | p.check (&TokenKind.Newline) or p.at_eof! =
      break
    t = p.peek!.clone!
    t.leading = Vec.new!
    header.push t
    p.advance!
  memberless = not (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.Indent)
  p.advance!
  | not memberless = p.advance!
  toks     = vec $ synthetic (TokenKind.Kw Keyword.Instance) start false
  inherent = header.first!.is_some_and (t -> t.kind == TokenKind.Kw Keyword.SelfType)
  | not inherent = toks.extend (header.iter!.cloned!)
  toks.extend $ target_tokens (&owner) (&args) start
  toks.push $ synthetic TokenKind.Newline start false
  | not memberless = toks.push $ synthetic TokenKind.Indent start false
  receiver = false
  loop
    | memberless =
      break
    p.skip_separators!
    | p.check (&TokenKind.Dedent) or p.at_eof! =
      break
    signed   = signature_line p
    equation = member_line p
    taken    = take_member p
    | signed                                                         =
      receiver = self_receiver_head $ &taken
      toks.extend (taken.iter!.cloned!)
    | not signed and equation and receiver and not binds_it (&taken) =
      built = member_tokens (&taken) (&owner) (&args) fields 0 true
      | built is Ok rewritten = toks.extend rewritten
      | built is Err e        = p.r#errors.push e
      receiver = false
    | _                                                              =
      toks.extend (taken.iter!.cloned!)
      receiver = false
    toks.push $ synthetic TokenKind.Newline start false
  | not memberless =
    _ = p.expect (&TokenKind.Dedent) "expected the class block to end"
    toks.push $ synthetic TokenKind.Dedent start false
  toks.push $ synthetic TokenKind.Eof start false
  sub = Parser.new $ &toks
  sub.fixities = p.fixities.clone!
  sub.legacy_data = p.legacy_data
  found = instance_decl (&mut sub) leading start.0
  | found is Ok decl = p.queued.push $ Item.Instance decl
  | found is Err e   = p.r#errors.push e.clone!
  p.labels.append (&mut sub.labels)
  p.r#errors.extend (sub.r#errors.split_off 0)

target_tokens : &str -> &[String] -> Span -> Vec Token
target_tokens owner args span =
  | args.is_empty! = vec $ synthetic (TokenKind.Ident $ owner.to_string!) span true
  | _              =
    out = vec $ synthetic TokenKind.LParen span true
    out.push $ synthetic (TokenKind.Ident $ owner.to_string!) span false
    it = args.iter!
    loop
      Some a = it.next! else break
      | a.starts_with '\'' = out.push $ synthetic (TokenKind.Label $ (a.trim_start_matches '\'').to_string!) span true
      | _                  = out.push $ synthetic (TokenKind.Ident $ a.clone!) span true
    out.push $ synthetic TokenKind.RParen span false
    out

self_receiver_head : &[Token] -> bool
self_receiver_head head =
  | head.iter!.position (t -> t.kind == TokenKind.Colon) is Some colon =
    rest = &head[colon + 1..head.len!]
    | rest.iter!.position (t -> t.kind == TokenKind.Arrow) is Some arrow =
      first        = &rest[0..arrow]
      ends_in_self = first.last!.is_some_and (t -> t.kind == TokenKind.Kw Keyword.SelfType)
      ends_in_self and first.len! <= 3 and first.iter!.all (t -> t.kind == TokenKind.Amp or t.kind == TokenKind.Kw Keyword.Mut or t.kind == TokenKind.Ident "mut".to_string! or t.kind == TokenKind.Kw Keyword.SelfType)
    | _                                                                  = false
  | _                                                                  = false

binds_it : &[Token] -> bool
binds_it taken = (taken.get 1).is_some_and (t -> it_named $ &t.kind)
```

`class_block` reads that block and queues an instance for it; a header with no members
under it is written as an `instance` whatever its class, since there is no member to lower
(`opens_members`). A block of a class this file declares is lowered as the class's members,
which the driver gathers into the `impl`, so an attribute above its header has no `impl`
to reach: `attributed_block` refuses it with `VLT0148` rather than drop it, and names the
top-level block that keeps it (#523). `take_member` cuts one member's tokens, and
`synthetic` makes a token the rewrite inserts.

```voltaic
pub(crate) class_block : &mut Parser -> &[FieldDecl] -> &[String] -> ()
class_block p fields vars =
  | not opens_members p or instance_like p vars =
    instance_block p fields vars
    ()
  | _                                           =
    from       = p.queued.len!
    attributed = p.peek_leading!.iter!.any (t -> t.kind == voltaic_lexer.TriviaKind.Attribute)
    spot       = p.peek_span!
    | p.type_expr "expected the class name" is Ok header =
      named = header.text.clone!
      | attributed = p.r#errors.push $ attributed_block (&named) (p.member_owner.clone!.unwrap_or_default!) spot
      state = state_args p (&named) vars
      args =
        | &state is Some held = held.clone!
        | _                   = owner_args p vars
      p.advance!
      p.advance!
      loop
        p.skip_separators!
        | p.check (&TokenKind.Dedent) or p.check (&TokenKind.Eof) =
          break
        | member_line p or signature_line p                       = lower_member p fields $ &args
        | _                                                       =
          | state.is_some! = refuse_state_field p (&named)
          | _              = p.r#errors.push $ ParseError.r#with Code.ExpectedName "expected a member of the class" p.peek_span!
          take_member p
      _  = p.expect (&TokenKind.Dedent) "expected the class block to end"
      at = from
      loop
        | at >= p.queued.len!                =
          break
        | &mut p.queued[at] is Item.Fn found =
          found.class_block = Some $ named.clone!
        at += 1
      ()
    | _                                                  = ()
    ()

attributed_block : &str -> String -> Span -> ParseError
attributed_block named owner spot =
  message = format "the attribute on the `{named}` block under `data {owner}` would not reach its `impl`"
  help    = format "a block of a class this file declares is lowered as the class's members, which carry no attribute of the block's; write the attribute on each member, or write the block at the top level as `{named} {owner}`, where it is the `instance` it was, attribute and all (#523)"
  ParseError.with_help Code.OwnTypeClassBlock message help spot

opens_members : &Parser -> bool
opens_members p =
  rest : Vec (&Token) = (p.tokens!.iter!.skip p.position!).collect!
  | rest.iter!.position (t -> t.kind == TokenKind.Newline or t.kind == TokenKind.Eof) is Some at = (rest.get $ at + 1).is_some_and (n -> n.kind == TokenKind.Indent)
  | _                                                                                            = false

pub(crate) take_member : &mut Parser -> Vec Token
take_member p =
  taken         = Vec.new!
  depth : usize = 0
  loop
    t         = p.peek!.clone!
    ends_line = t.kind == TokenKind.Newline and depth == 0 and not (p.peek_at 1).is_some_and (n -> n.kind == TokenKind.Indent)
    | t.kind == TokenKind.Eof or t.kind == TokenKind.Dedent and depth == 0 or ends_line =
      break

    | t.kind == TokenKind.Indent =
      depth += 1

    | t.kind == TokenKind.Dedent =
      depth -= 1
    taken.push t.clone!
    p.advance!
    carries_on = (p.peek_at 0).is_some_and (n -> n.kind == TokenKind.RParen or n.kind == TokenKind.RBracket or n.kind == TokenKind.RBrace or n.kind == TokenKind.Comma)
    | depth == 0 and t.kind == TokenKind.Dedent and not carries_on =
      break
  taken

pub(crate) synthetic : TokenKind -> Span -> bool -> Token
synthetic kind span ws_before = Token kind: kind span: span ws_before: ws_before fresh_line: false leading: Vec.new! trailing: None
```

`receiver_slot` and `receiver_at` find where the receiver goes in a member's signature;
`field_args`, `constructor_args`, `separator` and `owner_type` build the pieces inserted.

```voltaic
receiver_slot : &[Token] -> usize
receiver_slot head =
  depth : usize  = 0
  arrows : usize = 0
  index : usize  = 0
  'done
    loop
      Some t = head.get index else break
      index += 1
      | t.kind == TokenKind.LParen or t.kind == TokenKind.LBracket =
        depth += 1
      | t.kind == TokenKind.RParen or t.kind == TokenKind.RBracket =
        depth = depth.saturating_sub 1
      | t.kind == TokenKind.Arrow and depth == 0                   =
        arrows += 1
      | t.kind == TokenKind.Kw Keyword.SelfValue and depth == 0    =
        break 'done arrows
    0

receiver_at : &[Token] -> usize -> usize
receiver_at taken slot =
  index : usize = 1
  left : usize  = slot
  loop
    | left == 0 =
      break
    Some t = taken.get index else break
    | t.kind == TokenKind.Eq                                     =
      break
    | t.kind == TokenKind.LParen or t.kind == TokenKind.LBracket =
      depth : usize = 0
      loop
        Some u = taken.get index else break
        index += 1
        | u.kind == TokenKind.LParen or u.kind == TokenKind.LBracket =
          depth += 1
        | u.kind == TokenKind.RParen or u.kind == TokenKind.RBracket =
          depth = depth.saturating_sub 1

        | depth == 0 =
          break
    | _                                                          =
      index += 1
    left -= 1
  index

pub(crate) field_args : &[FieldDecl] -> Vec String
field_args fields =
  refs : Vec (&str) = (fields.iter!.map (f -> f.ty.text.as_str!)).collect!
  type_vars $ refs

pub(crate) constructor_args : &[Constructor] -> Vec String
constructor_args constructors =
  texts : Vec String = Vec.new!
  it = constructors.iter!
  loop
    Some c = it.next! else break
    | &c.fields is ConstructorFields.Unit      = ()
    | &c.fields is ConstructorFields.Tuple ts  = texts.extend (ts.iter!.map (t -> t.text.clone!))
    | &c.fields is ConstructorFields.Record fs = texts.extend (fs.iter!.map (f -> f.ty.text.clone!))
  refs : Vec (&str) = (texts.iter!.map String.as_str).collect!
  type_vars $ refs

separator : usize -> Span -> Vec Token
separator at span =
  | at > 0 = vec $ synthetic TokenKind.Comma span false
  | _      = Vec.new!

owner_type : &str -> &[String] -> Span -> Vec Token
owner_type owner args span =
  out = vec $ synthetic (TokenKind.Ident $ owner.to_string!) span true
  lifetimes : Vec String = (args.iter!.filter (a -> a.starts_with '\'')).cloned!.collect!
  vars : Vec String = (args.iter!.filter (a -> not a.starts_with '\'')).cloned!.collect!
  | not lifetimes.is_empty! =
    out.push $ synthetic TokenKind.Lt span false
    at : usize = 0
    loop
      Some a = lifetimes.get at else break
      out.extend $ separator at span
      out.push $ synthetic (TokenKind.Label $ (a.trim_start_matches '\'').to_string!) span false
      at += 1
    out.push $ synthetic TokenKind.Gt span false
  seen : usize = 0
  loop
    Some v = vars.get seen else break
    out.push $ synthetic (TokenKind.Ident $ v.clone!) span true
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
member_tokens : &[Token] -> &str -> &[String] -> &[FieldDecl] -> usize -> bool -> Result (Vec Token) ParseError
member_tokens taken owner args fields slot plain =
  | taken.first! is Some head =
    out = vec $ head.clone!
    at = receiver_at taken slot
    in_head = true
    hidden : Vec (String, usize, usize, usize) = Vec.new!
    skips : Vec usize = Vec.new!
    depth : usize = 0
    parens : usize = 0
    braces : usize = 0
    index : usize = 1
    loop
      Some t = taken.get index else break
      | index == at and plain = out.push $ synthetic (TokenKind.Ident $ "it".to_string!) t.span true
      | index == at           =
        out.push $ synthetic TokenKind.LParen t.span true
        out.push $ synthetic (TokenKind.Kw Keyword.SelfValue) t.span false
        out.extend $ owner_type owner args t.span
        out.push $ synthetic TokenKind.RParen t.span false

      | t.kind == TokenKind.Indent                                                                                =
        depth += 1
      | t.kind == TokenKind.Dedent                                                                                =
        depth = depth.saturating_sub 1
        hidden.retain (h -> h.1 <= depth)
      | t.kind == TokenKind.Newline and not (taken.get (index + 1)).is_some_and (n -> n.kind == TokenKind.Indent) = hidden.retain (h -> h.1 <= depth)
      | t.kind == TokenKind.LParen or t.kind == TokenKind.LBracket                                                =
        parens += 1
      | t.kind == TokenKind.RParen or t.kind == TokenKind.RBracket                                                =
        parens = parens.saturating_sub 1
        hidden.retain (h -> h.2 <= parens)
      | t.kind == TokenKind.LBrace                                                                                =
        braces += 1
      | t.kind == TokenKind.RBrace                                                                                =
        braces = braces.saturating_sub 1

      | not in_head =
        before           = (taken.get (index - 1)).map_or TokenKind.Newline (q -> q.kind.clone!)
        starts           = braces == 0 and (before == TokenKind.Newline or before == TokenKind.Indent or before == TokenKind.Dedent or before == TokenKind.Eq)
        found            = binders taken index starts fields
        at_found : usize = 0
        loop
          Some b = found.get at_found else break
          at_found += 1
          name = taken[b.0].kind.clone!
          | name is TokenKind.Ident text =
            hidden.push $ (text.clone!, depth + b.2, parens, b.1)
            skips.push b.0

      named = match_field (&t.kind) fields
      after_dot = index > 0 and (taken.get (index - 1)).is_some_and (q -> q.kind == TokenKind.Dot or q.kind == TokenKind.ColonColon or q.kind == TokenKind.At)
      labelled  = braces > 0 and (taken.get (index + 1)).is_some_and (n -> n.kind == TokenKind.Eq) or (taken.get (index + 1)).is_some_and (n -> n.kind == TokenKind.Colon and not n.ws_before)
      covered   = skips.contains (&index) or hides hidden (&t.kind) index
      | t.kind == TokenKind.Eq                                             =
        in_head = false
        out.push t.clone!
      | &t.kind is TokenKind.Str { parts, raw } and not in_head            =
        mut shown = t.clone!
        shown.kind = TokenKind.Str
          parts: hole_parts parts $ &visible fields hidden index
          raw: raw.clone!
        out.push shown
      | named and not after_dot and in_head                                =
        | &t.kind is TokenKind.Ident text = hidden.push $ (text.clone!, 0, 0, 0)
        out.push t.clone!
      | named and not after_dot and not labelled and not covered and plain =
        out.push $ synthetic (TokenKind.Ident $ "it".to_string!) t.span t.ws_before
        out.push $ synthetic TokenKind.Dot t.span false
        out.push $ synthetic t.kind.clone! t.span false
      | named and not after_dot and not labelled and not covered           =
        out.push $ synthetic (TokenKind.Kw Keyword.SelfValue) t.span t.ws_before
        out.push $ synthetic TokenKind.Dot t.span false
        out.push $ synthetic t.kind.clone! t.span false
      | _                                                                  = out.push t.clone!
      index += 1
    | plain or it_bound taken = Ok out
    | _                       = Ok $ it_self $ out
  | _                         = Ok $ Vec.new!

it_named : &TokenKind -> bool
it_named (TokenKind.Ident text) = text.as_str! == "it"
it_named _ = false

it_bound : &[Token] -> bool
it_bound taken =
  in_head       = true
  in_guard      = false
  index : usize = 0
  'done
    loop
      Some t = taken.get index else break
      | t.kind == TokenKind.Eq or t.kind == TokenKind.Or                                        =
        in_head  = false
        in_guard = t.kind == TokenKind.Or
      | t.kind == TokenKind.Newline or t.kind == TokenKind.Indent or t.kind == TokenKind.Dedent =
        in_guard = false
      | it_named (&t.kind) and (in_head or it_binding taken index in_guard)                     =
        break 'done true
      index += 1
    false

it_binding : &[Token] -> usize -> bool -> bool
it_binding taken index in_guard =
  borrow = index > 1 and (taken.get (index - 2)).is_some_and (q -> q.kind == TokenKind.Amp or q.kind == TokenKind.AndAnd)
  behind = index > 0 and (taken.get (index - 1)).is_some_and (q -> q.kind == TokenKind.Kw Keyword.Mut and not borrow or q.kind == TokenKind.Backslash)
  ahead  = not in_guard and (taken.get (index + 1)).is_some_and (n -> n.kind == TokenKind.Eq or n.kind == TokenKind.ColonEq)
  behind or ahead

it_self : &[Token] -> Vec Token
it_self taken =
  out : Vec Token = Vec.new!
  index : usize   = 0
  loop
    Some t = taken.get index else break
    after_dot = index > 0 and (taken.get (index - 1)).is_some_and (q -> q.kind == TokenKind.Dot or q.kind == TokenKind.ColonColon or q.kind == TokenKind.At)
    | &t.kind is TokenKind.Str { parts, raw } =
      mut shown = t.clone!
      shown.kind = TokenKind.Str
        parts: it_parts parts
        raw: raw.clone!
      out.push shown
    | it_named (&t.kind) and not after_dot    = out.push $ synthetic (TokenKind.Kw Keyword.SelfValue) t.span t.ws_before
    | _                                       = out.push t.clone!
    index += 1
  out

it_parts : &[StrPart] -> Vec StrPart
it_parts parts =
  out : Vec StrPart = Vec.new!
  walk = parts.iter!
  loop
    Some part = walk.next! else break
    | part is StrPart.Interp { tokens, spec } = out.push $ StrPart.Interp tokens: (it_self tokens) spec: spec.clone!
    | _                                       = out.push $ part.clone!
  out

hides : &[(String, usize, usize, usize)] -> &TokenKind -> usize -> bool
hides hidden (TokenKind.Ident text) index = hidden.iter!.any (h -> &h.0 == text and h.3 <= index)
hides _ _ _ = false

visible : &[FieldDecl] -> &[(String, usize, usize, usize)] -> usize -> Vec FieldDecl
visible fields hidden index = (fields.iter!.filter (f -> not hidden.iter!.any (h -> h.0 == f.name.text and h.3 <= index))).cloned!.collect!

binder_at : &[Token] -> usize -> &[FieldDecl] -> bool
binder_at taken index fields =
  | taken.get index is Some t =
    named  = match_field (&t.kind) fields
    after  = index > 0 and (taken.get (index - 1)).is_some_and (q -> q.kind == TokenKind.Dot or q.kind == TokenKind.ColonColon or q.kind == TokenKind.At)
    before = (taken.get (index + 1)).is_some_and (n -> n.kind == TokenKind.Dot or n.kind == TokenKind.ColonColon)
    named and not after and not before
  | _                         = false

opens_a_slot : &[Token] -> usize -> bool
opens_a_slot taken index =
  | index == 0 = false
  | _          = (taken.get (index - 1)).is_some_and (q -> q.kind == TokenKind.LParen or q.kind == TokenKind.LBracket or q.kind == TokenKind.Comma or q.kind == TokenKind.Eq or q.kind == TokenKind.Dollar or q.kind == TokenKind.Arrow or q.kind == TokenKind.Kw Keyword.Move)

joins_with_and : &[Token] -> usize -> bool
joins_with_and taken at =
  | at > 0 and taken[at - 1].kind == TokenKind.Dot                               = false
  | (taken.get at).is_some_and (t -> t.kind == TokenKind.Ident "and".to_string!) = (taken.get (at + 1)).is_some_and (n -> starts_an_operand $ &n.kind)
  | _                                                                            = false

binders : &[Token] -> usize -> bool -> &[FieldDecl] -> Vec (usize, usize, usize)
binders taken index starts fields = 'done
  | taken.get index is Some first =
    | first.kind == TokenKind.Backslash                                                         =
      found : Vec (usize, usize, usize) = Vec.new!
      at = index + 1
      loop
        Some t = taken.get at else break 'done Vec.new!
        | t.kind == TokenKind.Arrow   =
          break
        | t.kind == TokenKind.Newline =
          break 'done Vec.new!
        | binder_at taken at fields   = found.push $ (at, at, 1)
        at += 1
      spread : Vec (usize, usize, usize) = Vec.new!
      loop
        Some f = found.get spread.len! else break
        spread.push $ (f.0, at, 1)
      spread
    | opens_a_slot taken index and (bare_lambda_arrow $ (taken.split_at index).1) is Some arrow =
      stop = index + arrow
      spread : Vec (usize, usize, usize) = Vec.new!
      at = index
      loop
        | not (at < stop)           =
          break
        | binder_at taken at fields = spread.push $ (at, stop, 1)
        at += 1
      spread
    | not starts                                                                                = Vec.new!
    | first.kind == TokenKind.Or                                                                =
      found : Vec (usize, usize, usize) = Vec.new!
      in_pattern = false
      inner : usize = 0
      at = index + 1
      loop
        Some t = taken.get at else break
        | t.kind == TokenKind.LBrace                                                                                                       =
          inner += 1
        | t.kind == TokenKind.RBrace                                                                                                       =
          inner = inner.saturating_sub 1
        | t.kind == TokenKind.Eq and inner == 0 or t.kind == TokenKind.Newline or t.kind == TokenKind.Indent or t.kind == TokenKind.Dedent =
          break
        | t.kind == TokenKind.Kw Keyword.Is                                                                                                =
          in_pattern = true
        | (t.kind == TokenKind.AndAnd or t.kind == TokenKind.OrOr or joins_with_and taken at) and inner == 0                               =
          in_pattern = false
        | in_pattern and binder_at taken at fields and not (inner > 0 and (taken.get (at + 1)).is_some_and (n -> n.kind == TokenKind.Eq))  = found.push $ (at, at, 1)
        at += 1
      found
    | _                                                                                         =
      found : Vec (usize, usize, usize) = Vec.new!
      inner : usize = 0
      typed = false
      at = index
      loop
        Some t = taken.get at else break 'done Vec.new!
        | t.kind == TokenKind.LBrace                                                                                                                                           =
          inner += 1
        | t.kind == TokenKind.RBrace                                                                                                                                           =
          inner = inner.saturating_sub 1
        | t.kind == TokenKind.Eq and inner == 0                                                                                                                                =
          break
        | inner == 0 and (t.kind == TokenKind.ColonEq or t.kind == TokenKind.Newline or t.kind == TokenKind.Indent or t.kind == TokenKind.Dedent or t.kind == TokenKind.Arrow) =
          break 'done Vec.new!
        | t.kind == TokenKind.Colon and inner == 0                                                                                                                             =
          typed = true
        | not typed and binder_at taken at fields and not (inner > 0 and (taken.get (at + 1)).is_some_and (n -> n.kind == TokenKind.Eq))                                       = found.push $ (at, at, 0)
        at += 1
      settled : Vec (usize, usize, usize) = Vec.new!
      loop
        Some f = found.get settled.len! else break
        settled.push $ (f.0, at, 0)
      settled
  | _                             = Vec.new!

hole_parts : &[StrPart] -> &[FieldDecl] -> Vec StrPart
hole_parts parts fields =
  out : Vec StrPart = Vec.new!
  it = parts.iter!
  loop
    Some part = it.next! else break
    | part is StrPart.Interp { tokens, spec } = out.push $ StrPart.Interp tokens: (hole_tokens tokens fields) spec: spec.clone!
    | _                                       = out.push $ part.clone!
  out

hole_tokens : &[Token] -> &[FieldDecl] -> Vec Token
hole_tokens taken fields =
  out : Vec Token = Vec.new!
  index : usize   = 0
  loop
    Some t = taken.get index else break
    named     = match_field (&t.kind) fields
    after_dot = index > 0 and (taken.get (index - 1)).is_some_and (q -> q.kind == TokenKind.Dot or q.kind == TokenKind.ColonColon or q.kind == TokenKind.At)
    labelled  = (taken.get (index + 1)).is_some_and (n -> n.kind == TokenKind.Eq)
    | &t.kind is TokenKind.Str { parts, raw }  =
      mut shown = t.clone!
      shown.kind = TokenKind.Str
        parts: hole_parts parts fields
        raw: raw.clone!
      out.push shown
    | named and not after_dot and not labelled =
      out.push $ synthetic (TokenKind.Kw Keyword.SelfValue) t.span t.ws_before
      out.push $ synthetic TokenKind.Dot t.span false
      out.push $ synthetic t.kind.clone! t.span false
    | _                                        = out.push t.clone!
    index += 1
  out

match_field : &TokenKind -> &[FieldDecl] -> bool
match_field (TokenKind.Ident text) fields = fields.iter!.any (f -> &f.name.text == text)
match_field _ _ = false
```

`signature_line` recognises `name :` at the start of a member, and `lower_member` rewrites
and parses one method of the record itself.

```voltaic
pub(crate) signature_line : &Parser -> bool
signature_line p =
  at    = vis_width p
  named = (p.peek_at at).is_some_and (t -> lowercase_name $ &t.kind)
  named and (p.peek_at (at + 1)).is_some_and (t -> t.kind == TokenKind.Colon)

pub(crate) lower_member : &mut Parser -> &[FieldDecl] -> &[String] -> ()
lower_member p fields args =
  owner = p.member_owner.clone!.unwrap_or_default!
  head : Vec Token = Vec.new!
  public = false
  chosen = Visibility.Private
  public_start : usize = 0
  'done
    | signature_line p =
      head = take_member p
      | split_visibility head is Some found =
        chosen       = found.0
        public_start = found.1
        public       = true
      p.skip_separators!
      | not member_line p =
        p.r#errors.push $ ParseError.r#with Code.ExpectedName "expected the member's equation after its signature".to_string! p.peek_span!
        break 'done ()
      Some first = head.first! else break 'done ()
      head.push $ synthetic TokenKind.Newline first.span false
    taken = take_member p
    | split_visibility taken is Some found =
      chosen       = found.0
      public_start = found.1
      public       = true
    built = member_tokens taken (&owner) args fields (receiver_slot $ head) false
    | built is Err e =
      p.r#errors.push e.clone!
      ()
    | _              =
      | built is Ok rest =
        implicit = head.len! > 1 and not head.iter!.any (t -> t.kind == TokenKind.Kw Keyword.SelfValue)
        toks     = head
        toks.extend rest
        end = taken.last!.map_or 0 (t -> t.span.1)
        toks.push $ synthetic TokenKind.Eof (end, end) false
        sub = Parser.new $ &toks
        sub.fixities = p.fixities.clone!
        sub.legacy_data = p.legacy_data
        sub.implicit_receiver = implicit
        found = sub.function (&[])
        p.labels.append (&mut sub.labels)
        | found is Ok decl =
          mut marked = decl.clone!
          marked.member = true
          | public =
            marked.visibility = chosen.clone!
            marked.span = (public_start, marked.span.1)
          p.queued.push $ Item.Fn marked
        | found is Err e   = p.r#errors.push e.clone!
        p.r#errors.extend (sub.r#errors.split_off 0)
        ()
      | _                = ()
      ()
```

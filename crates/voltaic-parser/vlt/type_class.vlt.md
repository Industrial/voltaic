# Classes and instances

`class_body` reads the members of a `class` or an instance, and `class_decl` the class
itself with its parameters and superclasses.

```voltaic
@!voltaic::propagate

import voltaic_lexer::Trivia

import crate::ParseError
import crate::block::reaches_a_fat_arrow
import crate::datatype::generalise
import crate::expr::parse_expr
import crate::item::{visibility, walk_item_for_tails}
import crate::operand::receiver
import crate::signature::{capture_type, param_arrow, ret_arrow, type_app}
import crate::token::{substitute_var, token_text}

pub(crate) type ClassBody = (Vec ClassMember, Vec (String, SignatureHead))

pub(crate) class_body : &mut Parser -> &MethodContext -> Result ClassBody ParseError
class_body p ctx =
  mut members = Vec::new ()
  mut heads   = Vec::new ()
  opens       = p.check (&TokenKind::Newline) && (p.peek_at 1).is_some_and (\t -> t.kind == TokenKind::Indent)
  | !opens =
    return Ok (members, heads)
  p.advance ()
  p.advance ()
  loop
    p.skip_separators ()
    | p.check (&TokenKind::Dedent) || p.at_eof () =
      break
    parsed = class_member p ctx
    members.push parsed.0
    | parsed.1 is Some stated = heads.push stated
  (p.expect (&TokenKind::Dedent) "expected the body to end")?
  Ok (members, heads)

pub(crate) class_decl : &mut Parser -> Vec Trivia -> usize -> Visibility -> Result ClassDecl ParseError
class_decl p leading start visibility =
  (p.expect (&TokenKind::Kw Keyword::Class) "expected `class`")?
  supers     = class_supers p
  name       = p.ident "expected the class's name"
  mut params = Vec::new ()
  loop
    Some param = p.try_ident () else break
    params.push param
  ctx  = MethodContext::for_class $ &params
  body = class_body p $ &ctx
  Ok (ClassDecl {
    name,
    params,
    supers,
    members = body.0,
    heads = body.1,
    visibility,
    is_unsafe = false,
    span = (start, p.prev_span ().1),
    leading,
  })
```

`class_member` reads one member: an associated type, an associated constant, or a method
with its signature head, which instance members borrow.

```voltaic
pub(crate) class_member : &mut Parser -> &MethodContext -> Result (ClassMember, Option (String, SignatureHead)) ParseError
class_member p ctx =
  leading           = p.peek_leading ()
  start             = p.peek_span ().0
  member_visibility = visibility p
  | p.check (&TokenKind::Kw Keyword::Type) =
    p.advance ()
    assoc = p.ident "expected a name after `type`"
    generics =
      | p.check (&TokenKind::Lt) =
        opened = p.peek_span ()
        Some text = angle_group p else return Err $ ParseError::expected "this associated type's generic parameters are not closed" opened
        Some text
      | _                        = None
    value =
      | p.check (&TokenKind::Eq) =
        p.advance ()
        Some $ capture_type p "expected the associated type's definition" TypeStop::Greedy
      | _                        = None
    (p.newline_with_trailing "expected a line break after the associated type")?
    return Ok (ClassMember::AssocType {
      name = assoc,
      generics,
      value,
      leading,
    }, None)

  | p.check (&TokenKind::Kw Keyword::Const) =
    p.advance ()
    assoc = p.ident "expected a name after `const`"
    (p.expect (&TokenKind::Colon) "expected `:` after the constant's name")?
    ty = capture_type p "expected the constant's type" TypeStop::Greedy
    value =
      | p.check (&TokenKind::Eq) =
        p.advance ()
        Some $ parse_expr p 0
      | _                        = None
    (p.newline_with_trailing "expected a line break after the associated constant")?
    return Ok (ClassMember::AssocConst {
      name = assoc,
      ty,
      value,
      visibility = member_visibility,
      leading,
    }, None)
  reserved = ctx.reserved ()
  TokenKind::Ident peeked = &p.peek ().kind else return Err $ ParseError::r#with Code::ExpectedName ("expected a member's name".to_string ()) (p.peek_span ())
  name = Ident {
    text = peeked.clone (),
    span = p.peek_span (),
  }
  has_signature = (p.peek_at 1).is_some_and (\t -> t.kind == TokenKind::Colon)
  | !has_signature =
    taken        = p.peeked_name "expected a member's name"
    mut inferred = p.unsigned_equations taken leading start (&reserved) false
    inferred.visibility := member_visibility
    receiver $ &mut inferred.sig
    return Ok (ClassMember::Method inferred, None)
  declared = p.ident "expected a member's name"
  mut head = p.signature_head (&declared)
  self_receiver $ &mut head
  mut decl = p.equations name leading start (&head) (&reserved) true
  decl.visibility := member_visibility
  receiver $ &mut decl.sig
  mut it = (&ctx.vars).into_iter ()
  loop
    Some pair = it.next () else break
    substitute_var (&mut decl.sig) (&pair.0) (&pair.1)
  Ok (ClassMember::Method decl, Some (declared.text, head))
```

`self_receiver` writes a `Self` receiver type as Rust's receiver. `as_method` and
`sign_member` are public for the driver: `sign_member` gives an unsigned instance member
the signature of its class's requirement, with the instance's types substituted for the
class's variables ([doc 57](<../../../docs/57 - 63 - Instance Inference.md>)).

```voltaic
pub(crate) self_receiver : &mut SignatureHead -> ()
self_receiver sig =
  | sig.types.len () < 2 =
    return ()
  Some ty = sig.types.first_mut () else return ()
  spelled =
    | ty.text.trim () == "Self"      = "self"
    | ty.text.trim () == "&Self"     = "&self"
    | ty.text.trim () == "&mut Self" = "&mut self"
    | ty.text.trim () == "mut Self"  = "mut self"
    | _                              =
      return ()
  ty.text := spelled.to_string ()
  ()

pub as_method : &mut voltaic_ast::Signature -> ()
as_method sig =
  receiver sig
  ()

pub sign_member : &SignatureHead -> &TypeApp -> &mut FnDecl -> bool
sign_member head target decl =
  Some split = head.types.split_last () else return false
  | split.1.len () != decl.sig.params.len () =
    return false
  ctx = MethodContext::for_instance $ &target.vars ()
  mut it = (0..decl.sig.params.len ()).into_iter ()
  loop
    Some at = it.next () else break
    | decl.sig.params[at].name.text.starts_with "__vlt_a" =
      decl.sig.params[at].name.text := format! \-> "__vlt_a{at}"
    decl.sig.params[at].ty := Some $ param_arrow $ &split.1[at]
  decl.sig.ret := Some $ ret_arrow split.0
  decl.sig.r#given := head.r#given.clone ()
  decl.sig.predicates := head.predicates.clone ()
  decl.sig.ensures := head.ensures.clone ().map Box::new
  generalise (&mut decl.sig) (&head.bounds) (&ctx.reserved ())
  decl.sig.is_const := head.is_const
  decl.sig.is_async := head.is_async
  decl.sig.is_unsafe := head.is_unsafe
  decl.sig.abi := head.abi.clone ()
  receiver $ &mut decl.sig
  mut it = (&ctx.vars).into_iter ()
  loop
    Some pair = it.next () else break
    substitute_var (&mut decl.sig) (&pair.0) (&pair.1)
  true
```

`class_supers` reads superclasses, `constraints` the bounds before `=>`, and `given_clause`
an effect row after `given`. A bound that is more than `Trait var` is read by
`wide_constraints`: the trait with juxtaposed arguments and the variable last,
`Into String t`, `IntoIterator (Item = u64) i`, `FnMut (a -> b) f`, or `?Sized t`, which
is what replaces `given <…>` ([#523](<../../../docs/141 - Names, Records and Declarations.md#41-the-40-spelling>)).
`entry_constraint` writes one entry's trait as Rust, its type variables named as the
signature's generics are. `angle_group` reads an angle-bracketed group as text.

```voltaic
pub(crate) class_supers : &mut Parser -> Result (Vec Ident) ParseError
class_supers p =
  mark          = p.position ()
  mut found     = Vec::new ()
  parenthesised = p.check (&TokenKind::LParen)
  | parenthesised = p.advance ()
  loop
    Some name = p.try_ident () else break
    found.push name
    | !p.check (&TokenKind::Comma) =
      break
    p.advance ()
  | parenthesised && p.check (&TokenKind::RParen) = p.advance ()

  | found.is_empty () || !p.check (&TokenKind::FatArrow) =
    p.rewind mark
    return Ok $ Vec::new ()
  p.advance ()
  Ok found

pub(crate) constraints : &mut Parser -> Result (Vec Constraint) ParseError
constraints p =
  mark          = p.position ()
  mut found     = Vec::new ()
  parenthesised = p.check (&TokenKind::LParen)
  | parenthesised = p.advance ()
  loop
    start = p.peek_span ().0
    Some trait_name = p.try_ident () else break
    Some var = p.try_ident () else break
    found.push (Constraint {
      trait_name,
      var,
      span = (start, p.prev_span ().1),
    })
    | !p.check (&TokenKind::Comma) =
      break
    p.advance ()
  | parenthesised && p.check (&TokenKind::RParen) = p.advance ()

  | found.is_empty () || !p.check (&TokenKind::FatArrow) =
    p.rewind mark
    | wide_constraints p is Some widened =
      return Ok $ with_const_lengths p mark widened
    Some span = reaches_a_fat_arrow p else return Ok $ with_const_lengths p mark (Vec::new ())
    mut scanning = true
    loop
      | !scanning =
        break

      | &p.peek ().kind is TokenKind::Newline or TokenKind::Indent or TokenKind::Dedent or TokenKind::Eof =
        scanning := false
      | _                                                                                                 = p.advance ()
    return Err $ ParseError::with_help Code::BoundClauseShape "a `=>` here is a bound clause, and this is not one" "a bound is a trait, its arguments and the variable it bounds, the variable last: `Ord t =>`, `Into String t =>`, `From t u =>`, `IntoIterator (Item = u64) i =>`, `?Sized t =>`, or several separated by commas. A bound on a path (`i.IntoIter: Clone`) or between two lifetimes (`'b: 'a`) goes in the signature's `where`" span
  p.advance ()
  | reaches_a_fat_arrow p is Some second =
    return Err $ chained_bounds p (found.as_slice ()) second
  Ok $ with_const_lengths p mark found

wide_constraints : &mut Parser -> Option (Vec Constraint)
wide_constraints p =
  mark    = p.position ()
  grouped = p.check (&TokenKind::LParen) && closes_before_the_arrow p
  | grouped = p.advance ()
  mut entries : Vec (Vec Token) = Vec::new ()
  mut current : Vec Token = Vec::new ()
  mut depth : i32 = 0
  loop
    t = p.peek ().clone ()
    | t.kind == TokenKind::Newline || t.kind == TokenKind::Indent || t.kind == TokenKind::Dedent || t.kind == TokenKind::Eof =
      p.rewind mark
      return None

    | grouped && depth == 0 && t.kind == TokenKind::RParen =
      p.advance ()
      | !p.check (&TokenKind::FatArrow) =
        p.rewind mark
        return None
      p.advance ()
      break

    | !grouped && depth == 0 && t.kind == TokenKind::FatArrow =
      p.advance ()
      break

    | depth == 0 && t.kind == TokenKind::Comma =
      entries.push (std::mem::take $ &mut current)
      p.advance ()
      continue

    | t.kind == TokenKind::LParen || t.kind == TokenKind::LBracket =
      depth += 1
    | t.kind == TokenKind::RParen || t.kind == TokenKind::RBracket =
      depth -= 1
    | _                                                            = ()
    current.push t
    p.advance ()
  entries.push current
  mut found : Vec Constraint = Vec::new ()
  mut it = entries.iter ()
  loop
    Some entry = it.next () else break
    Some made = entry_constraint $ entry.as_slice () else return rewound p mark
    found.push made
  Some found

rewound : &mut Parser -> usize -> Option (Vec Constraint)
rewound p mark =
  p.rewind mark
  None

closes_before_the_arrow : &Parser -> bool
closes_before_the_arrow p =
  mut depth : i32 = 0
  mut i : usize   = 0
  loop
    Some t = p.peek_at i else return false
    | t.kind == TokenKind::Newline || t.kind == TokenKind::Eof =
      return false

    | t.kind == TokenKind::LParen =
      depth += 1
    | t.kind == TokenKind::RParen =
      depth -= 1
      | depth == 0 =
        return (p.peek_at (i + 1)).is_some_and (\n -> n.kind == TokenKind::FatArrow)
    | _                           = ()
    i += 1

entry_constraint : &[Token] -> Option Constraint
entry_constraint toks =
  | toks.len () < 2 =
    return None
  last = &toks[toks.len () - 1]
  TokenKind::Ident var = &last.kind else return None
  | !var.chars ().next ().is_some_and char::is_lowercase =
    return None
  questioned = toks[0].kind == TokenKind::Question
  body =
    | questioned = &toks[1..toks.len () - 1]
    | _          = &toks[0..toks.len () - 1]
  first = body.first ()?
  | !crate::signature::names_a_segment (&first.kind) =
    return None
  mut text = String::new ()
  mut it = body.iter ()
  loop
    Some t = it.next () else break
    | t.ws_before && !text.is_empty () = text.push ' '

    | t.kind == TokenKind::Dot = text.push_str "::"
    | _                        = text.push_str (&token_text (&t.kind))
  shown     = crate::juxtapose::juxtapose $ &crate::signature::lowered_arrows (&text)
  mut bound = shown.clone ()
  mut vars = (crate::signature::type_vars $ &[shown.as_str ()]).into_iter ()
  loop
    Some v = vars.next () else break
    | !v.starts_with '\'' = bound := crate::item::rewritten (&bound) (&v) $ &crate::signature::rust_generic (&v)
  | questioned = bound.insert 0 '?'
  start = toks[0].span.0
  Some (Constraint {
    trait_name = Ident {
      text = bound,
      span = (start, body[body.len () - 1].span.1),
    },
    var = Ident {
      text = var.clone (),
      span = last.span,
    },
    span = (start, last.span.1),
  })
```

`with_const_lengths` is the array-length synthesis
([#523](<../../../docs/141 - Names, Records and Declarations.md#41-the-40-spelling>), Q6):
in a signature, an `ALL_CAPS` name in an array's length that no `const` or binding in the
file declares is a `const N: usize` parameter, as `given <const N: usize>` wrote it. It is
recorded as a bound whose trait is `const`, which `generalise` turns into the parameter; a
signature is told from the other places a clause is read by the `:` before it.
`declared_value` is the scan of the file for the name.

```voltaic
with_const_lengths : &mut Parser -> usize -> Vec Constraint -> Vec Constraint
with_const_lengths p mark found =
  | mark == 0 =
    return found
  here = p.position ()
  p.rewind (mark - 1)
  signed = p.check (&TokenKind::Colon)
  p.rewind here
  | !signed =
    return found
  mut names : Vec Ident = Vec::new ()
  mut i : usize         = 0
  loop
    Some t = p.peek_at i else break
    | t.kind == TokenKind::Newline || t.kind == TokenKind::Eof =
      break
    length = t.kind == TokenKind::Semi && (p.peek_at (i + 2)).is_some_and (\c -> c.kind == TokenKind::RBracket)
    | length && (p.peek_at (i + 1)).is_some_and (\n -> all_caps $ &n.kind) =
      Some n = p.peek_at (i + 1) else break
      TokenKind::Ident named = &n.kind else break
      | !names.iter ().any (\held -> &held.text == named) = names.push (Ident {
        text = named.clone (),
        span = n.span,
      })
    i += 1
  mut out = found
  mut it = names.into_iter ()
  loop
    Some name = it.next () else break
    | declared_value p $ &name.text =
      continue
    out.push (Constraint {
      trait_name = Ident {
        text = "const".to_string (),
        span = name.span,
      },
      span = name.span,
      var = name,
    })
  out

all_caps : &TokenKind -> bool
all_caps (TokenKind::Ident text) = text.chars ().next ().is_some_and char::is_uppercase && text.chars ().all (\c -> c.is_uppercase () || c.is_ascii_digit () || c == '_')
all_caps _ = false

declared_value : &mut Parser -> &str -> bool
declared_value p name =
  mark = p.position ()
  p.rewind 0
  mut i : usize = 0
  mut found     = false
  wanted        = TokenKind::Ident $ name.to_string ()
  loop
    Some t = p.peek_at i else break
    starts_a_line = i == 0 || (p.peek_at (i - 1)).is_some_and (\b -> b.kind == TokenKind::Newline || b.kind == TokenKind::Indent || b.kind == TokenKind::Dedent || b.kind == TokenKind::Kw Keyword::Const || b.kind == TokenKind::Kw Keyword::Static || b.kind == TokenKind::Kw Keyword::Pub)
    binds         = (p.peek_at (i + 1)).is_some_and (\n -> n.kind == TokenKind::Colon || n.kind == TokenKind::Eq)
    | t.kind == wanted && starts_a_line && binds =
      found := true
      break
    i += 1
  p.rewind mark
  found

chained_bounds : &mut Parser -> &[Constraint] -> voltaic_lexer::Span -> ParseError
chained_bounds p first second =
  mut listed : Vec String = (first.iter ().map (\c -> format! \-> "{c.trait_name.text} {c.var.text}")).collect ()
  loop
    Some _next = reaches_a_fat_arrow p else break
    parenthesised = p.check (&TokenKind::LParen)
    | parenthesised = p.advance ()
    loop
      Some trait_name = p.try_ident () else break
      Some var = p.try_ident () else break
      listed.push (format! \-> "{trait_name.text} {var.text}")
      | !p.check (&TokenKind::Comma) =
        break
      p.advance ()
    | parenthesised && p.check (&TokenKind::RParen) = p.advance ()

    | !p.check (&TokenKind::FatArrow) =
      break
    p.advance ()
  loop
    | &p.peek ().kind is TokenKind::Newline or TokenKind::Indent or TokenKind::Dedent or TokenKind::Eof =
      break
    p.advance ()
  joined = listed.join ", "
  ParseError::with_help Code::BoundClauseShape "a signature has one bound clause, and this `=>` begins a second" (format! \-> "a bound clause lists every bound once, separated by commas: `({joined}) =>`") second

pub(crate) given_clause : &mut Parser -> Result (Option String) ParseError
given_clause p =
  | !p.check (&TokenKind::Kw Keyword::Given) =
    return Ok None
  opened = p.peek_span ()
  p.advance ()
  | !p.check (&TokenKind::Lt) =
    return Err $ ParseError::with_help Code::BoundClauseShape "expected `<` after `given`" "`given` carries Rust's own generic parameter list, verbatim and in angle brackets: `given <const N: usize>`, `given <T: Display, I: IntoIterator<Item = T>>`" (p.peek_span ())
  Some text = angle_group p else return Err $ ParseError::with_help Code::BoundClauseShape "this `given` clause is not closed" "a `given` clause runs from `<` to the `>` that matches it, on one line, and the spine follows it" opened
  Ok $ Some text

pub(crate) angle_group : &mut Parser -> Option String
angle_group p =
  mut depth : i32 = 0
  mut text        = String::new ()
  loop
    kind = &p.peek ().kind
    at_end =
      | kind is TokenKind::Newline or TokenKind::Indent or TokenKind::Dedent or TokenKind::Eof = true
      | _                                                                                      = false
    | at_end =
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

    | p.peek ().ws_before && !text.is_empty () = text.push ' '
    text.push_str (&token_text kind)
    p.advance ()
    | depth <= 0 =
      break
  Some text
```

`instance_decl` reads an `instance` with its class, target, constraints and members, and
`walk_member_for_tails` checks its members for `return` in callback tails.

```voltaic
pub(crate) instance_decl : &mut Parser -> Vec Trivia -> usize -> Result InstanceDecl ParseError
instance_decl p leading start =
  (p.expect (&TokenKind::Kw Keyword::Instance) "expected `instance`")?
  binder = given_clause p
  limits =
    | binder.is_some () = Vec::new ()
    | _                 = constraints p
  grouped = p.check (&TokenKind::LParen)
  first   = type_app p
  split =
    | grouped                      = (None, first)
    | p.check (&TokenKind::LParen) = (Some first, type_app p)
    | first.args.is_empty ()       = (None, first)
    | _                            =
      mut args  = first.args.clone ()
      head      = args.pop ().expect "the argument list is not empty"
      class_end = args.last ().map_or first.head.span.1 (\a -> a.span.1)
      class_app = TypeApp {
        head = first.head.clone (),
        args,
        span = (first.head.span.0, class_end),
      }
      target_app = TypeApp {
        head = head.clone (),
        args = Vec::new (),
        span = head.span,
      }
      (Some class_app, target_app)
  implemented = split.0
  target      = split.1
  ctx         = MethodContext::for_instance $ &target.vars ()
  body        = class_body p $ &ctx
  members     = body.0
  Ok (InstanceDecl {
    r#class = implemented,
    target,
    constraints = limits,
    r#given = binder,
    members,
    is_unsafe = false,
    span = (start, p.prev_span ().1),
    leading,
  })

pub(crate) walk_member_for_tails : &ClassMember -> &mut Vec ParseError -> ()
walk_member_for_tails member problems =
  | member is ClassMember::Method decl = walk_item_for_tails (&Item::Fn (decl.clone ())) problems
  ()
```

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
import crate::signature::{capture_type, type_app}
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
    decl.sig.params[at].ty := Some $ split.1[at].clone ()
  decl.sig.ret := Some $ split.0.clone ()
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
an effect row after `given`. `angle_group` reads an angle-bracketed group as text.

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
    Some span = reaches_a_fat_arrow p else return Ok $ Vec::new ()
    mut scanning = true
    loop
      | !scanning =
        break

      | &p.peek ().kind is TokenKind::Newline or TokenKind::Indent or TokenKind::Dedent or TokenKind::Eof =
        scanning := false
      | _                                                                                                 = p.advance ()
    return Err $ ParseError::with_help Code::BoundClauseShape "a `=>` here is a bound clause, and this is not one" "doc 18 §2.2 reads a bound as a trait and the variable it bounds, each a bare name: `Ord t =>`, or `Ord t, Clone t =>`. A trait with type arguments (`Into<String> t`), a path on the left (`Clone i::IntoIter`), a `?Sized`, and a bound between two lifetimes are all out of reach — `docs/GRAMMAR.md` grades them, and inline Rust is the hatch" span
  p.advance ()
  | reaches_a_fat_arrow p is Some second =
    return Err $ chained_bounds p (found.as_slice ()) second
  Ok found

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

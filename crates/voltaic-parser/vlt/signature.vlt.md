# Signatures and equations

`capture_type` reads a type as text, stopping where the `TypeStop` says: at the end of an
atom or as far as a type can go. Types are kept as text because Voltaic writes them through
to Rust. `open_record` reads an anonymous record type.

A type is always a path, so a `.` glued between two names in one is Rust's `::`
([#512](<../../../docs/141 - Names, Records and Declarations.md#14-the-lowering>)):
`std.sync.Mutex` is captured as `std::sync::Mutex` and `Self.Item` as `Self::Item`.
`dotted_segment` is that test, shared with the other positions that are always paths:
imports, associated definitions, constructor patterns, instance heads and `deriving`.

```voltaic
@!voltaic::propagate

import voltaic_ast::primitive_type
import voltaic_diag::Span
import voltaic_lexer::{TokenKind, Trivia, TriviaKind}

import crate::ParseError
import crate::juxtapose::juxtapose
import crate::operand::ungrouped
import crate::token::{is_word, token_text}
import crate::where_clause::{where_body, where_locals}

pub(crate) can_end_a_type : &TokenKind -> bool
can_end_a_type (TokenKind::Ident _ or TokenKind::Gt or TokenKind::Shr or TokenKind::Compose or TokenKind::RParen or TokenKind::RBracket) = true
can_end_a_type (TokenKind::Kw (Keyword::SelfType)) = true
can_end_a_type _ = false

pub(crate) dotted_segment : &Parser -> &TokenKind -> bool
dotted_segment p before =
  | !names_a_segment before || p.peek ().ws_before =
    return false
  (p.peek_at 1).is_some_and (\t -> !t.ws_before && names_a_segment (&t.kind))

pub(crate) names_a_segment : &TokenKind -> bool
names_a_segment (TokenKind::Ident _ or TokenKind::Kw (Keyword::SelfType)) = true
names_a_segment _ = false

pub(crate) capture_type : &mut Parser -> &str -> TypeStop -> Result TypeExpr ParseError
capture_type p message stop =
  start = p.peek_span ().0
  mut depth : i32 = 0
  mut text = String::new ()
  mut group_followed_a_name = false
  mut prev_was_a_name = false
  mut closed_a_named_group = false
  mut prev_kind = TokenKind::Eof
  mut records : Vec (String, String) = Vec::new ()
  loop
    kind = &p.peek ().kind
    arrow_continues =
      | kind is TokenKind::Arrow = closed_a_named_group
      | _                        = false
    | depth == 0 && stop == TypeStop::Atom && !text.is_empty () && p.peek ().ws_before && can_end_a_type (&prev_kind) && !arrow_continues =
      break
    spaced = p.peek ().ws_before
    | crate::unit::measured_word p is Some shown =
      | !text.is_empty () && spaced = text.push ' '
      text.push_str (&shown)
      prev_kind := TokenKind::Ident shown
      prev_was_a_name := true
      closed_a_named_group := false
      continue
    at_eof =
      | kind is TokenKind::Eof = true
      | _                      = false
    | at_eof =
      | depth > 0 =
        return Err $ ParseError::with_help Code::ExpectedType "this type's brackets are not closed" "a `<`, `(`, `[` or `{{` in a type is closed on the same line — a type runs to the end of its line and no further" (start, p.peek_span ().1)
      break
    crosses_a_line =
      | kind is TokenKind::Newline or TokenKind::Indent or TokenKind::Dedent = depth > 0
      | _                                                                    = false
    | crosses_a_line =
      return Err $ ParseError::with_help Code::ExpectedType "this type's brackets are not closed on this line" "a `<`, `(`, `[` or `{{` in a type is closed on the same line — a type runs to the end of its line and no further" (start, p.peek_span ().0)

    | depth == 0 =
      ends =
        | kind is TokenKind::Comma or TokenKind::RParen or TokenKind::Eq                         = true
        | kind is TokenKind::RBrace or TokenKind::Or                                             = true
        | kind is TokenKind::Str { .. } or TokenKind::RawStr { .. }                              = true
        | kind is TokenKind::Kw (Keyword::As)                                                    = true
        | kind is TokenKind::Kw (Keyword::Where)                                                 = true
        | kind is TokenKind::Arrow                                                               = !closed_a_named_group
        | kind is TokenKind::Newline or TokenKind::Indent or TokenKind::Dedent or TokenKind::Eof = true
        | kind is TokenKind::Gt or TokenKind::Shr or TokenKind::Compose or TokenKind::RBracket   = true
        | _                                                                                      = false
      | ends =
        break

    | kind is TokenKind::Dollar =
      return Err $ ParseError::with_help Code::ExpectedType "`$` has no place in a type" "a type is Rust's own spelling, and `$name` is a macro variable that only a `macro_rules!` body can hold. Write the type itself, such as `&str`" (p.peek_span ())

    | kind is TokenKind::LBrace =
      spaced_inner = !text.is_empty () && p.peek ().ws_before
      record       = (open_record p)?
      | spaced_inner = text.push ' '
      placeholder = format! \-> "__vlt_record{records.len ()}"
      text.push_str (&placeholder)
      records.push (placeholder, record)
      prev_kind := TokenKind::RParen
      prev_was_a_name := false
      closed_a_named_group := false
      continue

    | kind is TokenKind::Dot && dotted_segment p (&prev_kind) =
      text.push_str "::"
      prev_kind := TokenKind::ColonColon
      prev_was_a_name := false
      closed_a_named_group := false
      p.advance ()
      continue

    | kind is TokenKind::LParen                                                              =
      | depth == 0 =
        group_followed_a_name := prev_was_a_name && !p.peek ().ws_before
      depth += 1
    | kind is TokenKind::Lt or TokenKind::LBracket or TokenKind::LBrace                      =
      depth += 1
    | kind is TokenKind::Gt or TokenKind::RParen or TokenKind::RBracket or TokenKind::RBrace =
      depth -= 1
    | kind is TokenKind::Shr                                                                 =
      depth -= 2
    | kind is TokenKind::Compose                                                             =
      depth -= 3
    | _                                                                                      = ()
    is_rparen =
      | kind is TokenKind::RParen = true
      | _                         = false
    closed_a_named_group := is_rparen && group_followed_a_name
    prev_was_a_name :=
      | kind is TokenKind::Ident _ or TokenKind::Kw (Keyword::Fn) = true
      | _                                                         = false
    | !text.is_empty () && p.peek ().ws_before = text.push ' '
    text.push_str (&token_text kind)
    prev_kind := kind.clone ()
    p.advance ()
  | text.is_empty ()                                                  =
    return Err $ ParseError::r#with Code::ExpectedType message (p.peek_span ())
  | prev_kind is TokenKind::Minus                                     =
    return Err $ ParseError::r#with Code::ExpectedType message (p.peek_span ())
  | text.contains '<' && crate::juxtapose::juxtaposed (&text) != text =
    return Err $ ParseError::with_help Code::RetiredSpelling ("type arguments in `<…>` are no longer a spelling".to_string ()) "write the arguments by juxtaposition: `Vec<i32>` is `Vec i32`, `Map<K, V>` is `Map K V`, and a compound argument takes parentheses, as in `Vec (Vec i32)`. Lifetimes, const arguments and associated-type bindings (`Iterator<Item = X>`) have no juxtaposed spelling and keep `<…>`" (start, p.prev_span ().1)
  mut shown = ungrouped $ &(juxtapose $ &(lowered_arrows $ &text))
  mut it = records.iter ()
  loop
    Some held = it.next () else break
    shown := shown.replace (&held.0) (&held.1)
  Ok (TypeExpr {
    text = shown,
    span = (start, p.prev_span ().1),
  })

pub(crate) open_record : &mut Parser -> Result String ParseError
open_record p =
  start = p.peek_span ().0
  p.advance ()
  mut fields : Vec String = Vec::new ()
  mut names : Vec String  = Vec::new ()
  loop
    | p.check (&TokenKind::DotDot) =
      p.advance ()
      break

    | p.check (&TokenKind::RBrace) =
      return Err $ ParseError::with_help Code::ExpectedType "an open record ends in `..`" "`..` stands for the fields a record has and this function does not read. A record type with no `..` would be closed, and a closed record is a `data` declaration: write `{{ name String .. }}`" (p.peek_span ())
    Some name = p.try_ident () else return Err $ ParseError::with_help Code::ExpectedType "expected a field name or `..` in this record type" "an open record names each field it reads with its type, one after another, then `..`: `{{ name String age u32 .. }}`. A compound field type takes parentheses, as in `{{ tags (Vec String) .. }}`" (p.peek_span ())
    | names.contains (&name.text) =
      return Err $ ParseError::r#with Code::ExpectedType (format! \-> "`{name.text}` is named twice in this record type") name.span
    ty = (capture_type p "expected the field's type" TypeStop::Atom)?
    fields.push $ format! \-> "{name.text}: {ty.text}, "
    names.push name.text
  | fields.is_empty () =
    return Err $ ParseError::with_help Code::ExpectedType "this record type names no field" "an open record names the fields a function reads: `{{ name String .. }}`. A function that reads none takes any type, which is a type variable" (start, p.prev_span ().1)
  (p.expect (&TokenKind::RBrace) "expected `}}` to close the record type")?
  Ok $ format! \-> "{{ {(fields.concat ())}.. }}"
```

A function type is a parenthesised arrow, `(a -> b)`, and what Rust type it becomes depends
on where it stands ([#525](<../../../docs/141 - Names, Records and Declarations.md#61-the-40-spelling>)).
`lowered_arrows` writes every arrow group *inside* a type, before juxtaposition reads the
type's arguments, so `Vec (u8 -> u8)` keeps its group: a bare one is a `fn` pointer, and
a contextual prefix overrides that, so `fn (a -> b)` is the pointer, `dyn (a -> b)` is
`dyn Fn(a) -> b`, and `impl FnMut (a -> b)`, `dyn FnOnce (a -> b)` and a bound's
`FnMut (a -> b)` keep the trait they name. `arrow_family` reads that prefix off the text
already written and removes it; a bare group keeps its brackets around the pointer, unless
it is a tuple or array element, so juxtaposition and an enclosing arrow still read it as one
type. An arrow that is the whole type is left as it is, because
only its position knows what it is: `param_arrow`, `ret_arrow` and `field_arrow` decide it
for a parameter, a result and a field. A parameter's single arrow stays a Voltaic arrow,
which the emitter has always written as `impl Fn(a) -> b`; a curried one is written here,
uncurried, as signatures are. `arrow_parts` splits an arrow into its arguments and result,
and declines a Rust `fn(a) -> b` or `Fn(a) -> b`, which only looks like one.

```voltaic
pub(crate) lowered_arrows : &str -> String
lowered_arrows text =
  chars : Vec char = text.chars ().collect ()
  n = chars.len ()
  | n > 1 && chars[0] == '(' && group_close (&chars) 0 n == n - 1 =
    return format! \-> "({(lowered_span (&chars) 1 (n - 1))})"
  lowered_span (&chars) 0 n

lowered_span : &[char] -> usize -> usize -> String
lowered_span chars lo hi =
  mut out = String::new ()
  mut i   = lo
  loop
    | !(i < hi) =
      break

    | chars[i] != '(' =
      out.push chars[i]
      i += 1
      continue
    close = group_close chars i hi
    inner = lowered_span chars (i + 1) close
    parts = arrow_parts $ &inner
    | parts is Some found =
      family  = arrow_family $ &mut out
      lowered = rust_arrow (&family.0) $ &found
      before  = out.trim_end ().chars ().last ().unwrap_or ' '
      after   = (chars[(close + 1).min hi..hi].iter ().find (\c -> **c != ' ')).copied ().unwrap_or ' '
      element = before == ',' || before == '[' || before == '(' && (after == ',' || after == ')')
      | family.1 || element = out.push_str (&lowered)
      | _                   = out.push_str (&format! \-> "({lowered})")
    | _                   =
      out.push '('
      out.push_str (&inner)
      | close < hi = out.push ')'
    i := close + 1
  out

group_close : &[char] -> usize -> usize -> usize
group_close chars open hi =
  mut depth : i32 = 0
  mut i           = open
  loop
    | !(i < hi) =
      break

    | chars[i] == '(' =
      depth += 1
    | chars[i] == ')' =
      depth -= 1
      | depth == 0 =
        return i
    | _               = ()
    i += 1
  hi

arrow_family : &mut String -> (String, bool)
arrow_family out =
  kept  = out.trim_end ().len ()
  words = ["impl FnOnce", "impl FnMut", "impl Fn", "dyn FnOnce", "dyn FnMut", "dyn Fn", "FnOnce", "FnMut", "Fn", "dyn", "fn"]
  mut it = words.iter ()
  loop
    Some word = it.next () else break
    | !out[0..kept].ends_with word =
      continue
    at      = kept - word.len ()
    bounded = at == 0 || !out[0..at].chars ().last ().is_some_and (\c -> c.is_alphanumeric () || c == '_')
    | !bounded =
      continue
    out.truncate at
    | *word == "dyn" =
      return ("dyn Fn".to_string (), true)
    return (word.to_string (), true)
  ("fn".to_string (), false)

pub(crate) arrow_parts : &str -> Option (Vec String, String)
arrow_parts text =
  chars : Vec char = text.chars ().collect ()
  mut pieces : Vec String = Vec::new ()
  mut depth : i32 = 0
  mut start = 0
  mut i = 0
  loop
    | !(i < chars.len ()) =
      break
    c     = chars[i]
    arrow = c == '-' && chars.get (i + 1) == Some (&'>')
    | arrow && depth == 0 =
      piece : String = chars[start..i].iter ().collect ()
      pieces.push (piece.trim ().to_string ())
      i += 2
      start := i
      continue

    | arrow =
      i += 2
      continue

    | c == ',' && depth == 0 =
      return None

    | c is '(' or '[' or '<' =
      depth += 1
    | c is ')' or ']' or '>' =
      depth -= 1
    | _                      = ()
    i += 1
  | pieces.is_empty () =
    return None
  last : String = chars[start..chars.len ()].iter ().collect ()
  pieces.push (last.trim ().to_string ())
  | rust_function_type $ &pieces[0] =
    return None
  ret = pieces.pop ().unwrap_or_default ()
  | pieces.as_slice () is [only] && only == "()" =
    return Some (Vec::new (), ret)
  Some (pieces, ret)

rust_function_type : &str -> bool
rust_function_type piece = !piece.starts_with '(' && (piece.contains "fn(" || piece.contains "Fn(" || piece.contains "FnMut(" || piece.contains "FnOnce(")

pub(crate) rust_arrow : &str -> &(Vec String, String) -> String
rust_arrow family parts =
  args : Vec String = (parts.0.iter ().map (\a -> ungrouped a)).collect ()
  joined = args.join ", "
  ret = ungrouped $ &parts.1
  | ret == "()" = format! \-> "{family}({joined})"
  | _           = format! \-> "{family}({joined}) -> {ret}"

pub(crate) param_arrow : &TypeExpr -> TypeExpr
param_arrow ty =
  | arrow_parts (&ty.text) is Some parts && written_here (&parts) = TypeExpr {
    text = rust_arrow "impl Fn" $ &parts,
    span = ty.span,
  }
  | _                                                             = ty.clone ()

written_here : &(Vec String, String) -> bool
written_here parts = parts.0.len () != 1 || parts.0.iter ().any (\a -> a.starts_with '(')

pub(crate) ret_arrow : &TypeExpr -> TypeExpr
ret_arrow ty =
  | arrow_parts (&ty.text) is Some parts = TypeExpr {
    text = rust_arrow "impl Fn" $ &parts,
    span = ty.span,
  }
  | _                                    = ty.clone ()

pub(crate) field_arrow : TypeExpr -> TypeExpr
field_arrow ty =
  | arrow_parts (&ty.text) is Some parts = TypeExpr {
    text = rust_arrow "fn" $ &parts,
    span = ty.span,
  }
  | _                                    = ty
```

`clause` reads one equation after its parameters: `=` and a body, or a guarded run of
rows, then its `where` group. `settle_rung`, `lone_expression` and `settle_comment` collapse
one-line bodies.

```voltaic
pub(super) clause : Vec Pattern -> &Ident -> bool -> &mut Parser -> Result Clause ParseError
clause row _name _returns_unit p =
  start = row.first ().map_or (p.peek_span ().0) (\first -> first.span ().0)
  | p.opens_a_guard_list () =
    p.advance ()
    p.advance ()
    rungs : Vec Guard = (p.guards ().into_iter ().map settle_rung).collect ()
    (p.expect (&TokenKind::Dedent) "expected the guard list to end")?
    wheres = where_locals (&row) p
    return Ok (Clause {
      patterns = row,
      body = ClauseBody::Guarded rungs,
      wheres,
      span = (start, p.prev_span ().1),
      trailing = None,
      leading = Vec::new (),
      refinements = Vec::new (),
    })
  (p.expect (&TokenKind::Eq) "expected `=` after the equation's parameters, or an indented `|` guard list")?
  | !p.check (&TokenKind::Newline) =
    body     = p.inline_body ()
    trailing = p.newline_with_trailing "expected a line break after the body"
    wheres   = where_locals (&row) p
    return Ok (Clause {
      patterns = row,
      body = ClauseBody::Plain body,
      wheres,
      span = (start, p.prev_span ().1),
      trailing,
      leading = Vec::new (),
      refinements = Vec::new (),
    })
  after = p.newline_with_trailing "expected a line break after `=`"
  (p.expect_with Code::EmptyBody (&TokenKind::Indent) "expected an indented body")?
  settled  = settle_comment (p.statements ()) after
  block    = settled.0
  trailing = settled.1
  wheres =
    | p.check (&TokenKind::Kw Keyword::Where) = where_body (&row) p
    | _                                       = where_locals (&row) p
  Ok (Clause {
    patterns = row,
    body = ClauseBody::Plain $ block.clone (),
    wheres,
    span = (start, p.prev_span ().1),
    trailing,
    leading = Vec::new (),
    refinements = Vec::new (),
  })

pub(crate) settle_rung : Guard -> Guard
settle_rung rung =
  settled =
    | rung.body.sole_expression () is Some (Expr::Block { label = None, body, .. }) = lone_expression body
    | _                                                                             = None
  | settled is Some body = Guard {
    body,
    ...rung
  }
  | settled is None      = rung

pub(crate) lone_expression : &Block -> Option Block
lone_expression block =
  | block.stmts.as_slice () is [only] && only.leading.is_empty () && only.trailing.is_none () && !only.expr.is_statement_form () = Some (Block {
    stmts = vec! \-> only.clone (),
    span = only.span,
  })
  | _                                                                                                                            = None

pub(crate) settle_comment : Block -> Option Trivia -> (Block, Option Trivia)
settle_comment block trailing =
  moves =
    | block.stmts.as_slice () is [only] = trailing.is_none () && only.trailing.is_some () && only.leading.is_empty () && !only.expr.is_statement_form ()
    | _                                 = false
  | !moves =
    return (block, trailing)
  mut block = block
  comment   = block.stmts[0].trailing.take ()
  (block, comment)
```

`signature_from` pairs a signature's types with an equation's parameters into a
`Signature`, and `signature_receiverless` does the same for a member with no receiver.

```voltaic
pub(crate) rust_generic : &str -> String
rust_generic name =
  | name.starts_with '\'' =
    return name.to_string ()
  name.to_uppercase ()

pub(crate) signature_from : &[TypeExpr] -> &[Pattern] -> Span -> Result Signature ParseError
signature_from spine bound span =
  split       = spine.split_last ().expect "parse_spine returns at least one type"
  ret         = split.0
  arrow_types = split.1
  arrows      = arrow_types.len ()
  names       = bound.len ()
  | arrows != names =
    detail =
      | names < arrows = format! \-> "the signature takes {arrows}, but this equation binds {names}"
      | _              = format! \-> "this equation binds {names}, but the signature takes {arrows}"
    message = format! \-> "the signature and the equation disagree about arity: {detail}"
    return Err $ ParseError::r#with Code::ExpectedName message span
  mut params = Vec::new ()
  mut it = (bound.iter ().zip arrow_types).enumerate ()
  loop
    Some entry = it.next () else break
    i      = entry.0
    row    = entry.1
    binder = row.0
    ty     = row.1
    lends_its_name =
      | binder is Pattern::Binding ident = !ident.text.chars ().next ().is_some_and char::is_uppercase
      | _                                = false
    name =
      | lends_its_name =
        | binder is Pattern::Binding ident = ident.clone ()
        | _                                = Ident {
          text = format! \-> "__vlt_a{i}",
          span = binder.span (),
        }
      | _              = Ident {
        text = format! \-> "__vlt_a{i}",
        span = binder.span (),
      }
    params.push (Param {
      name,
      ty = Some $ param_arrow ty,
      span = binder.span (),
    })
  Ok (Signature {
    params,
    ret = Some $ ret_arrow ret,
    generics = Vec::new (),
    is_const = false,
    is_async = false,
    is_unsafe = false,
    abi = None,
    bounds = Vec::new (),
    r#given = None,
    predicates = None,
    ensures = None,
    span,
  })

pub(crate) signature_receiverless : bool -> &[TypeExpr] -> &[Pattern] -> Span -> Result Signature ParseError
signature_receiverless implicit spine bound span =
  | !implicit || bound.len () != spine.len () =
    return signature_from spine bound span
  Some split = bound.split_first () else return signature_from spine bound span
  | split.0 is Pattern::Receiver { .. } =
    mut sig = signature_from spine split.1 span
    sig.params.insert 0 (Param {
      name = Ident {
        text = "self".to_string (),
        span = split.0.span (),
      },
      ty = None,
      span = (split.0.span ().0, split.0.span ().0),
    })
    return Ok sig
  built = signature_from spine bound span
  Ok built
```

`lend_names` names each parameter of the generated function after the binder the equations
use for it, when every equation that mentions the name binds it there, and `__vlt_aN`
otherwise. `sole_equation_attributes` refuses an attribute that would have no `match` arm to
sit on.

```voltaic
pub(crate) lend_names : &mut Signature -> &[Clause] -> &[(usize, usize)] -> &Parser -> ()
lend_names sig clauses ranges p =
  mut taken : Vec String = Vec::new ()
  mut it = (0..sig.params.len ()).into_iter ()
  loop
    Some i = it.next () else break
    mut chosen = format! \-> "__vlt_a{i}"
    mut it1 = clauses.into_iter ()
    loop
      Some clause = it1.next () else break
      | clause.patterns.get i is Some (Pattern::Binding ident) && lendable (&ident.text) i clauses ranges p && !taken.contains (&ident.text) =
        chosen := ident.text.clone ()
        break
    taken.push (chosen.clone ())
    sig.params[i].name.text := chosen
  ()

pub(crate) sole_equation_attributes : &[Clause] -> Result () ParseError
sole_equation_attributes clauses =
  [only] = clauses else return Ok ()
  | !only.patterns.iter ().all Pattern::is_irrefutable =
    return Ok ()
  Some attribute = only.leading.iter ().find (\t -> t.kind == TriviaKind::Attribute) else return Ok ()
  message = "an attribute above an equation goes on that equation's `match` arm, and a single equation that binds every parameter has no arm: attributes go above the signature".to_string ()
  Err $ ParseError::r#with Code::ExpectedName message attribute.span

pub(crate) lendable : &str -> usize -> &[Clause] -> &[(usize, usize)] -> &Parser -> bool
lendable name i clauses ranges p =
  | name.chars ().next ().is_some_and char::is_uppercase =
    return false
  mut it = clauses.iter ().zip (ranges.iter ())
  loop
    Some pair = it.next () else break
    clause = pair.0
    range  = pair.1
    binds =
      | clause.patterns.get i is Some (Pattern::Binding ident) = ident.text == name
      | _                                                      = false
    | !binds && p.mentions name (*range) =
      return false
  true
```

`signature_unsigned` builds the signature of an unsigned function from its parameters,
with no types, for Lattice to infer. `signature_only` builds one from types alone.

```voltaic
pub(crate) signature_unsigned : &[Pattern] -> Span -> Signature
signature_unsigned bound span =
  mut params = Vec::new ()
  mut it = bound.iter ().enumerate ()
  loop
    Some entry = it.next () else break
    i      = entry.0
    binder = entry.1
    lends_its_name =
      | binder is Pattern::Binding ident = !ident.text.chars ().next ().is_some_and char::is_uppercase
      | _                                = false
    name =
      | lends_its_name =
        | binder is Pattern::Binding ident = ident.clone ()
        | _                                = Ident {
          text = format! \-> "__vlt_a{i}",
          span = binder.span (),
        }
      | _              = Ident {
        text = format! \-> "__vlt_a{i}",
        span = binder.span (),
      }
    params.push (Param {
      name,
      ty = None,
      span = binder.span (),
    })
  Signature {
    params,
    ret = None,
    generics = Vec::new (),
    is_const = false,
    is_async = false,
    is_unsafe = false,
    abi = None,
    bounds = Vec::new (),
    r#given = None,
    predicates = None,
    ensures = None,
    span,
  }

test "an unsigned equation takes its parameter names from its binders"
  sig = signature_unsigned (&[id "a", id "b"]) (0, 0)
  assert_eq! \-> sig.params.len () \-> 2
  assert_eq! \-> sig.params[0].name.text \-> "a"
  assert! \-> sig.params[0].ty.is_none () \-> "the type is the annotate pass's to fill"

test "an unsigned signature has no return type, which is what marks it unsigned"
  sig = signature_unsigned (&[]) (0, 0)
  assert! \-> sig.ret.is_none () \-> "`ty = None` already means `self` to the emitter; `ret = None` is the discriminator"
  assert! \-> sig.params.is_empty ()

test "an absent return type reads as unit, which is why annotation must precede emission"
  sig = signature_unsigned (&[]) (0, 0)
  assert! \-> sig.returns_unit () \-> "`returns_unit` cannot tell `()` from unknown, and the emitter asks it"

@cfg test
ty : &str -> TypeExpr
ty text = TypeExpr {
  text = text.to_string (),
  span = (0, 0),
}

@cfg test
id : &str -> Pattern
id text = Pattern::Binding (Ident {
  text = text.to_string (),
  span = (0, 0),
})

test "pairs the spine with the binders"
  sig = .expect "should build" $ signature_from (&[ty "i32", ty "i32", ty "i32"]) (&[id "a", id "b"]) (0, 0)
  assert_eq! \-> sig.params.len () \-> 2
  assert_eq! \-> sig.params[0].name.text \-> "a"
  assert_eq! \-> (sig.params[0].ty.as_ref ().expect "a type").text \-> "i32"
  assert_eq! \-> (sig.ret.expect "a return type").text \-> "i32"

test "a unit return is recorded and not discarded"
  sig = .expect "should build" $ signature_from (&[ty "()"]) (&[]) (0, 0)
  assert! \-> sig.params.is_empty ()
  assert_eq! \-> (sig.ret.as_ref ().expect "a return type").text \-> "()"
  assert! \-> sig.returns_unit ()

test "too few binders is an error naming both counts"
  err = .expect_err "should fail" $ signature_from (&[ty "i32", ty "i32", ty "i32"]) (&[id "a"]) (0, 0)
  assert! \-> err.message.contains "arity" \-> "{err.message}"
  assert! \-> err.message.contains "takes 2" \-> "{err.message}"
  assert! \-> err.message.contains "binds 1" \-> "{err.message}"

test "too many binders is also an error"
  err = .expect_err "should fail" $ signature_from (&[ty "i32"]) (&[id "a"]) (0, 0)
  assert! \-> err.message.contains "binds 1" \-> "{err.message}"
  assert! \-> err.message.contains "takes 0" \-> "{err.message}"

test "a zero parameter function can still return something"
  sig = .expect "should build" $ signature_from (&[ty "u32"]) (&[]) (0, 0)
  assert! \-> sig.params.is_empty ()
  assert_eq! \-> (sig.ret.as_ref ().expect "a return type").text \-> "u32"
  assert! \-> !sig.returns_unit ()

pub(crate) signature_only : &[TypeExpr] -> Span -> Signature
signature_only spine span =
  split = spine.split_last ().expect "parse_spine returns at least one type"
  params : Vec Param = (split.1.iter ().enumerate ().map (\pair ->
    i  = pair.0
    ty = pair.1
    Param {
      name = Ident {
        text = format! \-> "__vlt_a{i}",
        span = ty.span,
      },
      ty = Some $ param_arrow ty,
      span = ty.span,
    })).collect ()
  Signature {
    params,
    ret = Some $ ret_arrow split.0,
    generics = Vec::new (),
    is_const = false,
    is_async = false,
    is_unsafe = false,
    abi = None,
    bounds = Vec::new (),
    r#given = None,
    predicates = None,
    ensures = None,
    span,
  }
```

`type_app` reads a class or type applied to names, as in an instance head. `type_vars`
picks out the type variables.

```voltaic
pub(crate) starts_a_field_type : &TokenKind -> bool
starts_a_field_type (TokenKind::Ident _ or TokenKind::Amp or TokenKind::Star or TokenKind::LParen or TokenKind::LBracket) = true
starts_a_field_type (TokenKind::Kw (Keyword::SelfType or Keyword::Dyn or Keyword::Impl or Keyword::Fn)) = true
starts_a_field_type _ = false

pub(crate) type_app : &mut Parser -> Result TypeApp ParseError
type_app p =
  start   = p.peek_span ().0
  grouped = p.check (&TokenKind::LParen)
  | grouped = p.advance ()
  mut head = p.ident "expected a type name"
  loop
    | !(p.check (&TokenKind::ColonColon) && !p.peek ().ws_before || p.check (&TokenKind::Dot) && dotted_segment p (&TokenKind::Ident (head.text.clone ()))) =
      break
    p.advance ()
    segment = p.ident "expected a name after `::`"
    head.text.push_str "::"
    head.text.push_str (&segment.text)
    head.span.1 := segment.span.1
  mut args = Vec::new ()
  loop
    | p.try_ident () is Some named =
      args.push named
      continue

    | &p.peek ().kind is TokenKind::Label name =
      arg = Ident {
        text = format! \-> "'{name}",
        span = p.peek_span (),
      }
      p.advance ()
      args.push arg
      continue
    break
  | grouped = p.expect (&TokenKind::RParen) "expected `)` to close the type"
  Ok (TypeApp {
    head,
    args,
    span = (start, p.prev_span ().1),
  })

@derive Debug Clone Copy PartialEq Eq
pub(crate) data TypeStop
  = Greedy
  | Atom

pub(crate) type_vars : &[&str] -> Vec String
type_vars types =
  mut lifetimes : Vec String = Vec::new ()
  mut vars : Vec String      = Vec::new ()
  mut it = types.into_iter ()
  loop
    Some text = it.next () else break
    chars : Vec char = text.chars ().collect ()
    mut i = 0
    n = chars.len ()
    loop
      | !(i < n) =
        break

      | chars[i] == '{' =
        mut depth = 0
        loop
          | !(i < n) =
            break

          | chars[i] == '{' =
            depth += 1

          | chars[i] == '}' =
            depth -= 1
          i += 1
          | depth == 0 =
            break
        continue

      | !is_word chars[i] =
        i += 1
        continue
      start = i
      loop
        | !(i < n && is_word chars[i]) =
          break
        i += 1
      word : String = chars[start..i].iter ().collect ()
      is_lifetime   = start > 0 && chars[start - 1] == '\''
      after_colons  = start >= 2 && chars[start - 2] == ':' && chars[start - 1] == ':'
      before_colons = chars.get i == Some (&':') && chars.get (i + 1) == Some (&':')
      names_a_macro = chars.get i == Some (&'!')
      | after_colons || before_colons || names_a_macro =
        continue

      | is_lifetime =
        | word != "static" && word != "_" =
          named = format! \-> "'{word}"
          | !lifetimes.contains (&named) = lifetimes.push named
        continue
      is_type_word =
        | word.as_str () is "dyn" or "impl" or "mut" or "as" or "fn" or "unsafe" or "extern" = true
        | _                                                                                  = false
      lowercase_head = word.chars ().next ().is_some_and char::is_lowercase
      excluded       = !lowercase_head || primitive_type (&word) || word == "self" || is_type_word
      | excluded =
        continue

      | !vars.contains (&word) = vars.push word
  lifetimes.extend vars
  lifetimes
```

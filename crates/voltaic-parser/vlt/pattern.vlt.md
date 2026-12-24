# Patterns

`pattern` reads one pattern: a literal, a range, `_`, a name, a constructor with
arguments, a tuple, a slice, a record, a rest or an `as` binding.

```voltaic
@!voltaic::propagate

import voltaic_ast::binary_lowering
import voltaic_lexer::TokenKind

import crate::ParseError
import crate::expr::{parse_expr, word_ahead}
import crate::operand::{constructor_path, range_or_literal}
import crate::signature::capture_type
import crate::token::{names_given, reserved_given, token_text, unbrace}

pub(crate) pattern : &mut Parser -> Result Pattern ParseError
pattern p =
  span = p.peek_span ()
  | &p.peek ().kind is TokenKind::Ident text && text == "_"                                                                                                =
    p.advance ()
    Ok $ Pattern::Wildcard span
  | &p.peek ().kind is TokenKind::Ident _                                                                                                                  =
    name = p.ident "expected a pattern"
    | p.check (&TokenKind::At) =
      p.advance ()
      | p.check (&TokenKind::DotDot) =
        p.advance ()
        return Ok (Pattern::NamedRest {
          name,
          span = (span.0, p.prev_span ().1),
        })
      inner = pattern_app p
      return Ok (Pattern::As {
        name,
        inner = Box::new inner,
        span = (span.0, p.prev_span ().1),
      })

    | p.check (&TokenKind::LBrace) =
      return ~record_pattern p name.text span.0
    Ok $ Pattern::Binding name
  | &p.peek ().kind is TokenKind::DotDot                                                                                                                   =
    p.advance ()
    Ok $ Pattern::Rest span
  | &p.peek ().kind is TokenKind::LBracket                                                                                                                 =
    p.advance ()
    items = pattern_series p $ &TokenKind::RBracket
    (p.expect (&TokenKind::RBracket) "expected `]` to close the slice pattern")?
    Ok (Pattern::Slice {
      items,
      span = (span.0, p.prev_span ().1),
    })
  | &p.peek ().kind is TokenKind::Shl                                                                                                                      =
    p.r#errors.push (ParseError::with_help voltaic_diag::Code::BinaryPatternShape (String::from "a binary pattern stands alone") "write `<<…>>` as the whole pattern of a row's `is` test, of a binding, or of a `pattern` synonym: its fields become `let`s beside the slice pattern, and there is nowhere to put them inside another pattern" span)
    ~binary_pattern p
  | &p.peek ().kind is TokenKind::DotDotDot                                                                                                                = Err $ ParseError::r#with voltaic_diag::Code::EllipsisRestPattern "`...` left the language with doc 18 §7 — write a rest pattern Rust's way: `..` to discard, or `rest @ ..` to bind" span
  | &p.peek ().kind is TokenKind::LParen                                                                                                                   =
    p.advance ()
    | p.check (&TokenKind::RParen) =
      p.advance ()
      return Ok (Pattern::Tuple {
        items = Vec::new (),
        span = (span.0, p.prev_span ().1),
      })

    | starts_a_receiver p =
      return ~receiver_pattern p span.0
    inner = pattern_alt p
    | p.check (&TokenKind::Comma) =
      p.advance ()
      mut items = vec! \-> inner
      items.extend (pattern_series p $ &TokenKind::RParen)
      (p.expect (&TokenKind::RParen) "expected `)` to close the tuple pattern")?
      return Ok (Pattern::Tuple {
        items,
        span = (span.0, p.prev_span ().1),
      })
    (p.expect (&TokenKind::RParen) "expected `)` to close a parenthesised pattern")?
    Ok inner
  | &p.peek ().kind is TokenKind::Kw (Keyword::SelfValue)                                                                                                  =
    p.advance ()
    Ok $ Pattern::Binding $ Ident {
      text = "self".to_string (),
      span,
    }
  | &p.peek ().kind is TokenKind::Int _ or TokenKind::Float _ or TokenKind::Char _ or TokenKind::Byte _ or TokenKind::Kw (Keyword::True or Keyword::False) =
    text = token_text $ &p.peek ().kind
    p.advance ()
    Ok $ range_or_literal p text span
  | &p.peek ().kind is TokenKind::Str { raw, .. }                                                                                                          =
    text = unbrace raw
    p.advance ()
    Ok (Pattern::Literal {
      text,
      span,
    })
  | names_given p                                                                                                                                          = Err $ reserved_given p
  | _                                                                                                                                                      = Err $ ParseError::r#with voltaic_diag::Code::ExpectedName "expected a parameter name, a literal pattern, a range, `_`, `(`, `[`, or `=`" span
```

`receiver_pattern` reads a typed receiver in an equation, `it Square`. `pattern_test`
reads the pattern after `is`.

```voltaic
pub(crate) starts_a_receiver : &Parser -> bool
starts_a_receiver p =
  binds =
    | &p.peek ().kind is TokenKind::Ident text              = text != "_" && text.chars ().next ().is_some_and char::is_lowercase
    | &p.peek ().kind is TokenKind::Kw (Keyword::SelfValue) = true
    | _                                                     = false
  binds && (p.peek_at 1).is_some_and (\t -> names_a_type $ &t.kind)

names_a_type : &TokenKind -> bool
names_a_type (TokenKind::Ident text) = text.chars ().next ().is_some_and char::is_uppercase || voltaic_ast::primitive_type text && text != "str"
names_a_type (TokenKind::Kw (Keyword::Impl)) = true
names_a_type _ = false

pub(crate) receiver_pattern : &mut Parser -> usize -> Result Pattern ParseError
receiver_pattern p start =
  binder =
    | p.check (&TokenKind::Kw Keyword::SelfValue) =
      at = p.peek_span ()
      p.advance ()
      Ident {
        text = "self".to_string (),
        span = at,
      }
    | _                                           = p.ident "expected the receiver's name"
  ty = capture_type p "expected the receiver's type" TypeStop::Greedy
  (p.expect (&TokenKind::RParen) "expected `)` to close the receiver pattern")?
  | !names_its_type (&ty.text) =
    return Err $ ParseError::r#with voltaic_diag::Code::ExpectedType "a receiver pattern names its type, with its type variables and lifetimes if it has any, as in `(s Square)` or `(p Parser<'a>)`: the receiver's borrow is inferred, so a `&` type, a tuple or a function type is not a receiver" ty.span
  Ok (Pattern::Receiver {
    binder,
    ty,
    span = (start, p.prev_span ().1),
  })

names_its_type : &str -> bool
names_its_type text =
  | text.strip_prefix "impl " is Some bound =
    return names_its_type $ bound.trim ()
  Some pair = text.split_once '<' else return text.chars ().all (\c -> c.is_alphanumeric () || c == '_' || c == ':')
  Some inner = pair.1.strip_suffix '>' else return false
  pair.0.chars ().all (\c -> c.is_alphanumeric () || c == '_' || c == ':') && (inner.split ',').all (\arg -> is_type_argument $ arg.trim ())

is_type_argument : &str -> bool
is_type_argument arg =
  word = (arg.strip_prefix '\'').unwrap_or arg
  !word.is_empty () && word.chars ().all (\c -> c.is_alphanumeric () || c == '_')

pub(crate) pattern_test : &mut Parser -> Result Pattern ParseError
pattern_test p =
  | !p.check (&TokenKind::Shl) =
    return ~pattern_alt p
  binary = binary_pattern p
  | p.check (&TokenKind::Kw Keyword::Or) || p.check (&TokenKind::Or) = p.r#errors.push (ParseError::with_help voltaic_diag::Code::BinaryPatternShape (String::from "a binary pattern cannot be one alternative of an `or`") "write each layout as its own row: the alternatives would bind their fields differently, and an `or` pattern binds one set of names" (p.peek_span ()))
  loop
    | !p.check (&TokenKind::Kw Keyword::Or) && !p.check (&TokenKind::Or) =
      break
    p.advance ()
    _alternative = pattern_test p
  Ok binary
```

`byte_order` reads `/be` or `/le` after a width, and `binary_pattern` a binary pattern
`<<a:4, b:4, rest>>`, each field read by `bit_value`.

```voltaic
pub(crate) byte_order : &mut Parser -> voltaic_diag::Code -> Result voltaic_ast::ByteOrder ParseError
byte_order p code =
  | !p.check (&TokenKind::Slash) =
    return Ok voltaic_ast::ByteOrder::Unwritten
  p.advance ()
  found =
    | &p.peek ().kind is TokenKind::Ident word && word == "le" = voltaic_ast::ByteOrder::Little
    | &p.peek ().kind is TokenKind::Ident word && word == "be" = voltaic_ast::ByteOrder::Big
    | _                                                        =
      return Err $ ParseError::with_help code (String::from "expected `le` or `be` after `/`: the field's byte order") "`length:16/le` reads the field little-endian; big-endian is the default, and `/be` says so" (p.peek_span ())
  p.advance ()
  Ok found

pub(crate) binary_pattern : &mut Parser -> Result Pattern ParseError
binary_pattern p =
  start = p.peek_span ().0
  p.advance ()
  mut fields = Vec::new ()
  mut tail   = None
  loop
    | p.check (&TokenKind::Shr) =
      break
    at = p.peek_span ()
    | p.check (&TokenKind::DotDot)                                                                       =
      p.advance ()
      tail := Some $ Box::new $ Pattern::Rest at
      break
    | &p.peek ().kind is TokenKind::Ident _ && (p.peek_at 1).is_some_and (\t -> t.kind == TokenKind::At) =
      name = p.ident "expected the rest's name"
      p.advance ()
      (p.expect (&TokenKind::DotDot) "expected `..` after `@`: only the rest of a binary pattern is bound whole, as `rest @ ..`")?
      tail := Some $ Box::new $ Pattern::NamedRest {
        name,
        span = (at.0, p.prev_span ().1),
      }
      break
    value = bit_value p
    (p.expect (&TokenKind::Colon) "expected `:` and the field's width in bits, as in `version:4`")?
    TokenKind::Int digits = &p.peek ().kind else return Err $ ParseError::r#with voltaic_diag::Code::BinaryPatternShape "expected the field's width in bits, a decimal integer" (p.peek_span ())
    width = digits.parse ().unwrap_or 0
    p.advance ()
    order = (byte_order p voltaic_diag::Code::BinaryPatternShape)?
    fields.push (BitField {
      value,
      width,
      order,
      span = (at.0, p.prev_span ().1),
    })
    | !p.check (&TokenKind::Comma) =
      break
    p.advance ()
  (p.expect (&TokenKind::Shr) "expected `>>` to close the binary pattern")?
  span = (start, p.prev_span ().1)
  | fields.is_empty ()                                          = p.r#errors.push (ParseError::r#with voltaic_diag::Code::BinaryPatternShape "a binary pattern names at least one field" span)
  | binary_lowering (&fields) (tail.as_deref ()) is Err refused = p.r#errors.push (ParseError::r#with voltaic_diag::Code::BinaryPatternShape refused.0 refused.1)
  Ok (Pattern::Binary {
    fields,
    tail,
    span,
  })

bit_value : &mut Parser -> Result Pattern ParseError
bit_value p =
  span = p.peek_span ()
  | &p.peek ().kind is TokenKind::Ident text && text == "_" =
    p.advance ()
    Ok $ Pattern::Wildcard span
  | &p.peek ().kind is TokenKind::Ident _                   = Ok $ Pattern::Binding $ p.ident "expected a field name"
  | &p.peek ().kind is TokenKind::Int _                     =
    text = token_text $ &p.peek ().kind
    p.advance ()
    Ok (Pattern::Literal {
      text,
      span,
    })
  | _                                                       = Err $ ParseError::r#with voltaic_diag::Code::BinaryPatternShape "a bit field is a name, `_` or an integer literal, then `:` and its width" span
```

`pattern_alt` reads alternatives joined by `or`, `ref_pattern` a `ref` binding, and
`pattern_app` a constructor applied to argument patterns. `pattern_series` reads a
bracketed, comma-separated run.

```voltaic
pub(crate) pattern_alt : &mut Parser -> Result Pattern ParseError
pattern_alt p =
  first = pattern_alt_item p
  | !p.check (&TokenKind::Kw Keyword::Or) && !p.check (&TokenKind::Or) =
    return Ok first
  mut alts = vec! \-> first
  loop
    | p.check (&TokenKind::Or)   = p.advance ()
    | !p.eat_keyword Keyword::Or =
      break
    alts.push (pattern_alt_item p)
  Ok $ Pattern::Or alts

pattern_alt_item : &mut Parser -> Result Pattern ParseError
pattern_alt_item p =
  | starts_a_ref_pattern p =
    return ~ref_pattern p
  ~pattern_app p

starts_a_ref_pattern : &Parser -> bool
starts_a_ref_pattern p = p.peek ().kind == TokenKind::Ident ("ref".to_string ()) && (p.peek_at 1).is_some_and (\t -> t.kind == TokenKind::Kw Keyword::Mut || is_binder_name (&t.kind))

is_binder_name : &TokenKind -> bool
is_binder_name (TokenKind::Ident name) = name != "in"
is_binder_name _ = false

ref_pattern : &mut Parser -> Result Pattern ParseError
ref_pattern p =
  start = p.peek_span ().0
  p.advance ()
  mutable = p.eat_keyword Keyword::Mut
  name    = p.ident "expected a name after `ref`"
  Ok (Pattern::RefBinding {
    name,
    mutable,
    span = (start, p.prev_span ().1),
  })

pub(crate) pattern_app : &mut Parser -> Result Pattern ParseError
pattern_app p =
  start = p.peek_span ().0
  Some path = constructor_path p else return ~pattern p
  | p.check (&TokenKind::LBrace) =
    return ~record_pattern p path start
  mut args = Vec::new ()
  loop
    | !starts_a_pattern_argument p =
      break
    args.push (pattern p)
  | args.is_empty () =
    return Ok $ Pattern::Binding (Ident {
      text = path,
      span = (start, p.prev_span ().1),
    })
  Ok (Pattern::Apply {
    path,
    args,
    span = (start, p.prev_span ().1),
  })

pub(crate) pattern_series : &mut Parser -> &TokenKind -> Result (Vec Pattern) ParseError
pattern_series p close =
  mut items = Vec::new ()
  p.skip_layout ()
  loop
    | !!p.check close =
      break
    items.push (pattern_alt p)
    p.skip_layout ()
    | !p.check (&TokenKind::Comma) =
      break
    p.advance ()
    p.skip_layout ()
  Ok items
```

`head_patterns` reads the parameters of an equation, with any refinements written on them.
`record_pattern` reads `Name { field = pattern, .. }`. `starts_a_pattern_argument` decides whether a
constructor takes another argument pattern; it stops at an `and` with an operand after it, which
joins a ladder condition ([doc 139 §3.3](<../../../docs/139 - Voltaic 4 Tokens.md#33-both-spellings-in-the-window>)), so `o is Some n and n > 5` binds `n` only.

```voltaic
pub(crate) head_patterns : &mut Parser -> Result (Vec Pattern, Vec Refinement) ParseError
head_patterns p =
  mut found   = Vec::new ()
  mut refined = Vec::new ()
  loop
    | !(!p.at_eof () && !p.check (&TokenKind::Eq) && !p.check (&TokenKind::Newline)) =
      break

    | opens_a_refinement p =
      start = p.peek_span ().0
      p.advance ()
      name = p.ident "expected the refined parameter's name"
      p.advance ()
      predicate = parse_expr p 0
      (p.expect (&TokenKind::RParen) "expected `)` to close the refined parameter")?
      refined.push (Refinement {
        param = found.len (),
        name = name.clone (),
        predicate,
        span = (start, p.prev_span ().1),
      })
      found.push (Pattern::Binding name)
    | _                    = found.push (pattern p)
  bound : Vec String = (found.iter ().flat_map Pattern::binders).collect ()
  mut it = refined.iter_mut ()
  loop
    Some refinement = it.next () else break
    subject = refinement.name.clone ()
    voltaic_ast::imply_subject (&subject) (bound.as_slice ()) (&mut refinement.predicate)
  Ok (found, refined)

opens_a_refinement : &Parser -> bool
opens_a_refinement p =
  | !p.check (&TokenKind::LParen) =
    return false

  | p.peek_at 1 is Some first && &first.kind is TokenKind::Ident _ =
    return (p.peek_at 2).is_some_and (\t -> t.kind == TokenKind::Kw Keyword::Where)
  false

pub(crate) record_pattern : &mut Parser -> String -> usize -> Result Pattern ParseError
record_pattern p head start =
  mut path = head
  loop
    | !p.check (&TokenKind::ColonColon) =
      break
    p.advance ()
    segment = p.ident "expected a name after `::`"
    path.push_str "::"
    path.push_str (&segment.text)
  (p.expect (&TokenKind::LBrace) "expected `{{` to open a record pattern")?
  mut fields = Vec::new ()
  mut rest   = false
  p.skip_layout ()
  loop
    | !!p.check (&TokenKind::RBrace) =
      break

    | p.check (&TokenKind::DotDot) =
      p.advance ()
      rest := true
      p.skip_layout ()
      break
    name = p.ident "expected a field name in a record pattern"
    bound =
      | p.check (&TokenKind::Eq) =
        p.advance ()
        Some $ pattern_alt p
      | _                        = None
    fields.push (RecordPatternField {
      name,
      pattern = bound,
    })
    p.skip_layout ()
    | !p.check (&TokenKind::Comma) =
      break
    p.advance ()
    p.skip_layout ()
  (p.expect (&TokenKind::RBrace) "expected `}}` to close the record pattern")?
  Ok (Pattern::Record {
    path,
    fields,
    rest,
    span = (start, p.prev_span ().1),
  })

pub(crate) starts_a_pattern_argument : &Parser -> bool
starts_a_pattern_argument p =
  | word_ahead p "and"                                                                                                                                                      = false
  | &p.peek ().kind is TokenKind::Ident _ or TokenKind::Int _ or TokenKind::Float _ or TokenKind::Char _ or TokenKind::Byte _ or TokenKind::Str { .. } or TokenKind::LParen = true
  | &p.peek ().kind is TokenKind::Kw (Keyword::True) or TokenKind::Kw (Keyword::False) or TokenKind::Kw (Keyword::SelfValue)                                                = true
  | _                                                                                                                                                                       = false
```

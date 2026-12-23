# The decidable fragment

A refinement is an expression, and the solver only accepts a fixed fragment of them:
linear integer arithmetic over parameters, their fields and lengths, comparisons and the
connectives, calls of pure functions of the file as uninterpreted symbols, and, as a second
logic, bit operations over fixed-width words. This page reads an expression into a
`Predicate` when it is in the fragment and says which rule it breaks when it is not
([doc 95 §1.3](<../../../docs/95 - 97 - Refinements.md#13-the-fragment>),
[§10.1](<../../../docs/95 - 97 - Refinements.md#101-the-representation-is-the-fragment-which-is-stronger-than-checking-it>),
[§10.17](<../../../docs/95 - 97 - Refinements.md#1017-bit-vectors-a-second-logic-one-per-query-134>)).

```voltaic
@!voltaic::propagate

import voltaic_ast::{BinaryOp, Expr, UnaryOp}

import crate::predicate::{Bits, Comparison, Predicate, Term}
```

A `Refusal` names the subterm outside the fragment, the rule it breaks and its span. The
`RULE_` constants are the rules, in the words the diagnostic prints.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Refusal
  pub subterm String
  pub rule    &'static str
  pub span    voltaic_ast::Span

pub const RULE_PRODUCT : &str = "two variables may not be multiplied: the fragment is linear"
pub const RULE_DIVISION : &str = "division is outside the fragment"
pub const RULE_CALL : &str = "a predicate may name a function only by its plain name, applied to its arguments"
pub const RULE_IMPURE : &str = "a function named in a predicate must be a top-level function of this file whose effect row is empty, so that the solver may treat it as an uninterpreted symbol"
pub const RULE_ARITY : &str = "a function named in a predicate must be applied to every one of its parameters"
pub const RULE_SHAPE : &str = "only integer arithmetic over parameters, their fields and `.len` is admitted"
pub const RULE_MIXED : &str = "a predicate with a bit operation or a `wrapping_` method is solved over bit-vectors at its operands' width, and may not also use integer arithmetic, `.len` or a function"
```

`read` reads an expression first as integer arithmetic. When the result mixes bit operations
with arithmetic it reads it again with every comparison over bit-vectors, and refuses it if
arithmetic is still left.

```voltaic
pub read : &Expr -> Result Predicate Refusal
read e =
  first = reading e false
  | !(first.is_bitwise () && first.is_arithmetic ()) =
    return Ok first
  again = reading e true
  | again.is_arithmetic () =
    return Err (Refusal {
      subterm = shown e,
      rule = RULE_MIXED,
      span = e.span (),
    })
  Ok again
```

`reading` is the walk. A comparison becomes a `Bitwise` predicate when either side has a bit
operation or the whole reading is over bits, and a comparison of two `Term`s otherwise. `&&`
and `||` become conjunction and disjunction, `!` negation, a boolean literal always or never,
and a bare call a comparison of its value with 1.

```voltaic
reading : &Expr -> bool -> Result Predicate Refusal
reading e bits =
  | e is Expr::Paren { inner, .. }                              = ~reading inner bits
  | e is Expr::Binary { op, lhs, rhs, span, .. }                =
    | comparison_of (*op) is Some relation && (bits || bitwise lhs || bitwise rhs) =
      left  = bits_of lhs
      right = bits_of rhs
      return Ok (Predicate::Bitwise {
        left,
        op = relation,
        right,
      })

    | comparison_of (*op) is Some relation =
      left  = term_of lhs
      right = term_of rhs
      return Ok $ Predicate::compare left relation right

    | *op == BinaryOp::And =
      return Ok $ Predicate::All $ vec! \-> reading lhs bits \-> reading rhs bits

    | *op == BinaryOp::Or =
      return Ok $ Predicate::Any $ vec! \-> reading lhs bits \-> reading rhs bits
    Err (Refusal {
      subterm = shown e,
      rule = RULE_SHAPE,
      span = *span,
    })
  | e is Expr::Bool { value, .. }                               =
    | *value =
      return Ok $ Predicate::always ()
    Ok $ Predicate::never ()
  | e is Expr::Unary { op, operand, .. } && *op == UnaryOp::Not =
    inner = reading operand bits
    Ok $ inner.negated ()
  | e is Expr::Call { .. } && !bits                             =
    held = term_of e
    Ok $ Predicate::compare held Comparison::Same (Term::literal 1)
  | _                                                           = Err (Refusal {
    subterm = shown e,
    rule = RULE_SHAPE,
    span = e.span (),
  })
```

`term_of` reads a linear term: a number, a name, a field path, `.len`, negation, sums and
differences, a product with a constant on one side, a call of a plain function name applied
to terms, and `Box::new` of a term. A product of two variables, a division, any other call
and a method reference are refused with their rule.

```voltaic
pub term_of : &Expr -> Result Term Refusal
term_of e =
  | e is Expr::Paren { inner, .. }                                                                                                = ~term_of inner
  | e is Expr::Num { text, span, .. }                                                                                             =
    parsed = ~text.parse () : Result i64 std::num::ParseIntError
    | parsed is Ok value =
      return Ok $ Term::literal value
    Err (Refusal {
      subterm = text.clone (),
      rule = RULE_SHAPE,
      span = *span,
    })
  | e is Expr::Ident name                                                                                                         = Ok $ Term::variable $ &name.text
  | e is Expr::Field { recv, name, .. }                                                                                           =
    root = path_of recv
    | name.text == "len" =
      return Ok $ Term::length_of $ &root
    Ok $ Term::variable $ &format! \-> "{root}.{name.text}"
  | e is Expr::Unary { op, operand, .. }                                                                                          =
    | *op == UnaryOp::Neg =
      inner = term_of operand
      | inner.is_constant () =
        return Ok $ inner.scaled (-1)
      return Ok $ (inner.scaled (-1)).fitting ""
    Err (Refusal {
      subterm = shown e,
      rule = RULE_SHAPE,
      span = e.span (),
    })
  | e is Expr::Binary { op, lhs, rhs, span, .. }                                                                                  =
    left  = term_of lhs
    right = term_of rhs
    | *op == BinaryOp::Add =
      return Ok $ (left.plus (&right)).fitting ""

    | *op == BinaryOp::Sub =
      return Ok $ (left.minus (&right)).fitting ""

    | *op == BinaryOp::Mul =
      | left.is_constant () =
        return Ok $ ((right.scaled left.constant).plus (&left.scaled 0)).fitting ""

      | right.is_constant () =
        return Ok $ ((left.scaled right.constant).plus (&right.scaled 0)).fitting ""
      return Err (Refusal {
        subterm = format! \-> "{left} * {right}",
        rule = RULE_PRODUCT,
        span = *span,
      })

    | *op == BinaryOp::Div || *op == BinaryOp::Rem =
      return Err (Refusal {
        subterm = format! \-> "{left} {(divisor_label (*op))} {right}",
        rule = RULE_DIVISION,
        span = *span,
      })
    Err (Refusal {
      subterm = shown e,
      rule = RULE_SHAPE,
      span = *span,
    })
  | e is Expr::Dot { recv, name, args, .. } && name.text == "len" && no_arguments args                                            =
    root = path_of recv
    Ok $ Term::length_of $ &root
  | e is Expr::Dot { recv, name, args, .. } && name.text == "get" && no_arguments args                                            =
    root = path_of recv
    Ok $ Term::variable $ &format! \-> "{root}.0"
  | e is Expr::Call { callee, args, .. } && callee.as_ref () is Expr::Ident name                                                  =
    mut terms = Vec::new ()
    | !no_arguments args =
      mut each = args.iter ()
      loop
        Some arg = each.next () else break
        one = term_of arg
        terms.push one
    Ok $ Term::application (&name.text) terms
  | e is Expr::Call { callee, args, .. } && callee.as_ref () is Expr::Path { text, .. } && text == "Box::new" && args.len () == 1 = ~term_of (&args[0])
  | e is Expr::Call { span, .. }                                                                                                  = Err (Refusal {
    subterm = shown e,
    rule = RULE_CALL,
    span = *span,
  })
  | e is Expr::MethodRef { name, span, .. }                                                                                       = Err (Refusal {
    subterm = name.text.clone (),
    rule = RULE_CALL,
    span = *span,
  })
  | _                                                                                                                             = Err (Refusal {
    subterm = shown e,
    rule = RULE_SHAPE,
    span = e.span (),
  })
```

`bitwise` says whether an expression holds a bit operator or a `wrapping_` method, which
`WRAPPING` lists and `bit_symbol` maps to its symbol. `bits_of` reads a bit-vector term:
constants, names, field paths, bit operators and the wrapping methods. `literal_of` reads an
integer literal in any base, without its width suffix.

```voltaic
pub bitwise : &Expr -> bool
bitwise e =
  | e is Expr::Paren { inner, .. }                                          = bitwise inner
  | e is Expr::Binary { op, .. } && bit_symbol (*op) is Some _              = true
  | e is Expr::Binary { lhs, rhs, .. }                                      = bitwise lhs || bitwise rhs
  | e is Expr::Dot { name, .. } && WRAPPING.contains (&name.text.as_str ()) = true
  | _                                                                       = false

const WRAPPING : [&str; 3] = ["wrapping_add", "wrapping_sub", "wrapping_mul"]

bit_symbol : BinaryOp -> Option (&'static str)
bit_symbol (BinaryOp::BitAnd) = Some "&"
bit_symbol (BinaryOp::BitOr) = Some "|"
bit_symbol (BinaryOp::BitXor) = Some "^"
bit_symbol (BinaryOp::Shl) = Some "<<"
bit_symbol (BinaryOp::Shr) = Some ">>"
bit_symbol _ = None

pub bits_of : &Expr -> Result Bits Refusal
bits_of e =
  mixed = Refusal {
    subterm = shown e,
    rule = RULE_MIXED,
    span = e.span (),
  }
  | e is Expr::Paren { inner, .. }                                                                          = ~bits_of inner
  | e is Expr::Num { text, .. } && literal_of text is Some value                                            = Ok $ Bits::Constant value
  | e is Expr::Ident name                                                                                   = Ok $ Bits::Word $ name.text.clone ()
  | e is Expr::Field { name, .. } && name.text != "len"                                                     =
    path = path_of e
    Ok $ Bits::Word path
  | e is Expr::Binary { op, lhs, rhs, .. } && bit_symbol (*op) is Some symbol                               =
    left  = bits_of lhs
    right = bits_of rhs
    Ok (Bits::Operation {
      op = symbol.to_string (),
      left = Box::new left,
      right = Box::new right,
    })
  | e is Expr::Dot { recv, name, args, .. } && WRAPPING.contains (&name.text.as_str ()) && args.len () == 1 =
    left  = bits_of recv
    right = bits_of $ &args[0]
    Ok (Bits::Operation {
      op = name.text.clone (),
      left = Box::new left,
      right = Box::new right,
    })
  | _                                                                                                       = Err mixed

pub literal_of : &str -> Option i128
literal_of text =
  plain      = text.replace "_" ""
  suffixes   = ["u128", "i128", "usize", "isize", "u64", "i64", "u32", "i32", "u16", "i16", "u8", "i8"]
  mut digits = plain.as_str ()
  mut it = suffixes.iter ()
  loop
    Some suffix = it.next () else break
    | digits.strip_suffix suffix is Some rest && !rest.is_empty () =
      digits := rest
      break
  | digits.strip_prefix "0x" is Some hex =
    return ~(i128::from_str_radix hex 16).ok ()

  | digits.strip_prefix "0b" is Some binary =
    return ~(i128::from_str_radix binary 2).ok ()

  | digits.strip_prefix "0o" is Some octal =
    return ~(i128::from_str_radix octal 8).ok ()
  ~(digits.parse () : Result i128 std::num::ParseIntError).ok ()
```

`path_of` reads a field path as dotted text, `no_arguments` recognises an empty argument
list or a unit argument, `comparison_of` maps a comparison operator to a `Comparison`,
`shown` prints an expression's span as its subterm, and `divisor_label` gives the symbol of
a division for a refusal.

```voltaic
path_of : &Expr -> Result String Refusal
path_of e =
  | e is Expr::Ident name               = Ok $ name.text.clone ()
  | e is Expr::Paren { inner, .. }      = ~path_of inner
  | e is Expr::Field { recv, name, .. } =
    root = path_of recv
    Ok $ format! \-> "{root}.{name.text}"
  | _                                   = Err (Refusal {
    subterm = shown e,
    rule = RULE_SHAPE,
    span = e.span (),
  })

pub no_arguments : &[Expr] -> bool
no_arguments [] = true
no_arguments [Expr::Unit { .. }] = true
no_arguments _ = false

comparison_of : BinaryOp -> Option Comparison
comparison_of (BinaryOp::Lt) = Some Comparison::Below
comparison_of (BinaryOp::Le) = Some Comparison::AtMost
comparison_of (BinaryOp::Eq) = Some Comparison::Same
comparison_of (BinaryOp::Ne) = Some Comparison::Different
comparison_of (BinaryOp::Ge) = Some Comparison::AtLeast
comparison_of (BinaryOp::Gt) = Some Comparison::Above
comparison_of _ = None

shown : &Expr -> String
shown e = format! \-> "{(.span e).0}..{(.span e).1}"

divisor_label : BinaryOp -> &'static str
divisor_label (BinaryOp::Div) = "/"
divisor_label (BinaryOp::Rem) = "%"
divisor_label _ = "?"
```

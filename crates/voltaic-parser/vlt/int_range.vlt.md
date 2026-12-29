# Ranged integers

`data Percent = 0..=100` declares an integer restricted to a range
([doc 111](<../../../docs/111 - 113 - Ranged Integers.md>)). `at_int_range` recognises
the `=` followed by an integer bound, possibly negative.

```voltaic
import voltaic_ast.{IntRange, width_limits}
import voltaic_lexer.{Span, TokenKind}

import crate.ParseError

pub(crate) at_int_range : &Parser -> bool
at_int_range p =
  first  = p.peek_at 1
  second = p.peek_at 2
  signed = first.is_some_and (t -> t.kind == TokenKind.Minus) and second.is_some_and (t -> integer_token $ &t.kind)
  p.check (&TokenKind.Eq) and (first.is_some_and (t -> integer_token $ &t.kind) or signed)

integer_token : &TokenKind -> bool
integer_token (TokenKind.Int _) = true
integer_token _ = false

integer_text : &TokenKind -> Option String
integer_text (TokenKind.Int text) = Some $ text.clone!
integer_text _ = None
```

`int_range` reads the two bounds around `..=` and an optional representation type, and
`check_range` refuses a bound that is not a decimal integer, a range with its bounds
reversed, a representation that is not an integer type, and bounds that do not fit it.

```voltaic
pub(crate) int_range : &mut Parser -> IntRange
int_range p =
  start = p.peek_span!.0
  p.advance!
  low = bound p
  | p.check (&TokenKind.DotDotEq) = p.advance!
  | _                             = refuse p "expected `..=` between the bounds of a ranged integer" $ p.peek_span!
  high  = bound p
  repr  = p.try_ident!
  found = IntRange low: low high: high repr: repr span: (start, p.prev_span!.1)
  check_range p $ found
  found

bound : &mut Parser -> String
bound p =
  negative = p.check (&TokenKind.Minus)
  | negative = p.advance!

  | (integer_text $ &p.peek!.kind) is Some text =
    p.advance!
    | negative = format "-{text}"
    | _        = text
  | _                                           =
    refuse p "expected an integer bound, as in `data Percent = 0..=100`" $ p.peek_span!
    String.new!

refuse : &mut Parser -> &str -> Span -> ()
refuse p message at = p.r#errors.push $ ParseError.with_help Code.RangeShape message "a ranged integer is `data Name = low..=high`, with an optional integer type after it, as in `data Port = 1..=65535 u16`" at

check_range : &mut Parser -> &IntRange -> ()
check_range p found =
  | found.low.is_empty! or found.high.is_empty! = ()
  | _                                           =
    | found.bounds! is Some bounds =
      | bounds.0 > bounds.1 =
        refuse p (&format "`{found.low}..={found.high}` holds no value, because its lower bound is above its upper bound") found.span
        ()
      | _                   =
        | &found.repr is Some written =
          | (width_limits $ &written.text) is Some limits =
            | bounds.0 < limits.0 or bounds.1 > limits.1 = refuse p (&format "`{found.low}..={found.high}` does not fit in `{written.text}`, whose values are `{limits.0}..={limits.1}`") written.span
            ()
          | _                                             =
            refuse p (&format "`{written.text}` is not an integer type: a ranged integer is represented by one of `u8`, `u16`, `u32`, `u64`, `u128`, `i8`, `i16`, `i32`, `i64` or `i128`") written.span
            ()
          ()
        | _                           = ()
        ()
      ()
    | _                            =
      refuse p (&format "`{found.low}..={found.high}` has a bound that is not a decimal integer within `i128`") found.span
      ()
    ()
```

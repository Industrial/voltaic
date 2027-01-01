# Expressions

Expressions are read by precedence climbing over a juxtaposition layer. `application` reads
a head and the arguments juxtaposed after it, with argument labels and borrows. `atom`
reads one operand, and `argument` an operand in argument position.

```voltaic
import voltaic_lexer.Span

import crate.ParseError
import crate.block.{bind_block, block_expr, modified_block, names_the_retired_case, retired_case}
import crate.label.{argument_label, labelled_record, opens_a_labelled_record, record_labels}
import crate.operand.{bare_lambda_arrow, binary_construction, braced, bracketed, byte_literal, handler, handler_head, interpolated_string, lambda, macro_call, method_call_syntax, opens_a_par, opens_an_over, optional_chaining, parallel, record_literal, section}
import crate.pattern.pattern_test
import crate.signature.{capture_type, field_arrow}
import crate.support.{PREFIX_POWER, binary_power}
import crate.token.{member_name, names_given, reserved_given, rust_hatch, rust_string_body, unbrace}

pub(crate) const ABOVE_AND_AND : u8 = 10
pub(crate) const IS_POWER : u8 = 11
pub(crate) const CAST_POWER : u8 = 24

pub(crate) application : &mut Parser -> Result Expr ParseError
application p = 'done
  | opens_an_over p = Err $ ParseError.with_help Code.OverShape "`over` is a statement, not a value" "`over` assigns through the path and has no value of its own, so it cannot be bound, passed or returned. Write it on its own line, where it updates the place — `over (.addr.city) .to_uppercase u` — and read the place afterwards" p.peek_span!
  | _               =
    head = atom p
    | opens_a_labelled_record p (&head)                                      = labelled_record p head
    | is_bang_call (&head) and not p.just_dedented! and starts_an_argument p = Err $ ParseError.with_help Code.ApplyAfterCall "a `!` call takes no arguments" "`(f!) x` applies its result; `f x` passes `x`" p.peek_span!
    | _                                                                      =
      loop
        | not (not p.just_dedented! and (starts_an_argument p or opens_a_hole p or opens_a_borrow p or opens_a_list_argument p (&head))) =
          break
        mut args = Vec.new!
        mut labelled : Vec (usize, Ident, Span) = Vec.new!
        loop
          | not (starts_an_argument p or opens_a_hole p or opens_a_borrow p or args.is_empty! and opens_a_list_argument p (&head)) =
            break
          | retired_catch p is Some retired                                                                                        =
            break 'done Err retired
          | (bare_lambda_arrow $ p.rest!).is_some!                                                                                 =
            break 'done Err $ ParseError.with_help Code.LambdaShape "a lambda cannot be a juxtaposed argument" "bracket it, as every argument that is more than one operand is: `xs.map (x -> x * 2)`. A lambda stands unbracketed only at the start of a slot, after `(`, `[`, `,`, `=`, `$`, `->`, `else` or `move`" p.peek_span!
          label     = argument_label p
          at_borrow = opens_a_borrow p
          borrow_at = p.peek_span!.0
          mut arg =
            | at_borrow and unary_op p is Some op =
              operand = argument p
              span    = (borrow_at, operand.span!.1)
              Expr.Unary op: op operand: (Box.new operand) span: span
            | _                                   = argument p
          constructs =
            | &head is Expr.Ident named = named.text.chars!.next!.is_some_and char.is_uppercase
            | _                         = false
          unit_next = p.check (&TokenKind.LParen) and (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.RParen)
          | constructs and unit_next and arg is Expr.Field { .. } =
            opened = p.peek_span!.0
            p.advance!
            p.advance!
            unit = Expr.Unit span: (opened, p.prev_span!.1)
            | arg is Expr.Field { recv, name, span } =
              arg = Expr.Dot
                recv: recv.clone!
                name: name.clone!
                args: vec unit
                span: (span.0, p.prev_span!.1)
          | label is Some named                                   = labelled.push (args.len!, named, arg.span!)
          | field_of_a_closure (&arg) is Some at                  =
            break 'done Err $ ParseError.with_help Code.MethodCallSyntax "this `.` continues an argument, not the call it is an argument of" "a link with arguments ends a method chain, so the next `.name` attaches to its last argument — here a closure or `..`, which has no fields. Bracket the call the chain should continue: `(xs.into_iter!.map (x -> x * 2)).collect!`" at
          args.push arg

        | &head is Expr.MethodRef { name, .. } and args.len! > 1 and args.last! is Some (Expr.Unit { span = at }) =
          break 'done Err $ ParseError.with_help Code.MethodCallSyntax (format "the receiver of `.{name.text}` is `()` here") (format "a leading-dot method takes its receiver last, and a spaced `()` is an argument of its own, so `s.trim ()` in that place is the two arguments `s.trim` and `()`. Bracket the receiver, `.{name.text} x (s.trim ())`, or write the call receiver-first, `(s.trim ()).{name.text} x`") (*at)
        span = (head.span!.0, p.prev_span!.1)
        built =
          | head is Expr.Field { recv, name, .. }                               = Expr.Dot recv: recv name: name args: args span: span
          | head is Expr.MacroCall { name, args = bare, .. } and bare.is_empty! = Expr.MacroCall name: name args: args span: span
          | head is other                                                       = Expr.Call callee: (Box.new other) args: args is_dollar: false span: span
        record_labels p (&built) labelled
        head = built
        loop
          | (postfix p head)? is Ok grown      =
            head = grown
          | (postfix p head)? is Err unchanged =
            head = unchanged
            break
      Ok head
```

`has_no_fields` and `field_of_a_closure` check what a field read may follow, and a
no-argument `.f!` call with it: in `xs.map (x -> x * 2).collect!` the `.collect!` would
call the bracketed lambda, so it is `VLT0115` as `.collect ()` is.
`binary_op` reads a binary operator, `digit_precedence` a declared operator's precedence,
and `operator_chains` whether a user operator chains. Comparison chains `a < b < c` are
built by `previous_comparison`, and `unchainable` refuses a mix that cannot chain.

```voltaic
pub(crate) has_no_fields : &Expr -> bool
has_no_fields (Expr.Lambda { .. }) = true
has_no_fields (Expr.RawLit { text, .. }) = text == ".."
has_no_fields (Expr.Paren { inner, .. }) = has_no_fields $ inner.as_ref!
has_no_fields _ = false

pub(crate) field_of_a_closure : &Expr -> Option Span
field_of_a_closure e =
  | e is Expr.Field { recv, name, .. } or Expr.Dot { recv, name, .. } =
    | has_no_fields $ recv.as_ref! = Some name.span
    | _                            = ~field_of_a_closure $ recv.as_ref!
  | _                                                                 = None

pub(crate) atom : &mut Parser -> Result Expr ParseError
atom p =
  expr = prefix p
  'done
    loop
      | (postfix p expr)? is Ok grown      =
        expr = grown
      | (postfix p expr)? is Err unchanged =
        break 'done Ok unchanged

argument : &mut Parser -> Result Expr ParseError
argument p =
  expr = prefix p
  'done
    loop
      | p.check (&TokenKind.Dot) and p.peek!.fresh_line =
        break 'done Ok expr

      | (postfix p expr)? is Ok grown      =
        expr = grown
      | (postfix p expr)? is Err unchanged =
        break 'done Ok unchanged

pub(crate) binary_op : &mut Parser -> Option BinaryOp
binary_op p =
  found = word_power p
  p.advance!
  Some found.0

pub(crate) digit_precedence : &str -> Option u8
digit_precedence "0" = Some 0
digit_precedence "1" = Some 1
digit_precedence "2" = Some 2
digit_precedence "3" = Some 3
digit_precedence "4" = Some 4
digit_precedence "5" = Some 5
digit_precedence "6" = Some 6
digit_precedence "7" = Some 7
digit_precedence "8" = Some 8
digit_precedence "9" = Some 9
digit_precedence _   = None

pub(crate) operator_chains : &Parser -> &Ident -> bool
operator_chains p spelling =
  | &p.peek!.kind is TokenKind.UserOp next = next == &spelling.text
  | _                                      = false

previous_comparison : &Expr -> BinaryOp -> Option (BinaryOp, Expr)
previous_comparison lhs next =
  | next.compare_method!.is_none!                                      = None
  | lhs.comparison_chain! is Some (_, links)                           =
    last = links.last!
    Some (last.0, last.1.clone!)
  | lhs is Expr.Binary { op, rhs, .. } and op.compare_method!.is_some! = Some (*op, rhs.as_ref!.clone!)
  | _                                                                  = None

unchainable : BinaryOp -> BinaryOp -> Span -> ParseError
unchainable before next at = ParseError.with_help Code.NonAssociativeOperator (format "`{(.voltaic_text before)}` followed by `{(.voltaic_text next)}` does not chain") (format "a comparison chains only in one direction, as in `a < b <= c` or `a > b >= c`. Write the conjunction, `a {(.voltaic_text before)} b and b {(.voltaic_text next)} c`, or parenthesise the comparison you mean as a `bool`") at
```

The `retired_*` functions refuse spellings that are no longer operators, each with the
current spelling in its help.

```voltaic
pub(crate) at_pipe : &Parser -> bool
at_pipe p =
  | p.check (&TokenKind.Or) and p.peek_at 1 is Some gt and &gt.kind is TokenKind.Gt = gt.span.0 == p.peek_span!.1
  | _                                                                               = false

pub(crate) retired_pipe : &Parser -> ParseError
retired_pipe p = ParseError.with_help Code.RetiredSpelling "`|>` is no longer an operator".to_string! "write the stage as a method call on its receiver: `x |> .max 3` is `x.max 3`, and a chain continues on the next line with a leading `.name` indented deeper. `voltaic migrate` rewrites the old spelling. Row 99 wave 3 deleted the pipeline: the `.` chain says the same thing" p.peek_span!

opens_an_indented_body : &Parser -> bool
opens_an_indented_body p =
  | (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.Indent)  = true
  | (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.Newline) = (p.peek_at 2).is_some_and (t -> t.kind == TokenKind.Indent)
  | _                                                            = false

pub(crate) retired_try : &Parser -> ParseError
retired_try p = ParseError.with_help Code.RetiredSpelling "`try` is no longer a block keyword".to_string! "let `?` return from a function: a function whose body is `try` over an indented body is the same function with the `try` removed, and a `try` bound to a name is a helper function that returns the `Option` or `Result`, called for its value. `voltaic migrate` respells the function-tail form. Row 95 section 10 deleted the block: `?` stays, and so does propagation by `~` (docs/DECLINED.md)" p.peek_span!

pub(crate) retired_composition : &Parser -> Option ParseError
retired_composition p =
  | &p.peek!.kind is TokenKind.Compose or TokenKind.ComposeBack = Some $ ParseError.with_help Code.RetiredSpelling "`>>>` and `<<<` are no longer operators".to_string! "write the composition as a lambda that applies both functions: `f >>> g` and `g <<< f` are each a lambda over `x` whose body is `g (f x)`. Row 99 wave 3 deleted both operators: a lambda says the same thing in the spelling every other function uses" p.peek_span!
  | _                                                           = None

pub(crate) retired_coalesce : &Parser -> Option ParseError
retired_coalesce p =
  | &p.peek!.kind is TokenKind.Coalesce = Some $ ParseError.with_help Code.RetiredSpelling "`??` is no longer an operator".to_string! "write `else`: `x ?? v` is `x else v`, and `x catch v` is `x else v` too. `voltaic migrate` respells both" (p.peek!.span)
  | _                                   = None

pub(crate) refused_turbofish : &Parser -> Option ParseError
refused_turbofish p =
  | p.check (&TokenKind.ColonColon) and (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.Lt) = Some $ ParseError.with_help Code.RetiredSpelling "Voltaic has no turbofish `::<…>`".to_string! "ascribe the type and rustc infers the argument: write the binding as `xs : Vec u8 = (…).collect ()`, or ascribe the expression, as in `((…).collect ()) : Vec u8`. Where no value carries the type, as in `size_of::<T>()`, write the call in a `rust` block. `docs/DECLINED.md` records the decline" (p.peek_span!.0, (p.peek_at 1).map_or (p.peek_span!.1) (t -> t.span.1))
  | _                                                                                           = None

pub(crate) retired_catch : &Parser -> Option ParseError
retired_catch p =
  | &p.peek!.kind is TokenKind.Ident named and named.as_str! == "catch" = Some $ ParseError.with_help Code.RetiredSpelling "`catch` is no longer an operator".to_string! "write `else`: `x catch v` is `x else v`, and `x catch e -> body` is `x else e -> body`. `voltaic migrate` respells both" (p.peek!.span)
  | _                                                                   = None

unbracketed_typed_parameter : &Expr -> &str -> &TokenKind -> bool
unbracketed_typed_parameter lhs ty next =
  | lhs is Expr.Ident name =
    | next is TokenKind.Arrow = true
    | _                       =
      | ty.rfind "->" is Some arrow =
        result   = (ty.split_at (arrow + 2)).1
        mentions = (result.split ((c : char) -> not c.is_alphanumeric! and c != '_')).any (word -> word == name.text)
        ends     = next is TokenKind.RParen or TokenKind.RBracket or TokenKind.Comma or TokenKind.Newline or TokenKind.Indent or TokenKind.Dedent or TokenKind.Eof or TokenKind.Eq or TokenKind.ColonEq or TokenKind.Kw (Keyword.Else)
        mentions or not ends
      | _                           = false
  | _                      = false

ends_a_pattern_run : &Parser -> bool
ends_a_pattern_run p =
  | p.check (&TokenKind.Kw Keyword.Is) = true
  | _                                  = (binary_power $ &p.peek!.kind).is_some_and (rung -> rung.1 > BinaryOp.And.power!)

names_a_binder : &str -> bool
names_a_binder name = not name.contains "::" and name.chars!.next!.is_some_and (c -> c.is_lowercase! or c == '_')
```

`parse_expr` is the climb: it reads an application, then a type ascription `: T`, a cast
`as T`, a pattern test `is P`, an `else` fallback, or a binary operator whose left power is
at least `min`, recursing for the right side. Declared operators take part through
`user_rung`. `parse_spine` reads a signature's types. After `is`, `or` continues the pattern (Q8,
[doc 139 §3.1](<../../../docs/139 - Voltaic 4 Tokens.md#31-the-40-spelling-and-the-grammar>)); when alternatives run on into a
token no pattern can be followed by, which `ends_a_pattern_run` recognises, the test is
`VLT0170` and its help brackets the test. An ascription of a lone name to an arrow type that
mentions the name after its arrow, or that `->` or anything but a closer follows, is the 3.x
typed parameter written without its backslash: `unbracketed_typed_parameter` refuses it with
`VLT0171` (§4.1 row 9).

```voltaic
pub(crate) parse_expr : &mut Parser -> u8 -> Result Expr ParseError
parse_expr p min =
  lhs = application p
  'done
    loop
      | min == 0 and p.check (&TokenKind.Colon)                  =
        p.advance!
        ty = capture_type p "expected a type after `:`" TypeStop.Greedy
        at = (lhs.span!.0, ty.span.1)
        | unbracketed_typed_parameter (&lhs) (&ty.text) $ &p.peek!.kind =
          break 'done Err $ ParseError.with_help Code.LambdaShape "a typed lambda parameter is bracketed" "write `((c : char) -> …)`: without the brackets, `c : char -> …` reads as `c` ascribed the arrow type `char -> …`" at
        lhs = Expr.Ascribe inner: (Box.new lhs) ty: (field_arrow ty) span: at
        ()
      | min <= CAST_POWER and p.check (&TokenKind.Kw Keyword.As) =
        p.advance!
        ty = capture_type p "expected a type after `as`" TypeStop.Atom
        | ty.text.ends_with "*" =
          break 'done Err $ ParseError.with_help Code.ExpectedType "a `*` cannot follow the type of a cast" "`as T` ends the cast, and `*` is Rust's raw-pointer prefix, as in `*const u8`. Put a space and an operand after the `*` to multiply, or drop it" (ty.span.0, ty.span.1)
        at  = (lhs.span!.0, ty.span.1)
        lhs = Expr.Cast inner: (Box.new lhs) ty: ty span: at
        ()
      | min <= 1 and p.check (&TokenKind.Dollar)                 =
        p.advance!
        arg = parse_expr p 1
        at  = (lhs.span!.0, arg.span!.1)
        lhs = Expr.Call callee: (Box.new lhs) args: (vec arg) is_dollar: true span: at
        ()
      | _                                                        =
        | user_rung p is Some declared =
          | declared.2 < min =
            break 'done Ok lhs
          spelling = declared.0
          p.advance!
          rhs  = parse_expr p declared.3
          span = (lhs.span!.0, rhs.span!.1)
          | declared.1 == Fixity.NonAssoc and operator_chains p (&spelling) =
            break 'done Err $ ParseError.with_help Code.NonAssociativeOperator (format "`{spelling.text}` was declared `infix`, so it does not chain") "write the grouping — `(a {spelling.text} b) {spelling.text} c` — or declare it `infixl` or `infixr`" p.peek_span!
          lhs = Expr.UserBinary
            spelling: spelling
            fixity: declared.1
            precedence: declared.5
            target: declared.4
            lhs: Box.new lhs
            rhs: Box.new rhs
            span: span
          ()
        | _                            =
          | p.just_dedented! and p.check (&TokenKind.Or) =
            break 'done Ok lhs

          | at_pipe p =
            break 'done Err $ retired_pipe p

          | p.check (&TokenKind.Kw Keyword.Is) =
            | IS_POWER < min =
              break 'done Ok lhs
            p.advance!
            pattern      = pattern_test p
            at           = pattern.span!
            alternatives = pattern is Pattern.Or _
            | alternatives and ends_a_pattern_run p =
              break 'done Err $ ParseError.with_help Code.OrAfterIs "after `is`, `or` continues the pattern" "so the alternatives here ran on into a value, and the token after them cannot follow a pattern. To test and then take a disjunction, bracket the test: `(x is A) or y > 0`" (lhs.span!.0, p.peek_span!.1)
            bound : Vec String = (pattern.binders!.into_iter!.filter (name -> names_a_binder name)).collect!
            listed             = bound.join "`, `"
            after_or =
              | alternatives = ". If the `or` was meant as a disjunction, bracket the test: `(x is A) or y`, since after `is` an `or` continues the pattern"
              | _            = ""
            | not bound.is_empty! = p.r#errors.push (ParseError.with_help Code.PatternTestBinds (format "this pattern test binds `{listed}`, and a test used as a value cannot bind") (format "a pattern test is a `bool` here, so its pattern may hold constructors, literals and `_` only. To bind a name, make the test a ladder condition — `| e is Some v = …` — where the name is in scope for the row's body, or write `_` in its place{after_or}") at)
            span = (lhs.span!.0, at.1)
            lhs  = Expr.Is inner: (Box.new lhs) pattern: pattern span: span
            ()
          | _                                  =
            Some rung = word_power p else
              | retired_composition p is Some retired =
                break 'done Err retired

              | retired_coalesce p is Some retired =
                break 'done Err retired

              | refused_turbofish p is Some refused =
                break 'done Err refused

              | &p.peek!.kind is TokenKind.UserOp spelling =
                break 'done Err $ ParseError.with_help Code.UndeclaredOperator (format "`{spelling}` is not declared in this file") "declare it above its first use — `infixl 6 {spelling} = Set::union`. An operator's scope is the file, which is plan 14 decision 4's refusal of name resolution" p.peek_span!
              break 'done Ok lhs
            | rung.1 < min or rung.0 == BinaryOp.Else and p.bare_else =
              break 'done Ok lhs
            previous = previous_comparison (&lhs) rung.0
            | &previous is Some (before, _) and (rung.0.ascends!.is_none! or before.ascends! != rung.0.ascends!) =
              at = p.peek_span!
              p.advance!
              _skipped = parse_expr p rung.2
              break 'done Err $ unchainable (*before) rung.0 at
            p.advance!
            rhs =
              | rung.0 == BinaryOp.Else and handler_head p = handler p
              | _                                          = parse_expr p rung.2
            span = (lhs.span!.0, rhs.span!.1)
            | previous is Some (_, middle) =
              link = Expr.Binary
                op: rung.0
                span: (middle.span!.0, rhs.span!.1)
                lhs: Box.new middle
                rhs: Box.new rhs
              lhs = Expr.Binary op: BinaryOp.And lhs: (Box.new lhs) rhs: (Box.new link) span: span
              ()
            | _                            =
              lhs = Expr.Binary op: rung.0 lhs: (Box.new lhs) rhs: (Box.new rhs) span: span

pub(crate) parse_spine : &mut Parser -> Result (Vec TypeExpr) ParseError
parse_spine p =
  spine = vec $ capture_type p "expected a type after `::`" TypeStop.Greedy
  loop
    | not p.check (&TokenKind.Arrow) =
      break
    p.advance!
    spine.push (capture_type p "expected a type after `->`" TypeStop.Greedy)
  Ok spine
```

`postfix` reads what follows an operand, such as `?`, or answers `Err` with the operand
unchanged when nothing does: after a dedent, before a list argument or before a spaced
hole.

```voltaic
@allow clippy::result_large_err
pub(crate) postfix : &mut Parser -> Expr -> Result (Result Expr Expr) ParseError
postfix p lhs =
  | p.just_dedented! = Ok $ Err lhs
  | _                =
    | lhs is Expr.Unit { .. } = Ok $ Err lhs
    | _                       =
      start = lhs.span!.0

      | (opens_a_list_argument p $ lhs) or opens_a_hole p and p.peek!.ws_before         = Ok $ Err lhs
      | p.check (&TokenKind.Question)                                                   =
        glued = (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.Dot and not t.ws_before)
        | glued =
          at = p.peek_span!
          Err $ optional_chaining (at.0, at.1 + 1)
        | _     =
          p.advance!
          Ok $ Ok (Expr.Try inner: (Box.new lhs) span: (start, p.prev_span!.1))
      | p.check (&TokenKind.Bang) and not p.peek!.ws_before and takes_a_bang lhs        =
        bang = p.peek_span!
        p.advance!
        Ok $ Ok $ bang_call lhs (start, bang.1) bang
      | p.check (&TokenKind.LBracket)                                                   =
        p.advance!
        p.skip_layout!
        index = parse_expr p 0
        p.skip_layout!
        (p.expect (&TokenKind.RBracket) "expected `]` to close the index")?
        Ok $ Ok (Expr.Index recv: (Box.new lhs) index: (Box.new index) span: (start, p.prev_span!.1))
      | p.check (&TokenKind.LBrace)                                                     =
        braces = p.in_braces
        p.in_braces = true
        held = ~record_literal p lhs
        p.in_braces = braces
        ~held.map Ok
      | p.check (&TokenKind.Dot)                                                        =
        p.advance!
        | &p.peek!.kind is TokenKind.Int digits =
          index_name = Ident text: digits.clone! span: p.peek_span!
          p.advance!
          Ok $ Ok (Expr.Field recv: (Box.new lhs) name: index_name span: (start, p.prev_span!.1))
        | _                                     =
          name = member_name p "expected a field name or a tuple index after `.`"
          | p.check (&TokenKind.LParen) and not p.peek!.ws_before = Err $ method_call_syntax (&name.text) (start, name.span.1)
          | _                                                     = Ok $ Ok (Expr.Field recv: (Box.new lhs) name: name span: (start, p.prev_span!.1))
      | p.check (&TokenKind.At) and not p.peek!.ws_before and glued_mode p is Some mode =
        p.advance!
        p.advance!
        span = (start, mode.span.1)
        Ok $ Ok (Expr.ModeAscribe inner: (Box.new lhs) mode: mode span: span)
      | _                                                                               = Ok $ Err lhs
```

A `!` glued after a `.member` or a closing `)` is the no-argument call of
[doc 139 §6.1](<../../../docs/139 - Voltaic 4 Tokens.md#61-the-40-spelling-and-the-lexing-rule>):
`takes_a_bang` is where it may stand, and `bang_call` builds the node `x.f ()` and `(e) ()`
build, so nothing after the parser can tell the two spellings apart
([§6.2](<../../../docs/139 - Voltaic 4 Tokens.md#62-lowering>)). The unit argument
spans the `!` itself, one byte where `()` is two, which is how `is_bang_call` knows a
call ended in `!`: such a call takes no arguments, so one juxtaposed after it at the head
of an application is `VLT0172`. `.must!` is the one exception: it builds the `.must` node
3.x wrote, spanning the `!`, because `.must` is the unwrap the driver lowers and never a
method of its own (Q7 of
[doc 138 §6.2](<../../../docs/138 - Voltaic 4 Plan of Plans.md#62-surface-batch-0-a>)).
A bare `name!` is not here; `macro_call` reads it, and the driver decides whether it names
a macro or a function.

```voltaic
takes_a_bang : &Expr -> bool
takes_a_bang (Expr.Field { .. } or Expr.Paren { .. }) = true
takes_a_bang _ = false

bang_call : Expr -> Span -> Span -> Expr
bang_call lhs span bang =
  | lhs is Expr.Field { recv, name, .. } and name.text == "must" = Expr.Field recv: recv name: name span: span
  | lhs is Expr.Field { recv, name, .. }                         = Expr.Dot recv: recv name: name args: (vec (Expr.Unit span: bang)) span: span
  | lhs is other                                                 = Expr.Call callee: (Box.new other) args: (vec (Expr.Unit span: bang)) is_dollar: false span: span

is_bang_call : &Expr -> bool
is_bang_call e = 'done
  args =
    | e is Expr.Dot { args, .. } or Expr.Call { args, .. } = args
    | _                                                    =
      break 'done false
  | args.as_slice! is [Expr.Unit { span }] = span.1 == span.0 + 1
  | _                                      = false
```

`MODE_NAMES` are the mode ascriptions a value may carry, and `glued_mode` reads one.
`prefix` reads an operand that starts with a prefix operator, a literal, a bracket, a
lambda, a block form or a name.

```voltaic
pub(crate) const MODE_NAMES : &[&str] = &["clone", "owned", "shared", "unique"]

glued_mode : &Parser -> Option Ident
glued_mode p =
  next = p.peek_at 1
  | next.ws_before = None
  | _              =
    | &next.kind is TokenKind.Ident text and MODE_NAMES.contains (&text.as_str!) = Some (Ident text: text.clone! span: next.span)
    | _                                                                          = None

pub(crate) prefix : &mut Parser -> Result Expr ParseError
prefix p =
  start = p.peek_span!.0
  | opens_a_hole p                                                                              = hole p
  | unary_op p is Some op                                                                       =
    operand = parse_expr p PREFIX_POWER
    span    = (start, operand.span!.1)
    Ok (Expr.Unary op: op operand: (Box.new operand) span: span)
  | opens_a_bare_lambda p                                                                       = lambda p
  | p.peek!.kind.clone! is TokenKind.Int text or TokenKind.Float text                           =
    span = p.peek_span!
    p.advance!
    number = Expr.Num text: text span: span
    Ok $ crate.unit.measured_literal p number
  | p.peek!.kind.clone! is TokenKind.Str { parts, raw }                                         =
    span = p.peek_span!
    p.advance!
    interpolates = false
    it = (&parts).into_iter!
    loop
      Some part = it.next! else break
      | part is StrPart.Interp { .. } =
        interpolates = true
      | _                             = ()
    | interpolates             = ~interpolated_string (&parts) span (&mut p.units) (&mut p.labels)
    | raw.starts_with "\"\"\"" =
      mut joined = String.new!
      pieces = (&parts).into_iter!
      loop
        Some part = pieces.next! else break
        | part is StrPart.Text text     = joined.push_str text.as_str!
        | part is StrPart.Interp { .. } = unreachable "checked above"
      body = rust_string_body $ &joined
      Ok (Expr.StrLit value: (format "\"{body}\"") span: span)
    | _                        = Ok (Expr.StrLit value: (unbrace $ &raw) span: span)
  | p.peek!.kind.clone! is TokenKind.RawStr { text, hashes }                                    =
    span = p.peek_span!
    p.advance!
    pad = "#".repeat hashes
    Ok $ Expr.RawLit text: (format "r{pad}\"{text}\"{pad}") span: span
  | p.peek!.kind.clone! is TokenKind.ByteStr text                                               =
    span = p.peek_span!
    p.advance!
    body = rust_string_body $ &text
    Ok $ Expr.RawLit text: (format "b\"{body}\"") span: span
  | p.peek!.kind.clone! is TokenKind.CStr text                                                  =
    span = p.peek_span!
    p.advance!
    body = rust_string_body $ &text
    Ok $ Expr.RawLit text: (format "c\"{body}\"") span: span
  | p.peek!.kind.clone! is TokenKind.Byte value                                                 =
    span = p.peek_span!
    p.advance!
    Ok (Expr.RawLit text: (byte_literal value) span: span)
  | p.peek!.kind.clone! is TokenKind.Kw (Keyword.Async)                                         = ~modified_block p Keyword.Async start
  | p.peek!.kind.clone! is TokenKind.Kw (Keyword.Unsafe)                                        = ~modified_block p Keyword.Unsafe start
  | p.peek!.kind.clone! is TokenKind.Ident text and text == "try" and opens_an_indented_body p  = Err $ retired_try p
  | p.peek!.kind.clone! is TokenKind.Char value                                                 =
    span = p.peek_span!
    p.advance!
    Ok (Expr.Char value: value span: span)
  | p.peek!.kind.clone! is TokenKind.Kw (Keyword.True)                                          =
    span = p.peek_span!
    p.advance!
    Ok (Expr.Bool value: true span: span)
  | p.peek!.kind.clone! is TokenKind.Kw (Keyword.False)                                         =
    span = p.peek_span!
    p.advance!
    Ok (Expr.Bool value: false span: span)
  | p.peek!.kind.clone! is TokenKind.At                                                         =
    p.advance!
    name = p.ident "expected a field name after `@`"
    span = (start, name.span.1)
    Ok (Expr.SelfField name: name span: span)
  | p.peek!.kind.clone! is TokenKind.AtAt                                                       =
    p.advance!
    name = p.ident "expected a name after `@@`"
    span = (start, name.span.1)
    Ok (Expr.SelfType name: name span: span)
  | opens_a_par p                                                                               =
    outer  = p.bare_else
    braces = p.in_braces
    p.bare_else = false
    p.in_braces = false
    held = ~parallel p start
    p.bare_else = outer
    p.in_braces = braces
    held
  | p.peek!.kind.clone! is TokenKind.LBracket                                                   =
    outer  = p.bare_else
    braces = p.in_braces
    p.bare_else = false
    p.in_braces = false
    held = ~bracketed p
    p.bare_else = outer
    p.in_braces = braces
    held
  | p.peek!.kind.clone! is TokenKind.LBrace                                                     =
    outer  = p.bare_else
    braces = p.in_braces
    p.bare_else = false
    p.in_braces = true
    held = ~braced p
    p.bare_else = outer
    p.in_braces = braces
    held
  | p.peek!.kind.clone! is TokenKind.LParen                                                     =
    outer  = p.bare_else
    braces = p.in_braces
    p.bare_else = false
    p.in_braces = false
    held = ~group p start
    p.bare_else = outer
    p.in_braces = braces
    held
  | p.peek!.kind.clone! is TokenKind.Kw (Keyword.Rust)                                          =
    p.advance!
    hatched = rust_hatch p
    Ok (Expr.RustHatch code: hatched.0 span: (start, p.prev_span!.1))
  | p.peek!.kind.clone! is TokenKind.Shl                                                        = ~binary_construction p
  | p.peek!.kind.clone! is TokenKind.Backslash                                                  = ~lambda p
  | p.peek!.kind.clone! is TokenKind.Kw (Keyword.Move)                                          = ~lambda p
  | p.peek!.kind.clone! is TokenKind.Kw (Keyword.Do)                                            = ~bind_block p start
  | p.peek!.kind.clone! is TokenKind.Newline                                                    = ~block_expr p None start
  | p.peek!.kind.clone! is TokenKind.Label name                                                 =
    p.advance!
    ~block_expr p (Some name) start
  | p.peek!.kind.clone! is TokenKind.Ident text and text == "case" and names_the_retired_case p = Err $ retired_case p
  | p.peek!.kind.clone! is TokenKind.Kw (Keyword.SelfValue)                                     =
    span = p.peek_span!
    p.advance!
    Ok $ Expr.Ident $ Ident text: "self".to_string! span: span
  | p.peek!.kind.clone! is TokenKind.Kw (Keyword.SelfType)                                      =
    span = p.peek_span!
    p.advance!
    Ok $ Expr.Ident $ Ident text: "Self".to_string! span: span
  | p.peek!.kind.clone! is TokenKind.Dot                                                        =
    p.advance!
    name = member_name p "expected a method name after `.`"
    span = (start, name.span.1)
    Ok (Expr.MethodRef name: name span: span)
  | p.peek!.kind.clone! is TokenKind.Ident _                                                    = ~macro_call p
  | names_given p                                                                               = Err $ reserved_given p
  | _                                                                                           = Err $ ParseError.r#with Code.ExpectedExpression "expected an expression" p.peek_span!
```

`starts_argument` decides whether a token can begin an argument, which is what ends an
application. `unary_op` reads a prefix operator, `user_rung` a declared operator's
fixity, and `group` a parenthesised expression or tuple. The functions after it recognise a
borrow, a typed hole `_` and a list argument.

`and`, `or` and `not` are the 4.0 spellings of `&&`, `||` and `!`, at the same rungs and
building the same nodes ([doc 139 §3](<../../../docs/139 - Voltaic 4 Tokens.md#3-506--and-or-not>)).
`or` is a keyword, so it is an operator wherever a binary operator can stand. `and` and `not`
are still names in the window (§3.3): `word_ahead` reads one as the operator only when an
operand follows it, `starts_an_operand` says what can, and `starts_an_argument` keeps such
a word out of an application's arguments. `word_power` is the precedence lookup with the
words in it. `opens_a_bare_lambda` is the slot scan at the start of an operand
([§4.1](<../../../docs/139 - Voltaic 4 Tokens.md#41-the-40-spelling-the-admission-rule-and-the-ambiguity-table>)):
an operand position reached from a slot holds a lambda when the scan meets `->`, and an
argument position refuses one with `VLT0171`.

```voltaic
pub(crate) opens_a_bare_lambda : &Parser -> bool
opens_a_bare_lambda p =
  | &p.peek!.kind is TokenKind.Ident _ or TokenKind.LParen or TokenKind.Arrow = (bare_lambda_arrow $ p.rest!).is_some!
  | _                                                                         = false

pub(crate) starts_an_argument : &Parser -> bool
starts_an_argument p = starts_argument (&p.peek!.kind) and not word_ahead p "and" and not word_ahead p "not"

pub(crate) word_ahead : &Parser -> &str -> bool
word_ahead p word =
  | &p.peek!.kind is TokenKind.Ident text and text == word = (p.peek_at 1).is_some_and (t -> starts_an_operand $ &t.kind)
  | _                                                      = false

pub(crate) starts_an_operand : &TokenKind -> bool
starts_an_operand kind =
  | starts_argument kind                                                                                                                                             = true
  | kind is TokenKind.Bang or TokenKind.Minus or TokenKind.Star or TokenKind.Amp or TokenKind.AndAnd or TokenKind.Tilde or TokenKind.LBracket or TokenKind.Backslash = true
  | kind is TokenKind.Kw (Keyword.Move or Keyword.Async or Keyword.Unsafe)                                                                                           = true
  | _                                                                                                                                                                = false

pub(crate) word_power : &Parser -> Option (BinaryOp, u8, u8)
word_power p =
  | word_ahead p "and"                 = binary_power $ &TokenKind.AndAnd
  | p.check (&TokenKind.Kw Keyword.Or) = binary_power $ &TokenKind.OrOr
  | _                                  = binary_power $ &p.peek!.kind

pub(crate) starts_argument : &TokenKind -> bool
starts_argument (TokenKind.Int _ or TokenKind.Float _ or TokenKind.Str { .. } or TokenKind.RawStr { .. } or TokenKind.ByteStr _ or TokenKind.CStr _ or TokenKind.Char _ or TokenKind.Byte _ or TokenKind.Ident _ or TokenKind.LParen or TokenKind.At or TokenKind.AtAt) = true
starts_argument (TokenKind.Kw (Keyword.True or Keyword.False or Keyword.SelfValue or Keyword.SelfType)) = true
starts_argument _ = false

pub(crate) unary_op : &mut Parser -> Option UnaryOp
unary_op p = 'done
  op =
    | p.peek!.kind is TokenKind.Minus = UnaryOp.Neg
    | p.peek!.kind is TokenKind.Bang  = UnaryOp.Not
    | word_ahead p "not"              = UnaryOp.Not
    | p.peek!.kind is TokenKind.Star  = UnaryOp.Deref
    | p.peek!.kind is TokenKind.Tilde = UnaryOp.Reify
    | p.peek!.kind is TokenKind.Amp   =
      p.advance!
      | p.peek!.kind == TokenKind.Ident "raw".to_string! and (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.Kw Keyword.Const) =
        p.advance!
        p.advance!
        break 'done Some UnaryOp.RawConst
      | p.peek!.kind == TokenKind.Ident "raw".to_string! and (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.Kw Keyword.Mut)   =
        p.advance!
        p.advance!
        break 'done Some UnaryOp.RawMut
      | p.eat_keyword Keyword.Mut                                                                                                  =
        break 'done Some UnaryOp.RefMut
      break 'done Some UnaryOp.Ref
    | _                               =
      break 'done None
  p.advance!
  Some op

pub(crate) user_rung : &Parser -> Option (Ident, Fixity, u8, u8, String, u8)
user_rung p =
  | &p.peek!.kind is TokenKind.UserOp text =
    declared   = p.fixities.get text.as_str!
    fixity     = declared.0
    precedence = declared.1
    powers     = fixity.powers precedence
    spelling   = Ident text: text.clone! span: p.peek_span!
    Some (spelling, fixity, powers.0, powers.1, declared.2.clone!, precedence)
  | _                                      = None

group : &mut Parser -> usize -> Result Expr ParseError
group p start =
  p.advance!
  p.skip_layout!
  | p.check (&TokenKind.RParen) =
    p.advance!
    Ok (Expr.Unit span: (start, p.prev_span!.1))
  | _                           =
    full_range = p.check (&TokenKind.DotDot) and (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.RParen)
    | full_range =
      dots = p.peek_span!
      p.advance!
      p.advance!
      everything = Expr.RawLit text: "..".to_string! span: dots
      Ok (Expr.Paren inner: (Box.new everything) span: (start, p.prev_span!.1))
    | _          =
      sectioned = section p start
      | sectioned is Some found = Ok found
      | _                       =
        inner = parse_expr p 0
        p.skip_layout!
        | p.check (&TokenKind.Comma) =
          items = vec inner
          loop
            | not p.check (&TokenKind.Comma) =
              break
            p.advance!
            p.skip_layout!
            | p.check (&TokenKind.RParen) =
              break
            items.push (parse_expr p 0)
            p.skip_layout!
          (p.expect (&TokenKind.RParen) "expected `)` to close the tuple")?
          Ok (Expr.Tuple items: items span: (start, p.prev_span!.1))
        | _                          =
          (p.expect (&TokenKind.RParen) "expected `)` to close the group")?
          Ok (Expr.Paren inner: (Box.new inner) span: (start, p.prev_span!.1))

pub(crate) opens_a_borrow : &Parser -> bool
opens_a_borrow p = p.check (&TokenKind.Amp) and p.peek!.ws_before and (p.peek_at 1).is_some_and (t -> not t.ws_before)

pub(crate) opens_a_hole : &Parser -> bool
opens_a_hole p = p.check (&TokenKind.Question) and (p.peek_at 1).is_some_and glued_name

pub(crate) hole : &mut Parser -> Result Expr ParseError
hole p =
  start = p.peek_span!.0
  p.advance!
  name = p.ident "expected the hole's name after `?`"
  Ok $ Expr.Ident (Ident text: (format "?{name.text}") span: (start, name.span.1))

glued_name : &Token -> bool
glued_name t =
  | t.kind is TokenKind.Ident _ = not t.ws_before
  | _                           = false

pub(crate) opens_a_list_argument : &Parser -> &Expr -> bool
opens_a_list_argument p head =
  | head is Expr.MethodRef { .. } = p.check (&TokenKind.LBracket) and p.peek!.ws_before
  | head is Expr.Field { .. }     = p.check (&TokenKind.LBracket) and p.peek!.ws_before and brackets_a_list p
  | _                             = false

brackets_a_list : &Parser -> bool
brackets_a_list p =
  depth : i32 = 0
  at : usize  = 0
  'done
    loop
      Some t = p.peek_at at else break 'done false
      | t.kind is TokenKind.Eof =
        break 'done false

      | t.kind is TokenKind.Comma and depth == 1 =
        break 'done true

      | t.kind is TokenKind.LParen or TokenKind.LBracket or TokenKind.LBrace =
        depth += 1
      | t.kind is TokenKind.RParen or TokenKind.RBracket or TokenKind.RBrace =
        depth -= 1
      | _                                                                    = ()

      | depth == 0 =
        break 'done false
      at += 1
```

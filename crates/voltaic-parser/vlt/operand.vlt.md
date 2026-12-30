# Operand forms

The readers for the operand forms that need more than a token: assignments, records,
lambdas, macros, sections, constructions and the receiver. `assign_tail` reads `:=` or a
compound assignment after a place, and a plain `=` after a place that is not a bare name:
a field, an index or a dereference, which [#511](<../../../docs/140 - 141 - What Is Implicit.md#51-the-40-spelling-q11>)
makes an assignment at any depth. `is_place` is that test; a bare name is a binding's
pattern, and the driver decides whether it binds or assigns.

```voltaic
import voltaic_ast.{BitValue, Container, Ident, Qualifier}
import voltaic_lexer.{Span, Token, TokenKind}

import crate.ParseError
import crate.block.{qualifiers, reaches_a_draw_arrow}
import crate.expr.{atom, binary_op, parse_expr, retired_composition}
import crate.item.retired_spelling
import crate.pattern.{pattern, pattern_alt}
import crate.signature.{capture_type, rust_generic}
import crate.support.above_bitor
import crate.token.{expr_from_tokens, member_name, rust_string_body, token_text}

pub(crate) assign_tail : &mut Parser -> Expr -> usize -> Result Expr ParseError
assign_tail p target start = 'done
  op =
    | p.check (&TokenKind.ColonEq) or p.check (&TokenKind.Eq) and is_place target =
      p.advance!
      None
    | _                                                                           =
      Some chosen = compound_assign p else break 'done Ok target
      Some chosen
  value = Box.new $ p.value_or_ladder!
  Ok (Expr.Assign target: (Box.new target) op: op value: value span: (start, p.prev_span!.1))

is_place : &Expr -> bool
is_place (Expr.Field { .. } or Expr.Index { .. } or Expr.SelfField { .. }) = true
is_place (Expr.Unary { op = voltaic_ast.UnaryOp.Deref, .. }) = true
is_place (Expr.Paren { inner, .. }) = is_place inner
is_place _ = false
```

`binary_construction` reads `<<a:4, b:12, rest>>` in expression position, and
`construction_refusals` checks its widths and alignment
([doc 130](<../../../docs/130 - 132 - Little-Endian Binary Fields.md>)).

```voltaic
pub(crate) binary_construction : &mut Parser -> Result Expr ParseError
binary_construction p =
  start = p.peek_span!.0
  p.advance!
  fields : Vec BitValue    = Vec.new!
  tail : Option (Box Expr) = None
  'done
    loop
      | p.check (&TokenKind.Shr) =
        break
      at = p.peek_span!
      | p.check (&TokenKind.DotDot) =
        p.r#errors.push (ParseError.with_help Code.BinaryConstructionPattern (String.from "`..` is a binary pattern's rest, and a construction has no rest to match") "a construction writes its tail rather than matching it: put the bytes to append last, with no width, as in `<<kind:8, payload>>`" at)
        p.advance!
        break
      value =
        | &p.peek!.kind is TokenKind.Ident text and text == "_" =
          p.r#errors.push (ParseError.with_help Code.BinaryConstructionPattern (String.from "`_` skips bits when a pattern reads them, and a construction writes every bit") "write the value the bits should hold: `0:4` for four bits of zero padding" at)
          p.advance!
          Expr.Num text: (String.from "0") span: at
        | _                                                     = atom p
      | p.check (&TokenKind.At)        =
        p.r#errors.push (ParseError.with_help Code.BinaryConstructionPattern (String.from "`@ ..` binds a binary pattern's rest, and a construction's tail is the value itself") "drop the `@ ..`: `<<kind:8, payload>>` appends the bytes of `payload`" p.peek_span!)
        p.advance!
        | p.check (&TokenKind.DotDot) = p.advance!
        tail = Some $ Box.new value
        break
      | p.check (&TokenKind.Shr)       =
        tail = Some $ Box.new value
        break
      | not p.check (&TokenKind.Colon) =
        p.r#errors.push (ParseError.with_help Code.BinaryConstructionShape (String.from "expected `:` and the field's width in bits, as in `version:4`") "a field's value is a name, a literal, a field or a bracketed expression, so an application or an operator needs brackets, as in `(len xs):16`; only the last element of a construction goes without a width, and it is the tail" p.peek_span!)
        loop
          | &p.peek!.kind is TokenKind.Shr or TokenKind.Newline or TokenKind.Indent or TokenKind.Dedent or TokenKind.Eof =
            break
          p.advance!
        (p.expect (&TokenKind.Shr) "expected `>>` to close the binary construction")?
        break 'done Ok (Expr.BinaryBuild fields: fields tail: tail span: (start, p.prev_span!.1))
      p.advance!
      TokenKind.Int digits = &p.peek!.kind else break 'done Err $ ParseError.r#with Code.BinaryConstructionShape "expected the field's width in bits, a decimal integer" p.peek_span!
      width = digits.parse!.unwrap_or 0
      p.advance!
      order = (crate.pattern.byte_order p Code.BinaryConstructionShape)?
      fields.push (BitValue value: value width: width order: order span: (at.0, p.prev_span!.1))
      | not p.check (&TokenKind.Comma) =
        break
      p.advance!
    (p.expect (&TokenKind.Shr) "expected `>>` to close the binary construction")?
    span = (start, p.prev_span!.1)
    construction_refusals p fields span
    Ok (Expr.BinaryBuild fields: fields tail: tail span: span)

construction_refusals : &mut Parser -> &[BitValue] -> Span -> ()
construction_refusals p fields span =
  | fields.is_empty! =
    p.r#errors.push (ParseError.r#with Code.BinaryConstructionShape "a binary construction names at least one field before its tail" span)
    ()
  | _                =
    widths : Vec (usize, Span) = (fields.iter!.map (f -> (f.width, f.span))).collect!
    | voltaic_ast.bit_runs (&widths) is Err refused = p.r#errors.push (ParseError.r#with Code.BinaryConstructionShape refused.0 refused.1)
    at : usize = 0
    it = fields.iter!
    loop
      Some field = it.next! else break
      | voltaic_ast.little_refusal field.order at field.width is Some refused = p.r#errors.push (ParseError.r#with Code.BinaryConstructionShape refused field.span)
      at += field.width
      | &field.value is Expr.Num { text, span = at } and voltaic_ast.literal_value text is Some value and field.width < 128 and value >> field.width != 0 = p.r#errors.push (ParseError.with_help Code.BitValueTooWide (format "`{text}` does not fit in {field.width} bits") "a literal is checked where it is written, so one too wide for its field is refused; a computed value is masked to its width instead, as the reading side masks it" (*at))
    ()
```

`braced` reads a brace form and `bracketed` a list or, after a `|`, a comprehension.
`byte_literal` spells a byte, `compound_assign` reads `+=` and its kin, `constructor_path`
a capitalised path, and `field_init` one field of a record literal. A pattern's head is
always a path, so `separates_a_path` reads a glued `.` there as `::`, `Expr.Item { item, .. }`
as `Expr::Item { item, .. }`
([#512](<../../../docs/141 - Names, Records and Declarations.md#11-the-40-spelling>)).

```voltaic
pub(crate) braced : &mut Parser -> Result Expr ParseError
braced p =
  start = p.peek_span!.0
  (p.expect (&TokenKind.LBrace) "expected `{{`")?
  p.skip_layout!
  first = parse_expr p (above_bitor!)
  p.skip_layout!
  keyed = p.check (&TokenKind.Colon)
  element =
    | keyed =
      p.advance!
      p.skip_layout!
      value = parse_expr p (above_bitor!)
      p.skip_layout!
      Expr.Tuple items: (Vec.from ([first, value])) span: (start, p.prev_span!.1)
    | _     = first
  (p.expect (&TokenKind.Or) "expected `|` after the element of a set or map comprehension")?
  p.skip_layout!
  quals = qualifiers p
  p.skip_layout!
  (p.expect (&TokenKind.RBrace) "expected `}}` to close the comprehension")?
  container =
    | keyed = Container.Map
    | _     = Container.Set
  Ok (Expr.Comprehension
    element: Box.new element
    qualifiers: quals
    container: container
    parallel: false
    span: (start, p.prev_span!.1))

pub(crate) bracketed : &mut Parser -> Result Expr ParseError
bracketed p =
  start = p.peek_span!.0
  (p.expect (&TokenKind.LBracket) "expected `[`")?
  p.skip_layout!
  | p.check (&TokenKind.RBracket) =
    p.advance!
    Ok (Expr.List items: Vec.new! span: (start, p.prev_span!.1))
  | _                             =
    first = parse_expr p (above_bitor!)
    p.skip_layout!
    | p.check (&TokenKind.Or)   =
      p.advance!
      p.skip_layout!
      quals = qualifiers p
      p.skip_layout!
      (p.expect (&TokenKind.RBracket) "expected `]` to close the comprehension")?
      Ok (Expr.Comprehension
        element: Box.new first
        qualifiers: quals
        container: Container.Seq
        parallel: false
        span: (start, p.prev_span!.1))
    | p.check (&TokenKind.Semi) =
      p.advance!
      p.skip_layout!
      count = parse_expr p 0
      p.skip_layout!
      (p.expect (&TokenKind.RBracket) "expected `]` to close the array repeat")?
      Ok (Expr.ArrayRepeat value: (Box.new first) count: (Box.new count) span: (start, p.prev_span!.1))
    | _                         =
      items = vec first
      loop
        | not p.check (&TokenKind.Comma) =
          break
        p.advance!
        p.skip_layout!
        | p.check (&TokenKind.RBracket) =
          break
        items.push (parse_expr p 0)
        p.skip_layout!
      (p.expect (&TokenKind.RBracket) "expected `]` to close the list")?
      Ok (Expr.List items: items span: (start, p.prev_span!.1))

pub(crate) byte_literal : u8 -> String
byte_literal value =
  | value is b'\\'       = "b'\\\\'".to_string!
  | value is b'\''       = "b'\\''".to_string!
  | value is 0x20..=0x7E = format "b'{char.from value}'"
  | _                    = format "b'\\x{value | 02X}'"

pub(crate) compound_assign : &mut Parser -> Option BinaryOp
compound_assign p = 'done
  op =
    | p.peek!.kind is TokenKind.PlusEq    = BinaryOp.Add
    | p.peek!.kind is TokenKind.MinusEq   = BinaryOp.Sub
    | p.peek!.kind is TokenKind.StarEq    = BinaryOp.Mul
    | p.peek!.kind is TokenKind.SlashEq   = BinaryOp.Div
    | p.peek!.kind is TokenKind.PercentEq = BinaryOp.Rem
    | p.peek!.kind is TokenKind.CaretEq   = BinaryOp.BitXor
    | p.peek!.kind is TokenKind.AmpEq     = BinaryOp.BitAnd
    | p.peek!.kind is TokenKind.OrEq      = BinaryOp.BitOr
    | p.peek!.kind is TokenKind.ShlEq     = BinaryOp.Shl
    | p.peek!.kind is TokenKind.ShrEq     = BinaryOp.Shr
    | _                                   =
      break 'done None
  p.advance!
  Some op

ident_at : &Parser -> usize -> Option String
ident_at p n =
  t = p.peek_at n
  | &t.kind is TokenKind.Ident text = Some $ text.clone!
  | _                               = None

pub(crate) constructor_path : &mut Parser -> Option String
constructor_path p =
  | &p.peek!.kind is TokenKind.Ident first =
    reach = 0
    loop
      | not ((p.peek_at (reach + 1)).is_some_and separates_a_path and (ident_at p $ reach + 2).is_some!) =
        break
      reach += 2
    last_upper = (ident_at p reach).is_some_and (text -> text.chars!.next!.is_some_and char.is_uppercase)
    | not last_upper and not first.chars!.next!.is_some_and char.is_uppercase = None
    | _                                                                       =
      mut text = first.clone!
      p.advance!
      taken = 0
      loop
        | not (p.check (&TokenKind.ColonColon) or taken < reach and separates_a_path p.peek!) =
          break
        taken += 2
        p.advance!
        Some next = (member_name p "expected a name after `::`").ok! else break
        text.push_str "::"
        text.push_str (&next.text)
      Some text
  | _                                      = None

separates_a_path : &Token -> bool
separates_a_path t = t.kind == TokenKind.ColonColon or t.kind == TokenKind.Dot and not t.ws_before

pub(crate) field_init : &mut Parser -> Result FieldInit ParseError
field_init p =
  start = p.peek_span!.0
  name  = p.ident "expected a field name"
  value =
    | p.check (&TokenKind.Eq) =
      p.advance!
      Some $ p.value_or_ladder!
    | _                       = None
  Ok (FieldInit name: name value: value span: (start, p.prev_span!.1))
```

`interpolated_string` parses each interpolation of a string into an expression.
`lambda` reads `x -> body`, with or without the 3.x backslash
([doc 139 §4.1](<../../../docs/139 - Voltaic 4 Tokens.md#41-the-40-spelling-the-admission-rule-and-the-ambiguity-table>)),
and `handler` a handler literal. A bare lambda is found by `bare_lambda_arrow`, the slot
scan: from the start of a slot it steps over names and bracketed groups, and the slot
holds a lambda exactly when the first other token is `->`. It answers the arrow's index,
so the token pre-pass over a member's body can use it as well as the parser. A bare
lambda's parameter is a name, `_`, `()`, a bracketed tuple or a bracketed typed name
`(c : char)`; a constructor is refused with `VLT0171`, because a lambda's parameter cannot
fail to match. `bracketed_parameter` reads the typed form.

```voltaic
pub(crate) interpolated_string : &[StrPart] -> Span -> &mut crate.unit.UnitTable -> &mut Vec crate.label.LabelUse -> Result Expr ParseError
interpolated_string parts span units labels =
  mut out = Vec.with_capacity $ parts.len!
  it = parts.into_iter!
  loop
    Some part = it.next! else break
    | part is StrPart.Text text                                    = out.push (StrInterpPart.Text $ rust_string_body text)
    | part is StrPart.Interp { tokens, spec } and tokens.is_empty! = out.push (StrInterpPart.Interp expr: (Expr.Ident (Ident text: String.new! span: span)) spec: spec.clone!)
    | part is StrPart.Interp { tokens, spec }                      = out.push (StrInterpPart.Interp expr: (expr_from_tokens tokens span units labels) spec: spec.clone!)
  Ok (Expr.StrInterp parts: out span: span)

pub(crate) lambda : &mut Parser -> Result Expr ParseError
lambda p =
  start   = p.peek_span!.0
  is_move = p.eat_keyword Keyword.Move
  bare    = not p.check (&TokenKind.Backslash)
  'done
    | bare and (bare_lambda_arrow $ p.rest!).is_none! =
      break 'done Err $ ParseError.r#with Code.ExpectedToken "expected `\\` or a parameter list and `->` to open a lambda" p.peek_span!
    | not bare                                        = p.advance!
    mut params = Vec.new!
    loop
      | not (not p.check (&TokenKind.Arrow) and not p.at_eof!) =
        break
      unit  = p.check (&TokenKind.LParen) and (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.RParen)
      typed = p.check (&TokenKind.LParen) and (p.peek_at 1).is_some_and (t -> &t.kind is TokenKind.Ident _) and (p.peek_at 2).is_some_and (t -> t.kind == TokenKind.Colon)
      tuple = p.check (&TokenKind.LParen)
      | bare and &p.peek!.kind is TokenKind.Ident text and text.chars!.next!.is_some_and char.is_uppercase =
        break 'done Err $ ParseError.with_help Code.LambdaShape (format "`{text}` cannot be a lambda's parameter") "a lambda's parameter is a name, `_`, `()`, a bracketed tuple or a bracketed typed name, because it cannot fail to match. To take a constructor apart, bind a name and test it in a ladder row inside a function: `| o is Some x = x`" p.peek_span!
      | typed                                                                                              =
        params.push (bracketed_parameter p)
        ()
      | _                                                                                                  =
        name =
          | unit  =
            opened = p.peek_span!.0
            p.advance!
            p.advance!
            Ident text: (String.from "()") span: (opened, p.prev_span!.1)
          | tuple =
            opened = p.peek_span!.0
            pat    = pattern p
            | pat is Pattern.Tuple { .. } = Ident text: pat.rust_text! span: (opened, p.prev_span!.1)
            | _                           =
              break 'done Err $ ParseError.r#with Code.ExpectedName "expected a tuple pattern" (opened, p.prev_span!.1)
          | _     = p.ident "expected a lambda parameter name"
        ty =
          | p.check (&TokenKind.Colon) =
            p.advance!
            Some $ capture_type p "expected a type after `:`" TypeStop.Atom
          | _                          = None
        at = name.span
        params.push (Param name: name ty: ty span: at)
    (p.expect (&TokenKind.Arrow) "expected `->` after the lambda's parameters")?
    body = lambda_ladder $ parse_expr p 0
    span = (start, body.span!.1)
    Ok (Expr.Lambda params: params body: (Box.new body) is_move: is_move span: span)

bracketed_parameter : &mut Parser -> Result Param ParseError
bracketed_parameter p =
  opened = p.peek_span!.0
  p.advance!
  name = p.ident "expected a lambda parameter name"
  p.advance!
  ty = capture_type p "expected a type after `:`" TypeStop.Greedy
  (p.expect (&TokenKind.RParen) "expected `)` to close the typed parameter")?
  Ok (Param name: name ty: (Some ty) span: (opened, p.prev_span!.1))

pub(crate) bare_lambda_arrow : &[Token] -> Option usize
bare_lambda_arrow toks =
  depth : usize = 0
  at            = 0
  'done
    loop
      t = toks.get at
      | depth == 0 and t.kind == TokenKind.Arrow                                     =
        break 'done Some at
      | t.kind == TokenKind.LParen                                                   =
        depth += 1
      | t.kind == TokenKind.RParen and depth > 0                                     =
        depth -= 1
      | t.kind == TokenKind.Eof or depth == 0 and not (&t.kind is TokenKind.Ident _) =
        break 'done None
      | _                                                                            = ()
      at += 1

pub(crate) handler_head : &Parser -> bool
handler_head p =
  | &p.peek!.kind is TokenKind.Ident _ = (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.Arrow)
  | _                                  = false

pub(crate) handler : &mut Parser -> Result Expr ParseError
handler p =
  start = p.peek_span!.0
  name  = p.ident "expected the error's name after `else`"
  at    = name.span
  (p.expect (&TokenKind.Arrow) "expected `->` after the error's name")?
  body = parse_expr p 0
  span = (start, body.span!.1)
  Ok (Expr.Lambda
    params: vec (Param name: name ty: None span: at)
    body: Box.new body
    is_move: false
    span: span)

lambda_ladder : Expr -> Expr
lambda_ladder body =
  | body is Expr.Block { label = None, body = block, .. } and block.stmts.len! == 1 and block.stmts[0].leading.is_empty! and block.stmts[0].trailing.is_none! and block.stmts[0].expr is Expr.Case { .. } = block.stmts[0].expr.clone!
  | body is other                                                                                                                                                                                         = other
```

`macro_call` reads `name!` with its arguments, either Voltaic expressions after `\->` or a
verbatim body. A name with no `!` is read as a name; the five retired constructs are refused
only where nothing is applied to them, by juxtaposition or `$`, since `panic "boom"` and
`assert (a < b)` are
[doc 139 §7.1](<../../../docs/139 - Voltaic 4 Tokens.md#71-the-40-spelling-and-the-recognition-rule>)'s
macro calls, which the driver recognises. `method_call_syntax` refuses `x.f ()` written as a method call where Voltaic
writes `.f x`, and `MethodContext` maps the type variables of a class or instance to the Rust generic
names their members use.

```voltaic
pub(crate) macro_call : &mut Parser -> Result Expr ParseError
macro_call p =
  head = path_or_ident p
  | not p.check (&TokenKind.Bang) or p.peek!.ws_before =
    applied = crate.expr.starts_argument (&p.peek!.kind) or p.check (&TokenKind.Dollar)
    | &head is Expr.Ident name and not applied and retired_spelling name is Some retired = Err retired
    | _                                                                                  = Ok head
  | _                                                  =
    p.advance!
    name =
      | &head is Expr.Ident i           = i.text.clone!
      | &head is Expr.Path { text, .. } = text.clone!
      | &head is other                  = unreachable "a macro head is a name or a path, not {other | ?}"
    start = head.span!.0
    | &p.peek!.kind is TokenKind.MacroBody { open, code, indented } =
      body_span = p.peek_span!
      verbatim = Expr.MacroVerbatim
        name: name
        open: *open
        body: code.clone!
        indented: *indented
        body_span: body_span
        span: (start, body_span.1)
      p.advance!
      Ok verbatim
    | _                                                             =
      mut args = Vec.new!
      loop
        | not (p.check (&TokenKind.Backslash) and (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.Arrow)) =
          break
        p.advance!
        p.advance!
        args.push (parse_expr p 0)
      | (name == "matches" or name.ends_with "::matches") and args.len! > 1 and args.iter!.any guard_swallowed = Err $ ParseError.with_help Code.RetiredSpelling "`matches!` takes no `if` guard in its lambda form" "the lambda form reads a guard as part of the pattern's expression, so it cannot carry one: write the verbatim macro, `matches!(x, Pat if guard)`" (start, p.prev_span!.1)
      | _                                                                                                      = Ok (Expr.MacroCall name: name args: args span: (start, p.prev_span!.1))

pub(crate) method_call_syntax : &str -> Span -> ParseError
method_call_syntax name span =
  help = format "application is juxtaposition, so write `recv.{name} args` with no parentheses and no commas. Doc 87 §1.2: `x.f y` is `f(x, y)`, the receiver first — row 99 wave 3 inverted the `.` that plan 57 §1.1 had made field-access-only, and the parenthesised form is the one spelling it did not take"
  ParseError.with_help Code.MethodCallSyntax "method-call syntax is retired" help span

pub(crate) data MethodContext
  pub vars (Vec (String, String))

  pub(crate) reserved : Vec String
  reserved = (vars.iter!.map (pair -> pair.0.clone!)).collect!

pub(crate) MethodContext.for_class : &[Ident] -> Self
MethodContext.for_class params =
  vars = (params.iter!.map (param -> (param.text.clone!, rust_generic $ &param.text))).collect!
  MethodContext vars: vars

pub(crate) MethodContext.for_instance : &[&str] -> Self
MethodContext.for_instance names =
  vars = (names.iter!.map (found -> (found.to_string!, TypeApp.rust_name found))).collect!
  MethodContext vars: vars
```

`parallel` reads `par` before a comprehension
([doc 108](<../../../docs/108 - 110 - Safe Data Parallelism.md>)), and `over_update`
an `over` statement. `path_or_ident` reads a name or a path.

```voltaic
pub(crate) opens_a_section : &TokenKind -> bool
opens_a_section (TokenKind.Minus or TokenKind.Amp or TokenKind.Star or TokenKind.Bang) = false
opens_a_section _ = true

pub(crate) opens_an_over : &Parser -> bool
opens_an_over p =
  word_is_over =
    | &p.peek!.kind is TokenKind.Ident text = text == "over"
    | _                                     = false
  | not word_is_over = false
  | _                =
    opens   = (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.LParen)
    selects = (p.peek_at 2).is_some_and (t -> t.kind == TokenKind.Dot)
    opens and selects

pub(crate) opens_a_par : &Parser -> bool
opens_a_par p =
  word_is_par =
    | &p.peek!.kind is TokenKind.Ident text = text == "par"
    | _                                     = false
  word_is_par and (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.LBracket)

pub(crate) parallel : &mut Parser -> usize -> Result Expr ParseError
parallel p start =
  p.advance!
  at    = p.peek_span!
  found = bracketed p
  | found is Expr.Comprehension { element, qualifiers, container, .. } =
    | not qualifiers.iter!.any draws = Err $ ParseError.with_help Code.ParallelShape "`par` needs a comprehension with a generator" PAR_HELP at
    | _                              = Ok (Expr.Comprehension
      element: element
      qualifiers: qualifiers
      container: container
      parallel: true
      span: (start, p.prev_span!.1))
  | _                                                                  = Err $ ParseError.with_help Code.ParallelShape "`par` applies only to a list comprehension" PAR_HELP at

draws : &Qualifier -> bool
draws (Qualifier.Draw { .. }) = true
draws _ = false

PAR_HELP : &str = "`par` is read only directly before a list comprehension, as in `par [f x | x in xs]`: it runs the body on several threads and keeps the order of the sequential comprehension (#154). A function named `par` is still a function: apply it to a list with `$`, as in `par $ [1, 2]`"

pub(crate) optional_chaining : Span -> ParseError
optional_chaining span = ParseError.with_help Code.OptionalChaining "`?.` is retired" "write the `?` run its own lowering always was — `try` with `Some (&u.as_ref ()? .profile.as_ref ()? .name)` — and keep the `&`, because a field selector moves (plan 57 §11.4). `x? .name`, with a space, is `?` and then a field" span

pub(crate) over_update : &mut Parser -> usize -> Result Expr ParseError
over_update p start =
  p.advance!
  at_selector = p.peek_span!
  (p.expect (&TokenKind.LParen) "expected `(` to open the selector")?
  | (section p at_selector.0)? is Some selected =
    | selected is Expr.Section { section = Section.Field path, .. } =
      function = atom p
      place    = atom p
      Ok (Expr.Over
        selector: path
        function: Box.new function
        place: Box.new place
        span: (start, p.prev_span!.1))
    | _                                                             = Err $ ParseError.with_help Code.OverShape "expected a field selector after `over`" "`over` takes a parenthesised path of field names — `over (.addr.city) .to_uppercase u`. `(.cmp y)` is a method application, not a path" at_selector
  | _                                           = Err $ ParseError.with_help Code.OverShape "expected a field selector after `over`" "`over` takes a parenthesised path — `over (.addr.city) .to_uppercase u`" at_selector

pub(crate) path_or_ident : &mut Parser -> Result Expr ParseError
path_or_ident p = 'done
  first = p.ident "expected a name"
  | not p.check (&TokenKind.ColonColon) = Ok $ Expr.Ident first
  | _                                   =
    start         = first.span.0
    mut text      = first.text
    tight_through = first.span.1
    loop
      | not p.check (&TokenKind.ColonColon) =
        break
      separator = p.peek_span!
      | separator.0 > tight_through =
        break 'done Err $ ParseError.r#with Code.SpacedPathSeparator "`::` joins a path, so it takes no space before it — write `:` to annotate a type, or close up the `::` to name a path" separator

      | crate.expr.refused_turbofish p is Some refused =
        break 'done Err refused
      p.advance!
      next = member_name p "expected a name after `::`"
      text.push_str "::"
      text.push_str (&next.text)
      tight_through = next.span.1
    Ok (Expr.Path text: text span: (start, p.prev_span!.1))

pub(crate) pipeline_section : &str -> Span -> ParseError
pipeline_section name span =
  help = format "write `.{name}` — a method is a function awaiting its receiver, and it lowers to the closure this spelled. `(.{name})` still selects a *field* (plan 57 §1.3)"
  ParseError.with_help Code.PipelineSection "the `(|> name)` method reference is retired" help span

broadcast_section : BinaryOp -> Span -> ParseError
broadcast_section op at =
  spelled = op.voltaic_text!
  ParseError.with_help Code.BroadcastShape (format "`{spelled}` has no section") (format "a broadcast chooses its lowering from the types of both operands, and a section leaves one of them out. Write the lambda, as in `\\xs -> xs {spelled} 2`") at
```

`range_or_literal` reads a literal pattern or a range. The receiver functions find the
receiver among a signature's parameters and write it the way Rust does.

```voltaic
pub(crate) range_or_literal : &mut Parser -> String -> Span -> Pattern
range_or_literal p lo span = 'done
  inclusive =
    | &p.peek!.kind is TokenKind.DotDotEq = true
    | &p.peek!.kind is TokenKind.DotDot   = false
    | _                                   =
      break 'done Pattern.Literal text: lo span: span
  p.advance!
  hi  = token_text $ &p.peek!.kind
  end = p.peek_span!.1
  p.advance!
  Pattern.Range lo: lo hi: hi inclusive: inclusive span: (span.0, end)

pub(crate) is_receiver : &Param -> bool
is_receiver param =
  | param.ty.as_ref!.is_some_and (ty -> (receiver_text $ &ty.text).is_some!) = true
  | _                                                                        = param.ty.is_none! and param.name.text == "self"

pub(crate) receiver_name : &Param -> String
receiver_name param =
  | param.ty.as_ref! is Some ty =
    | (receiver_text $ &ty.text) is Some text = text
    | _                                       = "self".to_string!
  | _                           = "self".to_string!

pub(crate) receiver : &mut Signature -> ()
receiver sig =
  | sig.params.iter!.position is_receiver is Some at =
    text = receiver_name $ &sig.params[at]
    span = sig.params[at].span
    sig.params[at] = Param name: (Ident text: text span: span) ty: None span: span
    | at > 0 =
      n = sig.params.len!
      order : Vec usize = (0..n).collect!
      order.remove at
      order.insert 0 at
      it = order.into_iter!.enumerate!
      loop
        Some pair = it.next! else break
        rust_at = pair.0
        from    = pair.1
        name    = &mut sig.params[from].name.text
        | name.starts_with "__vlt_a" =
          *name = format "__vlt_a{rust_at}"
    ()
  | _                                                = ()

pub(crate) receiver_text : &str -> Option String
receiver_text ty =
  split =
    | ty.strip_prefix "&mut " is Some rest = ("&mut ", rest)
    | ty.strip_prefix '&' is Some rest     = ("&", rest)
    | ty.strip_prefix "mut " is Some rest  = ("mut ", rest)
    | _                                    = ("", ty)
  | split.1.trim! != "self" = None
  | _                       =
    prefix = split.0
    Some $ format "{prefix}self"
```

`record_literal` reads `Name { field = value, .. }`, and `section` reads an operator
section, `(+ 1)`, `(1 +)` or `(.field)`, with `_` as a placeholder. `try_await` reads `?`
and `.await`.

```voltaic
pub(crate) record_literal : &mut Parser -> Expr -> Result Expr ParseError
record_literal p head =
  start = head.span!.0
  (p.expect (&TokenKind.LBrace) "expected `{{` to open a record")?
  mut fields = Vec.new!
  base : Option (Box Expr) = None
  'done
    loop
      p.skip_layout!
      | p.check (&TokenKind.RBrace) =
        break

      | p.check (&TokenKind.DotDot) = p.r#errors.push (ParseError.with_help Code.ExpectedToken "functional update is spelled `...base`, not `..base`" "the spread entry reuses `...`: write `P {{ x = 1, ...p }}`, which emits Rust's `P {{ x: 1, ..p }}` (doc 03 §9.1)" p.peek_span!)

      | p.check (&TokenKind.DotDotDot) or p.check (&TokenKind.DotDot) =
        p.advance!
        spread = parse_expr p 0
        base   = Some $ Box.new spread
        p.skip_layout!
        | not p.check (&TokenKind.RBrace) =
          break 'done Err $ ParseError.with_help Code.ExpectedToken "a record's spread entry must be last" "`...base` supplies every field not written before it, so it closes the record: `Point {{ x = 99, ...p }}` (doc 03 §9.1)" p.peek_span!
        break
      fields.push (field_init p)
      p.skip_layout!
      | not p.check (&TokenKind.Comma) =
        break
      p.advance!
    p.skip_layout!
    (p.expect (&TokenKind.RBrace) "expected `}}` to close the record")?
    Ok (Expr.Record head: (Box.new head) fields: fields base: base span: (start, p.prev_span!.1))

opens_a_construction : &Parser -> bool
opens_a_construction p =
  | not p.check (&TokenKind.Shl) = false
  | _                            =
    at : usize    = 1
    depth : usize = 0
    'done
      loop
        Some token = p.peek_at at else break 'done false
        | &token.kind is TokenKind.Colon and depth == 0                                             =
          break 'done true
        | &token.kind is TokenKind.LParen or TokenKind.LBracket or TokenKind.LBrace                 =
          depth += 1
        | &token.kind is TokenKind.RParen or TokenKind.RBracket or TokenKind.RBrace and depth == 0  =
          break 'done false
        | &token.kind is TokenKind.RParen or TokenKind.RBracket or TokenKind.RBrace                 =
          depth -= 1
        | &token.kind is TokenKind.Newline or TokenKind.Indent or TokenKind.Dedent or TokenKind.Eof =
          break 'done false
        | _                                                                                         = ()
        at += 1

pub(crate) section : &mut Parser -> usize -> Result (Option Expr) ParseError
section p start =
  mark = p.position!
  names_a_field =
    | p.peek_at 1 is Some next =
      | next.kind is TokenKind.Ident _ = true
      | _                              = false
    | _                        = false
  'done
    | p.check (&TokenKind.Dot) and names_a_field                                                  =
      p.advance!
      path = vec $ p.ident "expected a field name after `.`"
      loop
        | not (p.check (&TokenKind.Dot) and (p.peek_at 1).is_some_and (next -> matches!(next.kind, TokenKind::Ident(_)))) =
          break
        p.advance!
        path.push (p.ident "expected a field name after `.`")
      | p.check (&TokenKind.RParen) =
        p.advance!
        Ok $ Some (Expr.Section section: (Section.Field path) span: (start, p.prev_span!.1))
      | _                           =
        p.rewind mark
        Ok None
    | crate.expr.at_pipe p and p.peek_at 2 is Some token and &token.kind is TokenKind.Ident named =
      end = token.span.1
      Err $ pipeline_section named (start, end)
    | _                                                                                           =
      | retired_composition p is Some retired = Err retired
      | _                                     =
        | placeholder_ahead p =
          p.advance!
          | binary_op p is Some leading_op =
            | leading_op.is_broadcast! = Err $ broadcast_section leading_op $ p.prev_span!
            | _                        =
              operand = parse_expr p 0
              (p.expect (&TokenKind.RParen) "expected `)` to close the placeholder section")?
              Ok $ Some (Expr.Section
                section: Section.Right op: leading_op operand: (Box.new operand)
                span: (start, p.prev_span!.1))
          | _                              =
            p.rewind mark
            Ok None
        | _                   =
          | opens_a_section (&p.peek!.kind) and not opens_a_construction p =
            | binary_op p is Some leading_op =
              | leading_op.is_broadcast! =
                break 'done Err $ broadcast_section leading_op $ p.prev_span!
              operand = parse_expr p 0
              (p.expect (&TokenKind.RParen) "expected `)` to close the section")?
              break 'done Ok $ Some (Expr.Section
                section: Section.Right op: leading_op operand: (Box.new operand)
                span: (start, p.prev_span!.1))
            p.rewind mark

          | atom p is Ok operand =
            | binary_op p is Some trailing_op and closes_trailing p =
              | trailing_op.is_broadcast! = Err $ broadcast_section trailing_op $ p.prev_span!
              | _                         =
                p.advance!
                Ok $ Some (Expr.Section
                  section: Section.Left op: trailing_op operand: (Box.new operand)
                  span: (start, p.prev_span!.1))
            | _                                                     =
              p.rewind mark
              Ok None
          | _                    =
            p.rewind mark
            Ok None

placeholder_ahead : &Parser -> bool
placeholder_ahead p =
  | &p.peek!.kind is TokenKind.Ident held and held == "_" = true
  | _                                                     = false

closes_trailing : &mut Parser -> bool
closes_trailing p =
  | p.check (&TokenKind.RParen)                                                         = true
  | placeholder_ahead p and (p.peek_at 1).is_some_and (t -> t.kind == TokenKind.RParen) =
    p.advance!
    true
  | _                                                                                   = false

pub(crate) try_await : &mut Parser -> Result (Option Expr) ParseError
try_await p =
  start = p.peek_span!.0
  | p.check (&TokenKind.DrawArrow) =
    p.advance!
    effect = Box.new $ parse_expr p 0
    Ok $ Some (Expr.Await pattern: None value: effect span: (start, p.prev_span!.1))
  | not reaches_a_draw_arrow p     = Ok None
  | _                              =
    pattern = pattern_alt p
    (p.expect (&TokenKind.DrawArrow) "expected `<-`")?
    value = Box.new $ parse_expr p 0
    Ok $ Some $ Expr.Await pattern: (Some pattern) value: value span: (start, p.prev_span!.1)
```

`ungrouped` drops redundant parentheses around a type. A function returning `()` no longer
has to end with a `()` line: a body whose last line is a statement is `()`
([doc 139 §5.1](<../../../docs/139 - Voltaic 4 Tokens.md#51-the-40-spelling-and-the-tail-rule>)),
so the check that asked for one, `VLT0113`, is retired.

```voltaic
pub(crate) ungrouped : &str -> String
ungrouped text =
  | (text.strip_prefix '(').and_then (t -> t.strip_suffix ')') is Some inner =
    chars : Vec char = inner.chars!.collect!
    depth : i32 = 0
    top_level_arrow = false
    top_level_comma = false
    i = 0
    n = chars.len!
    'done
      loop
        | not (i < n) =
          break

        | chars[i] == '-' and chars.get (i + 1) == Some (&'>') =
          top_level_arrow = top_level_arrow or depth == 0
          i += 2
          ()
        | _                                                    =
          | chars[i] is '(' or '[' or '<'  =
            depth += 1
          | chars[i] is ')' or ']' or '>'  =
            depth -= 1
          | chars[i] is ',' and depth == 0 =
            top_level_comma = true
          | _                              = ()

          | depth < 0 =
            break 'done ~text.to_string!
          i += 1
      | depth != 0 or not top_level_arrow or top_level_comma = text.to_string!
      | _                                                    = inner.to_string!
  | _                                                                        = text.to_string!

test "a function types grouping goes"
  assert_eq (ungrouped "(impl Fn(char) -> bool)") "impl Fn(char) -> bool"

test "a tuple a unit and a trait object keep theirs"
  assert_eq (ungrouped "(i32, u32)") "(i32, u32)"
  assert_eq (ungrouped "()") "()"
  assert_eq (ungrouped "(dyn Display)") "(dyn Display)"

test "a tuple holding a function type keeps its parentheses"
  assert_eq (ungrouped "(&str, fn(char) -> bool)") "(&str, fn(char) -> bool)"

test "two groups are not one"
  assert_eq (ungrouped "(a) -> (b)") "(a) -> (b)"

test "an unparenthesised type is untouched"
  assert_eq (ungrouped "Vec<Vec<u8>>") "Vec<Vec<u8>>"
  assert_eq (ungrouped "&'a str") "&'a str"

guard_swallowed : &Expr -> bool
guard_swallowed (Expr.Ident i) = i.text == "if"
guard_swallowed (Expr.Call { callee, args, .. }) = guard_swallowed callee.as_ref! or args.iter!.any guard_swallowed
guard_swallowed (Expr.Binary { lhs, .. }) = guard_swallowed $ lhs.as_ref!
guard_swallowed _ = false
```

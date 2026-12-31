# Expressions

`expr_text` prints an expression at a minimum binding power, adding parentheses only when
the expression binds looser than its context needs. It covers every `Expr` form. `.must!`
parses to the `.must` node, spanning its `!`, so the `!` is printed when the source wrote it.

```voltaic
import crate.format.{ArityScope, bang_call, bare_lambda, dotted, worded, worded_not}
import crate.stmt_text.{aligned_rows, block_text, case_text, code_text, condition_text, indent_text, ladder_arm, ladder_text}
import crate.type_text.{tree_text, type_words, written_type}

pub expr_text : &Expr -> u8 -> usize -> &str -> String
expr_text expr required indent source =
  | expr is Expr.Call { .. } and (receiver_first expr).is_some!                                                                          = receiver_first_text expr indent source
  | expr is Expr.Call { callee, args, .. } and required == 0 and takes_a_dollar callee args                                              = dollar_text callee (unparen $ &args[0]) indent source
  | expr is Expr.Call { callee, args, span, is_dollar = false } and required == 0 and folds_a_dollar callee args                         =
    last = args.len! - 1
    head = Expr.Call
      callee: callee.clone!
      args: args[0..last].to_vec!
      is_dollar: false
      span: *span
    gap =
      | unparen (&args[last]) is Expr.Block { label = None, .. } = "\n"
      | _                                                        = " "
    format "{(head_text (&head) indent source)} ${gap}{(expr_text (unparen $ &args[last]) 0 indent source)}"
  | expr is Expr.Call { .. }                                                                                                             = head_text expr indent source
  | expr is Expr.MethodRef { name, .. }                                                                                                  = format ".{name.text}"
  | expr is Expr.Dot { recv, name, args, .. }                                                                                            =
    head = receiver recv indent source
    printed : Vec String = (args.iter!.map (arg -> argument arg indent source)).collect!
    gap =
      | head.ends_with '?' = " "
      | _                  = ""
    | bang_call args         = format "{head}{gap}.{name.text}!"
    | no_real_arguments args = format "{head}{gap}.{name.text} ()"
    | _                      = format "{head}{gap}.{name.text} {(.join " " printed)}"
  | expr is Expr.Field { recv, name, .. } and implied_field recv                                                                         = name.text.clone!
  | expr is Expr.Field { recv, name, span }                                                                                              =
    head = receiver recv indent source
    gap =
      | head.ends_with '?' = " "
      | _                  = ""
    bang =
      | name.text == "must" and span.1 > 0 and source.get (span.1 - 1..span.1) == Some "!" = "!"
      | _                                                                                  = ""
    format "{head}{gap}.{name.text}{bang}"
  | expr is Expr.Index { recv, index, .. }                                                                                               = format "{(receiver recv indent source)}[{(expr_text index 0 indent source)}]"
  | expr is Expr.Over { selector, function, place, .. }                                                                                  =
    path : Vec String = (selector.iter!.map (i -> i.text.clone!)).collect!
    spelled           = path.join "."
    applied =
      | (method_parts $ unparen function).is_some! = format "({(head_text (unparen function) indent source)})"
      | _                                          = operand function u8.MAX indent source
    format "over (.{spelled}) {applied} {(operand place u8.MAX indent source)}"
  | expr is Expr.UserBinary { spelling, fixity, precedence, lhs, rhs, .. }                                                               =
    powers = (*fixity).powers (*precedence)
    format "{(operand lhs powers.0 indent source)} {spelling.text} {(operand rhs powers.1 indent source)}"
  | expr is Expr.Binary { op, lhs, rhs, .. } and op.is_range!                                                                            =
    power    = op.power!
    left     = operand lhs power indent source
    right    = operand rhs (power + 1) indent source
    spelling = op.voltaic_text!
    | left.ends_with '.' or right.starts_with '.' and not spelling.ends_with '=' = format "{left} {spelling} {right}"
    | _                                                                          = format "{left}{spelling}{right}"
  | expr is Expr.Binary { op, lhs, rhs, .. } and *op == BinaryOp.Else and rhs.as_ref! is Expr.Lambda { params, .. } and params.len! == 1 =
    | rhs.as_ref! is Expr.Lambda { params, body, .. } =
      power = op.power!
      format "{(operand lhs power indent source)} else {(params[0].name.text.clone!)} -> {(expr_text body 0 indent source)}"
    | _                                               = String.new!
  | expr is Expr.Binary { .. } and expr.comparison_chain!.is_some!                                                                       = chain_text expr indent source
  | expr is Expr.Binary { op, lhs, rhs, .. }                                                                                             =
    power   = op.power!
    spelled = operator_text (*op) lhs rhs
    | spelled == "or" = keep_tests lhs
    format "{(call_operand (*op) lhs power indent source)} {spelled} {(call_operand (*op) rhs (power + 1) indent source)}"
  | expr is Expr.Unary { op, operand = inner, span } and *op == UnaryOp.Not and worded_not (*span)                                       = format "not {(not_operand inner indent source)}"
  | expr is Expr.Unary { op, operand = inner, .. }                                                                                       =
    naked =
      | inner.as_ref! is Expr.Paren { inner = within, .. } = within
      | _                                                  = inner
    merges = (*op).rust_text! == "&" and (deref_text $ naked.as_ref!).starts_with "&"
    printed =
      | merges                                     = format "({(expr_text inner 0 indent source)})"
      | labelled_record $ naked.as_ref!            = expr_text naked 0 indent source
      | naked.as_ref! is Expr.Unary { .. }         = expr_text naked 0 indent source
      | naked.as_ref! is _ and reaches_right inner = expr_text inner 0 indent source
      | inner.as_ref! is Expr.Paren { .. }         = format "({(expr_text naked 0 indent source)})"
      | _                                          = operand inner u8.MAX indent source
    format "{(.rust_text op)}{printed}"
  | expr is Expr.Paren { inner, span }                                                                                                   =
    | can_drop_paren inner required and not ArityScope.kept (*span) and not contextual_name inner = expr_text inner required indent source
    | _                                                                                           = format "({(expr_text inner 0 indent source)})"
  | expr is Expr.Path { text, span }                                                                                                     = dotted text (*span)
  | expr is Expr.Lambda { params, body, is_move, span } and bare_lambda (*span)                                                          = bare_lambda_text params body (*is_move) indent source
  | expr is Expr.Lambda { params, body, is_move, .. }                                                                                    = lambda_text params body (*is_move) indent source
  | expr is Expr.MacroCall { name, args, .. }                                                                                            = macro_call_text name args indent source
  | expr is Expr.RustHatch { code, .. }                                                                                                  = rust_hatch_text code indent
  | expr is Expr.MacroVerbatim { name, open, body, indented, .. }                                                                        = macro_verbatim_text name (*open) body (*indented) indent
  | expr is Expr.Ascribe { inner, ty, .. }                                                                                               = format "{(operand inner 0 indent source)} : {(written_type ty source)}"
  | expr is Expr.Quantity { value, unit, .. }                                                                                            = format "{(expr_text value 0 indent source)} {unit.text}"
  | expr is Expr.Cast { inner, ty, .. }                                                                                                  = format "{(operand inner 24 indent source)} as {(type_words (&tree_text ty))}"
  | expr is Expr.Is { inner, pattern, .. }                                                                                               = format "{(operand inner 11 indent source)} is {(crate.pattern_text.pattern_text pattern)}"
  | expr is Expr.ModeAscribe { inner, mode, .. }                                                                                         = format "{(operand inner u8.MAX indent source)}@{mode.text}"
  | expr is Expr.StrLit { .. } or Expr.RawLit { .. } or Expr.Num { .. } or Expr.Char { .. } or Expr.StrInterp { .. }                     = literal_text expr source
  | expr is Expr.Tuple { items, .. }                                                                                                     =
    | items.len! == 1 = format "({(expr_text (&items[0]) 0 indent source)},)"
    | _               = format "({(comma_list items indent source)})"
  | expr is Expr.List { items, .. }                                                                                                      = format "[{(list_text items indent source)}]"
  | expr is Expr.BinaryBuild { fields, tail, .. }                                                                                        =
    parts : Vec String = (fields.iter!.map (f -> format "{(argument (&f.value) indent source)}:{f.width}{(f.order.suffix!)}")).collect!
    | tail is Some rest = parts.push (argument rest indent source)
    format "<<{(.join ", " parts)}>>"
  | expr is Expr.ArrayRepeat { value, count, .. }                                                                                        = format "[{(expr_text value (above_bitor!) indent source)}; {(expr_text count 0 indent source)}]"
  | expr is Expr.Record { head, fields, base, .. } and labelled_record expr                                                              = labelled_text head fields base.as_deref! indent source
  | expr is Expr.Record { head, fields, base, .. }                                                                                       = record_text head fields base.as_deref! indent source
  | expr is Expr.Comprehension { element, qualifiers, container, parallel = true, .. }                                                   = format "par {(comprehension_text element qualifiers (*container) indent source)}"
  | expr is Expr.Comprehension { element, qualifiers, container, .. }                                                                    = comprehension_text element qualifiers (*container) indent source
  | expr is Expr.Try { inner, .. }                                                                                                       =
    head = receiver inner indent source
    | head.ends_with '?' = format "({head})?"
    | _                  = format "{head}?"
  | expr is Expr.Unit { .. }                                                                                                             = String.from "()"
  | expr is Expr.Section { section, .. }                                                                                                 = section_text section indent source
  | expr is Expr.Bool { value, .. }                                                                                                      = value.to_string!
  | expr is Expr.SelfField { name, .. }                                                                                                  = format "self.{name.text}"
  | expr is Expr.SelfType { name, .. }                                                                                                   = format "Self::{name.text}"
  | expr is Expr.Ident ident                                                                                                             = ident.text.clone!
  | expr is Expr.Block { body, .. } and body.handler!.is_some!                                                                           = crate.stmt_text.handler_text body indent source
  | expr is Expr.Block { label, body, .. }                                                                                               =
    | label is Some name = format "'{name}\n{(block_text body (indent + 1) source)}"
    | label is None      = block_text body (indent + 1) source
  | expr is Expr.AsyncBlock { body, is_move, .. }                                                                                        =
    marker =
      | *is_move = "async move"
      | _        = "async"
    format "{marker}\n{(block_text body (indent + 1) source)}"
  | expr is Expr.UnsafeBlock { body, .. }                                                                                                = format "unsafe\n{(block_text body (indent + 1) source)}"
  | expr is Expr.TryBlock { body, .. }                                                                                                   = format "try\n{(block_text body (indent + 1) source)}"
  | expr is Expr.BindBlock { method, body, .. }                                                                                          = format "do .{method.text}\n{(block_text body (indent + 1) source)}"
  | expr is Expr.Do { body, .. }                                                                                                         = format "do\n{(block_text body (indent + 1) source)}"
  | expr is Expr.Case { scrutinee, arms, .. }                                                                                            = case_text scrutinee arms (indent + 1) source
  | expr is Expr.Ladder { rows, .. }                                                                                                     =
    pad  = indent_text $ indent + 1
    last = rows.len! - 1
    printed : Vec (String, Option String) = (rows.iter!.enumerate!.map (pair ->
      row = pair.1
      r#test =
        | &row.condition is Some condition = condition_text condition (indent + 1) source
        | &row.condition is None           = String.from "_"
      (format "{pad}| {r#test}", Some $ ladder_arm (&row.body) (pair.0 == last) (indent + 1) source))).collect!
    aligned_rows $ printed
  | expr is Expr.If { .. }                                                                                                               = ladder_text expr (indent + 1) source
  | expr is Expr.Binding _ or Expr.Item { .. } or Expr.Return { .. } or Expr.Draw { .. } or Expr.Await { .. } or Expr.Assign { .. }      = code_text expr indent source
  | expr is Expr.For { .. } or Expr.Loop { .. } or Expr.Break { .. } or Expr.Continue { .. }                                             = code_text expr indent source
```

The predicates here decide layout: `argument` prints an expression in argument position,
`stands_alone` whether it needs no parentheses there, `can_drop_paren` whether written
parentheses are redundant, and `opens_a_chain` whether it starts a method chain. A name
spelled like a contextual word (`Keyword::contextual`, #527) keeps its parentheses, since
`f (extern)` and `x = (continue)` would read as the construct without them.
`contextual_name` is that test.

```voltaic
pub(crate) argument : &Expr -> usize -> &str -> String
argument expr indent source =
  | expr is Expr.Paren { inner, .. } and is_unit inner                                    = String.from "(())"
  | expr is Expr.Paren { inner, .. } and stands_alone inner and not contextual_name inner = argument inner indent source
  | expr is Expr.Paren { inner, .. }                                                      = format "({(expr_text inner 0 indent source)})"
  | expr is _ and stands_alone expr                                                       = expr_text expr 0 indent source
  | _                                                                                     = format "({(expr_text expr 0 indent source)})"

pub(crate) is_unit : &Expr -> bool
is_unit (Expr.Unit { .. }) = true
is_unit (Expr.Paren { inner, .. }) = is_unit inner
is_unit _ = false

pub(crate) stands_alone : &Expr -> bool
stands_alone expr =
  | expr is Expr.RawLit { text, .. } and text == ".."                                                                                                                        = false
  | expr is Expr.Ident _ or Expr.Path { .. } or Expr.Num { .. } or Expr.Bool { .. } or Expr.Char { .. } or Expr.StrLit { .. } or Expr.StrInterp { .. } or Expr.RawLit { .. } = true
  | expr is Expr.Unit { .. } or Expr.Tuple { .. } or Expr.Section { .. }                                                                                                     = true
  | expr is Expr.Paren { .. }                                                                                                                                                = true
  | expr is Expr.Dot { recv, args, .. } and bang_call args and not (recv.as_ref! is Expr.Dot { .. })                                                                         = stands_alone recv
  | expr is Expr.Dot { .. }                                                                                                                                                  = false
  | expr is Expr.Field { .. } or Expr.Index { .. } or Expr.Try { .. }                                                                                                        = not opens_a_chain expr
  | expr is Expr.MethodRef { .. }                                                                                                                                            = true
  | expr is Expr.List { .. } or Expr.ArrayRepeat { .. }                                                                                                                      = false
  | _                                                                                                                                                                        = false

pub(crate) opens_a_chain : &Expr -> bool
opens_a_chain expr =
  | expr is Expr.Dot { .. }                                    = true
  | expr is Expr.Call { .. }                                   = (receiver_first expr).is_some!
  | expr is Expr.Field { recv, .. } or Expr.Index { recv, .. } = takes_a_postfix recv and opens_a_chain recv
  | expr is Expr.Try { inner, .. }                             = takes_a_postfix inner and opens_a_chain inner
  | expr is Expr.Paren { inner, .. }                           = can_drop_paren inner 0 and opens_a_chain inner
  | _                                                          = false

pub(crate) can_drop_paren : &Expr -> u8 -> bool
can_drop_paren inner required =
  | inner is Expr.Binary { op, .. } and *op == BinaryOp.Else = false
  | _                                                        = (power_of inner).is_some_and (>= required)

pub(crate) contextual_name : &Expr -> bool
contextual_name expr =
  | expr is Expr.Ident ident       = (voltaic_lexer.Keyword.contextual $ &ident.text).is_some!
  | expr is Expr.Path { text, .. } = (voltaic_lexer.Keyword.contextual text).is_some!
  | _                              = false
```

`comma_list`, `comprehension_text` and `list_text` print lists and comprehensions.
`dollar_text` prints `f $ x`, with a block after the `$` on the lines beneath it, and `head_text` and `function_text` the head of a call.

A labelled record laid out beneath its head runs its last field's value to the end of the
line, so a `,` after it would be read as part of that value. `elements_text` is the list
and the tuple: an element before the last that is such a record is bracketed
(`held_record`), and when that leaves more than one element on several lines, each element
takes a line of its own beneath the bracket, since a record's fields must sit deeper than
the line its head is on.

```voltaic
pub(crate) comma_list : &[Expr] -> usize -> &str -> String
comma_list items indent source = elements_text items 0 indent source

elements_text : &[Expr] -> u8 -> usize -> &str -> String
elements_text items first indent source =
  last = items.len!.saturating_sub 1
  plain : Vec String = (items.iter!.enumerate!.map (pair ->
    required =
      | pair.0 == 0 = first
      | _           = 0
    expr_text pair.1 required indent source)).collect!
  held : Vec bool = (items.iter!.enumerate!.map (pair -> pair.0 != last and held_record pair.1 indent source)).collect!
  wrapped         = (held.iter!.filter (h -> **h)).count!
  spread          = (plain.iter!.filter (text -> text.contains '\n')).count!
  | wrapped == 0                 = plain.join ", "
  | wrapped == 1 and spread == 1 =
    shown : Vec String = (plain.iter!.enumerate!.map (pair ->
      | held[pair.0] = format "({(expr_text (unparen $ &items[pair.0]) 0 indent source)})"
      | _            = pair.1.clone!)).collect!
    shown.join ", "
  | _                            =
    pad = indent_text $ indent + 1
    rows : Vec String = (items.iter!.enumerate!.map (pair ->
      required =
        | pair.0 == 0 = first
        | _           = 0
      | pair.0 != last and held_record pair.1 (indent + 1) source = format "({(expr_text (unparen pair.1) 0 (indent + 1) source)})"
      | _                                                         = expr_text pair.1 required (indent + 1) source)).collect!
    format "\n{pad}{(rows.join (&format ",\n{pad}"))}"

held_record : &Expr -> usize -> &str -> bool
held_record item indent source =
  inner = unparen item
  labelled_record inner and (expr_text inner 0 indent source).contains '\n'

pub(crate) comprehension_text : &Expr -> &[Qualifier] -> Container -> usize -> &str -> String
comprehension_text element qualifiers container indent source =
  printed : Vec String = (qualifiers.iter!.map (qualifier ->
    | qualifier is Qualifier.Draw { pattern, source = from } = format "{(crate.pattern_text.pattern_text pattern)} in {(expr_text from 0 indent source)}"
    | qualifier is Qualifier.Guard r#guard                   = expr_text r#guard 0 indent source)).collect!
  head =
    | element is Expr.Tuple { items, .. } and container is Container.Map and items.len! == 2 = format "{(expr_text (&items[0]) (above_bitor!) indent source)}: {(expr_text (&items[1]) (above_bitor!) indent source)}"
    | _                                                                                      = expr_text element (above_bitor!) indent source
  | container is Container.Seq = format "[{head} | {(.join ", " printed)}]"
  | _                          = format "{{{head} | {(.join ", " printed)}}}"

pub(crate) above_bitor : u8
above_bitor = BinaryOp.BitOr.power! + 1

pub(crate) list_text : &[Expr] -> usize -> &str -> String
list_text items indent source = elements_text items (above_bitor!) indent source

pub(crate) dollar_text : &Expr -> &Expr -> usize -> &str -> String
dollar_text callee arg indent source =
  left =
    | callee is Expr.Call { is_dollar = false, .. } and (method_parts callee).is_none! = head_text callee indent source
    | _                                                                                = (field_callee_text callee indent source).unwrap_or_else (-> (function_text callee 0 indent source).unwrap_or_else (-> expr_text callee 0 indent source))
  right = expr_text arg 0 indent source
  | arg is Expr.Block { label = None, .. } = format "{left} $\n{right}"
  | _                                      = format "{left} $ {right}"

pub(crate) head_text : &Expr -> usize -> &str -> String
head_text expr indent source =
  | expr is Expr.Call { callee, args, is_dollar = true, .. } and args.len! == 1 = dollar_text callee (&args[0]) indent source
  | expr is Expr.Call { callee, args, .. }                                      =
    out =
      | (method_parts $ unparen callee).is_some! = format "({(head_text (unparen callee) indent source)})"
      | _                                        = (field_callee_text callee indent source).unwrap_or_else (-> argument callee indent source)
    | bang_call args =
      out.push '!'
      out
    | _              =
      it = args.into_iter!
      loop
        Some arg = it.next! else break
        out.push ' '
        | ArityScope.label_of arg.span! is Some label =
          out.push_str (&label)
          out.push_str ": "
        out.push_str (&argument arg indent source)
      out
  | _                                                                           = expr_text expr 0 indent source

pub(crate) function_text : &Expr -> u8 -> usize -> &str -> Option String
function_text expr required indent source =
  bare    = unparen expr
  _       = method_parts bare
  printed = head_text bare indent source
  | can_drop_paren bare required = Some printed
  | _                            = Some $ format "({printed})"
```

`method_parts` and `receiver_first` recognise a method call, which prints receiver last
as `.f x`. `takes_a_dollar` and `folds_a_dollar` decide when the last argument goes after
`$`, using the callee's arity from the [`ArityScope`](format.vlt.md).

```voltaic
pub(crate) method_parts : &Expr -> Option (&Ident, &[Expr])
method_parts expr =
  | expr is Expr.Call { callee, args, .. } =
    | callee.as_ref! is Expr.MethodRef { name, .. } = Some (name, args.as_slice!)
    | _                                             = None
  | _                                      = None

pub(crate) receiver_first : &Expr -> Option (&Ident, &Expr, &[Expr])
receiver_first expr =
  parts = method_parts expr
  split = parts.1.split_last!?
  | parts.1.iter!.any is_hole or not leads_a_chain split.0 = None
  | _                                                      = Some (parts.0, split.0, split.1)

pub(crate) receiver_first_text : &Expr -> usize -> &str -> String
receiver_first_text expr indent source =
  | receiver_first expr is Some parts =
    head = receiver parts.1 indent source
    gap =
      | head.ends_with '?' = " "
      | _                  = ""
    name = &parts.0.text
    | no_real_arguments parts.2 = format "{head}{gap}.{name} ()"
    | _                         =
      printed : Vec String = (parts.2.iter!.map (arg -> argument arg indent source)).collect!
      format "{head}{gap}.{name} {(.join " " printed)}"
  | _                                 = head_text expr indent source

pub(crate) is_hole : &Expr -> bool
is_hole (Expr.Ident ident) = ident.text == "_"
is_hole _ = false

pub(crate) leads_a_chain : &Expr -> bool
leads_a_chain expr =
  | unparen expr is Expr.Num { .. } or Expr.Unit { .. } or Expr.RawLit { .. } or Expr.MethodRef { .. } = false
  | unparen expr is bare and is_hole bare                                                              = false
  | unparen expr is bare                                                                               = (power_of bare).is_some!

pub(crate) takes_a_dollar : &Expr -> &[Expr] -> bool
takes_a_dollar callee args =
  | args.len! != 1 or labelled args = false
  | _                               =
    named =
      | callee is Expr.Ident ident                         = ident.text != "_"
      | callee is Expr.Path { .. } or Expr.SelfType { .. } = true
      | callee is Expr.Paren { inner, .. }                 = field_read inner
      | _                                                  = false
    named and is_compound (unparen $ &args[0])

pub(crate) folds_a_dollar : &Expr -> &[Expr] -> bool
folds_a_dollar callee args =
  | callee is Expr.Ident ident =
    | (ArityScope.arity_of $ &ident.text) is Some arity =
      | args.len! < 2 or args.len! > arity or args.iter!.any is_hole or labelled args = false
      | args.len! == 2 and args[0] is Expr.Unit { .. }                                = false
      | _                                                                             = is_compound $ unparen $ &args[args.len! - 1]
    | _                                                 = false
  | _                          = false
```

The functions from `labelled` to `macro_call_text` print the forms that need care: argument
labels, field callees, lambdas with their parameters, literals as written in the source,
and macro calls.

```voltaic
pub(crate) labelled : &[Expr] -> bool
labelled args = args.iter!.any (arg -> (ArityScope.label_of $ arg.span!).is_some!)

pub(crate) is_compound : &Expr -> bool
is_compound (Expr.Call { args, .. } or Expr.Dot { args, .. }) = not args.iter!.any is_hole and not bang_call args
is_compound (Expr.Binary { .. }) = true
is_compound (Expr.UserBinary { .. } or Expr.Unary { .. }) = true
is_compound (Expr.MacroCall { args, .. }) = not args.is_empty!
is_compound (Expr.Lambda { body, .. }) = (power_of body).is_some!
is_compound _ = false

pub(crate) unparen : &Expr -> &Expr
unparen expr =
  | expr is Expr.Paren { inner, .. } = unparen inner
  | expr is other                    = other

pub(crate) field_callee_text : &Expr -> usize -> &str -> Option String
field_callee_text callee indent source =
  | callee is Expr.Paren { inner, .. } and field_read inner = Some $ format "({(expr_text inner 0 indent source)})"
  | _                                                       = None

pub(crate) field_read : &Expr -> bool
field_read (Expr.Field { .. }) = true
field_read (Expr.Paren { inner, .. }) = field_read inner
field_read _ = false

pub(crate) lambda_text : &[Param] -> &Expr -> bool -> usize -> &str -> String
lambda_text params body is_move indent source =
  out =
    | is_move = String.from "move \\"
    | _       = String.from "\\"
  first = true
  it = params.iter!
  loop
    Some param = it.next! else break
    | not first = out.push ' '
    first = false
    out.push_str (&param_text param)
  separator =
    | body is Expr.Block { label = None, .. } or Expr.Case { .. } = "->\n"
    | _                                                           = "-> "
  | not params.is_empty! = out.push ' '
  out.push_str separator
  out.push_str (&expr_text body 0 indent source)
  out

pub(crate) param_text : &Param -> String
param_text param =
  | &param.ty is Some ty =
    text  = tree_text ty
    shown = type_words $ &text
    | voltaic_parser.juxtaposed (&text) != text = format "{param.name.text} : ({shown})"
    | _                                         = format "{param.name.text} : {shown}"
  | &param.ty is None    = param.name.text.clone!

pub(crate) literal_text : &Expr -> &str -> String
literal_text expr source =
  span  = expr.span!
  start = span.0
  end   = span.1
  | start < end and end <= source.len! = source[start..end].to_string!
  | _                                  = stored expr

pub(crate) stored : &Expr -> String
stored (Expr.StrLit { value, .. }) = value.clone!
stored (Expr.RawLit { text, .. } or Expr.Num { text, .. }) = text.clone!
stored (Expr.Char { value, .. }) = format "'{(.escape_default value)}'"
stored _ = String.new!

pub(crate) macro_call_text : &str -> &[Expr] -> usize -> &str -> String
macro_call_text name args indent source =
  out = format "{name}!"
  it = args.iter!.enumerate!
  loop
    Some pair = it.next! else break
    arg  = pair.1
    more = pair.0 + 1 < args.len!
    hangs =
      | arg is Expr.Block { label = None, .. } = true
      | _                                      = false
    | hangs = out.push_str " \\->\n"
    | _     = out.push_str " \\-> "
    printed = expr_text arg 0 indent source
    | more and not hangs and open_on_the_right arg = out.push_str (&format "({printed})")
    | _                                            = out.push_str (&printed)
  out
```

`operand` prints one side of an operator. A labelled construction on one line stands bare
there (`bare_construction`): its fields end at any operator, `and` included, and brackets
written around it would reach the Rust. `power_of` gives an expression's binding power,
and `reaches_right` and `open_on_the_right` whether its right end would swallow what
follows, which is when it needs parentheses.

```voltaic
pub(crate) operand : &Expr -> u8 -> usize -> &str -> String
operand expr required indent source =
  | expr is Expr.Paren { .. }                  = expr_text expr required indent source
  | expr is _ and can_drop_paren expr required = expr_text expr required indent source
  | bare_construction expr indent source       = expr_text expr 0 indent source
  | _                                          = format "({(expr_text expr 0 indent source)})"

bare_construction : &Expr -> usize -> &str -> bool
bare_construction expr indent source = labelled_record expr and not (expr_text expr 0 indent source).contains '\n'

chain_text : &Expr -> usize -> &str -> String
chain_text expr indent source =
  | expr.comparison_chain! is Some (first, links) =
    power = BinaryOp.Lt.power!
    text  = operand first power indent source
    it = links.iter!
    loop
      Some link = it.next! else break
      text = format "{text} {(.voltaic_text link.0)} {(operand link.1 (power + 1) indent source)}"
    text
  | _                                             = String.new!

pub(crate) power_of : &Expr -> Option u8
power_of expr =
  | expr is Expr.Call { .. } and (receiver_first expr).is_some!                                                                                                                                                                                                = Some u8.MAX
  | expr is Expr.Binary { .. } and expr.comparison_chain!.is_some!                                                                                                                                                                                             = Some $ BinaryOp.And.power! + 1
  | expr is Expr.Binary { op, .. }                                                                                                                                                                                                                             = Some $ op.power!
  | expr is Expr.Cast { .. }                                                                                                                                                                                                                                   = Some 24
  | expr is Expr.Is { .. }                                                                                                                                                                                                                                     = Some 11
  | expr is Expr.UserBinary { fixity, precedence, .. }                                                                                                                                                                                                         =
    powers = (*fixity).powers (*precedence)
    Some powers.0
  | expr is Expr.Call { is_dollar = true, .. }                                                                                                                                                                                                                 = Some 0
  | expr is Expr.Call { .. }                                                                                                                                                                                                                                   = Some u8.MAX
  | expr is Expr.MacroCall { .. } or Expr.Unary { .. } and reaches_right expr                                                                                                                                                                                  = Some 0
  | expr is Expr.MacroCall { .. } or Expr.MacroVerbatim { .. } or Expr.RustHatch { .. }                                                                                                                                                                        = Some u8.MAX
  | expr is Expr.Field { .. } or Expr.Index { .. } or Expr.Unary { .. } or Expr.Try { .. } or Expr.MethodRef { .. } or Expr.ModeAscribe { .. }                                                                                                                 = Some u8.MAX
  | expr is Expr.Path { .. } or Expr.Ident _ or Expr.SelfField { .. } or Expr.SelfType { .. }                                                                                                                                                                  = Some u8.MAX
  | expr is Expr.RawLit { text, .. } and text == ".."                                                                                                                                                                                                          = None
  | expr is Expr.StrLit { .. } or Expr.StrInterp { .. } or Expr.RawLit { .. } or Expr.Num { .. } or Expr.Quantity { .. } or Expr.Bool { .. } or Expr.Char { .. }                                                                                               = Some u8.MAX
  | expr is Expr.Tuple { .. } or Expr.List { .. } or Expr.ArrayRepeat { .. } or Expr.BinaryBuild { .. } or Expr.Unit { .. }                                                                                                                                    = Some u8.MAX
  | expr is Expr.Paren { inner, .. }                                                                                                                                                                                                                           = ~power_of inner
  | expr is Expr.Record { .. } and labelled_record expr                                                                                                                                                                                                        = Some 0
  | expr is Expr.Record { .. } or Expr.Comprehension { .. } or Expr.Section { .. }                                                                                                                                                                             = Some u8.MAX
  | expr is Expr.Lambda { .. } or Expr.Ascribe { .. } or Expr.If { .. } or Expr.Block { .. } or Expr.Case { .. } or Expr.Ladder { .. } or Expr.AsyncBlock { .. } or Expr.UnsafeBlock { .. } or Expr.TryBlock { .. } or Expr.BindBlock { .. } or Expr.Do { .. } = None
  | expr is Expr.Dot { .. }                                                                                                                                                                                                                                    = Some u8.MAX
  | expr is Expr.Binding _ or Expr.Item { .. } or Expr.Return { .. } or Expr.Draw { .. } or Expr.Await { .. } or Expr.Assign { .. } or Expr.Over { .. }                                                                                                        = None
  | expr is Expr.For { .. } or Expr.Loop { .. } or Expr.Break { .. } or Expr.Continue { .. }                                                                                                                                                                   = None

pub(crate) reaches_right : &Expr -> bool
reaches_right expr =
  | expr is Expr.MacroCall { args, .. }        = not args.is_empty!
  | expr is Expr.Unary { operand = inner, .. } =
    | inner.as_ref! is Expr.Paren { inner = within, .. } =
      | within.as_ref! is Expr.Unary { .. } = reaches_right within
      | _                                   = false
    | inner.as_ref! is other                             = reaches_right other
  | _                                          = false

pub(crate) open_on_the_right : &Expr -> bool
open_on_the_right expr =
  | expr is Expr.Call { args, is_dollar = true, .. } and args.len! == 1                      = open_on_the_right $ &args[0]
  | expr is Expr.Lambda { body, .. }                                                         = open_on_the_right body
  | expr is Expr.Paren { inner, .. }                                                         = can_drop_paren inner 0 and open_on_the_right inner
  | expr is Expr.Call { callee, args, .. } and takes_a_dollar callee args                    = open_on_the_right $ unparen $ &args[0]
  | expr is Expr.Call { callee, args, is_dollar = false, .. } and folds_a_dollar callee args = open_on_the_right $ unparen $ &args[args.len! - 1]
  | _                                                                                        = reaches_right expr
```

The rest print a receiver, records, inline Rust, verbatim macro bodies and sections.
`bit_operand` keeps written parentheses around an operand that mixes a bitwise operator
with arithmetic or with a different bitwise operator, where dropping them would leave the
reader to recall Rust's precedence, and around a negation under a bitwise operator, `(not mask) & flags`, which is how [doc 139 §3.1](<../../../docs/139 - Voltaic 4 Tokens.md#31-the-40-spelling-and-the-grammar>) writes bitwise not.

```voltaic
pub(crate) deref_text : &Expr -> &'static str
deref_text (Expr.Unary { op, .. }) = (*op).rust_text!
deref_text _ = ""

pub(crate) receiver : &Expr -> usize -> &str -> String
receiver expr indent source =
  | takes_a_postfix expr = expr_text expr 0 indent source
  | _                    = format "({(expr_text expr 0 indent source)})"

pub(crate) no_real_arguments : &[Expr] -> bool
no_real_arguments args =
  | args.is_empty! = true
  | args.len! != 1 = false
  | _              =
    | &args[0] is Expr.Unit { .. } = true
    | _                            = false

pub(crate) takes_a_postfix : &Expr -> bool
takes_a_postfix expr =
  | labelled_record expr                                                                                                                                                                                                                                                                                                                                                                                                   = false
  | expr is Expr.Ident _ or Expr.ModeAscribe { .. } or Expr.Path { .. } or Expr.Num { .. } or Expr.Bool { .. } or Expr.Char { .. } or Expr.StrLit { .. } or Expr.StrInterp { .. } or Expr.RawLit { .. } or Expr.Unit { .. } or Expr.Tuple { .. } or Expr.List { .. } or Expr.ArrayRepeat { .. } or Expr.Record { .. } or Expr.Section { .. } or Expr.Comprehension { .. } or Expr.SelfField { .. } or Expr.SelfType { .. } = true
  | expr is Expr.Dot { args, .. } and not no_real_arguments args                                                                                                                                                                                                                                                                                                                                                           = false
  | expr is Expr.Field { .. } or Expr.Dot { .. } or Expr.Index { .. } or Expr.Try { .. }                                                                                                                                                                                                                                                                                                                                   = true
  | expr is Expr.MethodRef { .. }                                                                                                                                                                                                                                                                                                                                                                                          = true
  | expr is Expr.Paren { inner, .. }                                                                                                                                                                                                                                                                                                                                                                                       =
    | can_drop_paren inner 0 = takes_a_postfix inner
    | _                      = true
  | expr is Expr.Call { args, .. } and bang_call args                                                                                                                                                                                                                                                                                                                                                                      = true
  | expr is Expr.Call { .. }                                                                                                                                                                                                                                                                                                                                                                                               = (receiver_first expr).is_some_and (parts -> no_real_arguments parts.2)
  | _                                                                                                                                                                                                                                                                                                                                                                                                                      = false

pub(crate) record_text : &Expr -> &[FieldInit] -> Option (&Expr) -> usize -> &str -> String
record_text head fields base indent source =
  | fields.is_empty! and base.is_none! = format "{(receiver head indent source)} {{}}"
  | _                                  =
    pad = indent_text $ indent + 1
    printed : Vec String = (fields.iter!.map (field ->
      | &field.value is Some value and (crate.item_text.opens_a_block value or is_if value) = format "{pad}{field.name.text} =\n{(expr_text value 0 (indent + 1) source)},"
      | &field.value is Some value                                                          = format "{pad}{field.name.text} = {(expr_text value 0 (indent + 1) source)},"
      | &field.value is None                                                                = format "{pad}{field.name.text},")).collect!
    | base is Some spread = printed.push (format "{pad}...{(expr_text spread 0 (indent + 1) source)}")
    format "{(receiver head indent source)} {{\n{(.join "\n" printed)}\n{(indent_text indent)}}}"

pub(crate) rust_hatch_text : &str -> usize -> String
rust_hatch_text code indent =
  pad = indent_text $ indent + 1
  out = String.from "rust"
  it = code.lines!
  loop
    Some line = it.next! else break
    out.push '\n'
    | not line.trim!.is_empty! =
      out.push_str (&pad)
      out.push_str line
  out

pub(crate) macro_verbatim_text : &str -> char -> &str -> bool -> usize -> String
macro_verbatim_text name open body indented indent =
  | indented =
    pad = indent_text $ indent + 1
    out = format "{name}!"
    it = body.lines!
    loop
      Some line = it.next! else break
      out.push '\n'
      | not line.trim!.is_empty! =
        out.push_str (&pad)
        out.push_str line
    out
  | _        =
    close =
      | open is '(' = ')'
      | open is '[' = ']'
      | _           = '}'
    gap =
      | open == '{' = " "
      | _           = ""
    format "{name}!{gap}{open}{body}{close}"

pub(crate) section_text : &Section -> usize -> &str -> String
section_text section indent source =
  | section is Section.Right { op, operand } and opens_as_prefix op = format "(_ {(.voltaic_text (*op))} {(expr_text operand 0 indent source)})"
  | section is Section.Right { op, operand }                        = format "({(.voltaic_text (*op))} {(expr_text operand 0 indent source)})"
  | section is Section.Left { op, operand }                         = format "({(expr_text operand 0 indent source)} {(.voltaic_text (*op))})"
  | section is Section.Field path                                   =
    joined : Vec (&str) = (path.iter!.map (n -> n.text.as_str!)).collect!
    format "(.{(.join "." joined)})"

opens_as_prefix : &BinaryOp -> bool
opens_as_prefix op = *op == BinaryOp.Mul or *op == BinaryOp.Sub or *op == BinaryOp.BitAnd

is_if : &Expr -> bool
is_if (Expr.If { .. }) = true
is_if _ = false

is_bitwise : BinaryOp -> bool
is_bitwise op = op == BinaryOp.BitAnd or op == BinaryOp.BitOr or op == BinaryOp.BitXor or op == BinaryOp.Shl or op == BinaryOp.Shr

is_arithmetic : BinaryOp -> bool
is_arithmetic op = op == BinaryOp.Add or op == BinaryOp.Sub or op == BinaryOp.Mul or op == BinaryOp.Div or op == BinaryOp.Rem

mixes_bits : BinaryOp -> BinaryOp -> bool
mixes_bits outer inner =
  | is_bitwise outer    = is_arithmetic inner or is_bitwise inner and inner != outer
  | is_arithmetic outer = is_bitwise inner
  | _                   = false

pub(crate) bit_operand : BinaryOp -> &Expr -> u8 -> usize -> &str -> String
bit_operand outer expr required indent source =
  | keeps_bit_paren outer expr = format "({(expr_text (unparen expr) 0 indent source)})"
  | _                          = operand expr required indent source

keeps_bit_paren : BinaryOp -> &Expr -> bool
keeps_bit_paren outer expr =
  | expr is Expr.Paren { inner, .. } =
    | unparen inner is Expr.Binary { op = inner_op, .. }   = mixes_bits outer $ *inner_op
    | unparen inner is Expr.Unary { op = UnaryOp.Not, .. } = is_bitwise outer
    | _                                                    = false
  | _                                = false
```

The Voltaic 4 spellings print as they were written
([doc 138 §3.4](<../../../docs/138 - Voltaic 4 Plan of Plans.md#34-phase-2--the-additive-window>)),
each in its own canonical form. `operator_text` writes `and` and `or` where the source had
the words ([doc 139 §3](<../../../docs/139 - Voltaic 4 Tokens.md#3-506--and-or-not>)), and
`keep_tests` marks a bracketed pattern test at the right end of `or`'s left operand, whose
brackets cannot go: after `is`, an `or` continues the pattern, so `(x is A) or y` without
them is a different program. `call_operand` prints an operator's operand, keeping the
brackets written around a call or a macro call: the emitter writes the brackets it was
given, so dropping them would change the Rust (#705). `not_operand` is the operand of a `not`. `bare_lambda_text`
prints a lambda written without its backslash, a typed parameter bracketed
([§4](<../../../docs/139 - Voltaic 4 Tokens.md#41-the-40-spelling-the-admission-rule-and-the-ambiguity-table>)).

```voltaic
operator_text : BinaryOp -> &Expr -> &Expr -> String
operator_text op lhs rhs =
  from = lhs.span!.1
  to   = rhs.span!.0
  | op == BinaryOp.And and worded from to "and" = String.from "and"
  | op == BinaryOp.Or and worded from to "or"   = String.from "or"
  | _                                           = op.voltaic_text!.to_string!

keep_tests : &Expr -> ()
keep_tests expr =
  | expr is Expr.Paren { inner, span } and unparen inner is Expr.Is { .. } = ArityScope.keep $ *span
  | expr is Expr.Binary { rhs, .. }                                        = keep_tests rhs
  | expr is Expr.Unary { operand = inner, .. }                             = keep_tests inner
  | _                                                                      = ()

call_operand : BinaryOp -> &Expr -> u8 -> usize -> &str -> String
call_operand op expr required indent source =
  | expr is Expr.Paren { inner, .. } and unparen inner is Expr.Call { .. }      = format "({(expr_text inner 0 indent source)})"
  | expr is Expr.Paren { inner, .. } and unparen inner is Expr.MacroCall { .. } = format "({(expr_text inner 0 indent source)})"
  | _                                                                           = bit_operand op expr required indent source

not_operand : &Expr -> usize -> &str -> String
not_operand inner indent source =
  | inner is Expr.Unary { .. }                 = expr_text inner 0 indent source
  | inner is Expr.Paren { inner = within, .. } = format "({(expr_text within 0 indent source)})"
  | inner is _ and reaches_right inner         = expr_text inner 0 indent source
  | _                                          = operand inner u8.MAX indent source

bare_lambda_text : &[Param] -> &Expr -> bool -> usize -> &str -> String
bare_lambda_text params body is_move indent source =
  out =
    | is_move = String.from "move "
    | _       = String.new!
  printed : Vec String = (params.iter!.map bare_param_text).collect!
  | not printed.is_empty! =
    out.push_str (&printed.join " ")
    out.push ' '
  separator =
    | body is Expr.Block { label = None, .. } or Expr.Case { .. } = "->\n"
    | _                                                           = "-> "
  out.push_str separator
  out.push_str (&expr_text body 0 indent source)
  out

bare_param_text : &Param -> String
bare_param_text param =
  | &param.ty is Some ty = format "({param.name.text} : {(type_words $ &tree_text ty)})"
  | &param.ty is None    = param.name.text.clone!
```

A record built with labels, `Point x: 10 y: 20`, is
[#515](<../../../docs/141 - Names, Records and Declarations.md#25-the-migrator-rewrite>)'s
spelling, and `labelled_record` tells it from the braced one by the text after its head.
`labelled_text` prints it on one line when every value is one operand and the line fits in
a hundred columns, and otherwise one field per line beneath the head, the rule the
migrator's `record` rewrite follows. A value that opens a block of its own, a ladder, a
`case` or a block, starts on the line under its label, as it does under a binding's `=`. `label_operand` is that operand test, the set the
parser reads as one value. A labelled record is not one operand itself, so `power_of` gives
it the loosest power and it is bracketed as an argument or a receiver.

```voltaic
pub(crate) labelled_record : &Expr -> bool
labelled_record expr =
  | expr is Expr.Record { head, span, .. } =
    after = ArityScope.written (head.span!.1, span.1)
    not after.is_empty! and not after.trim_start!.starts_with '{'
  | _                                      = false

pub(crate) labelled_text : &Expr -> &[FieldInit] -> Option (&Expr) -> usize -> &str -> String
labelled_text head fields base indent source =
  name    = expr_text head 0 indent source
  mut one = name.clone!
  it = fields.iter!
  loop
    Some field = it.next! else break
    value =
      | &field.value is Some held = argument held indent source
      | &field.value is None      = field.name.text.clone!
    one.push_str (&format " {field.name.text}: {value}")
  | base is Some spread = one.push_str (&format " ...{(argument spread indent source)}")
  atoms = fields.iter!.all (field -> field.value.as_ref!.is_none_or label_operand) and base.is_none_or label_operand
  | not one.contains '\n' and (ArityScope.flat! or atoms and (indent_text indent).len! + one.len! <= 100) = one
  | _                                                                                                     =
    pad = indent_text $ indent + 1
    lines : Vec String = vec name
    each = fields.iter!
    loop
      Some field = each.next! else break
      value =
        | &field.value is Some held = expr_text held 0 (indent + 1) source
        | &field.value is None      = field.name.text.clone!
      separator =
        | field.value.as_ref!.is_some_and value_below = ":\n"
        | _                                           = ": "
      lines.push (format "{pad}{field.name.text}{separator}{value}")
    | base is Some spread = lines.push (format "{pad}...{(expr_text spread 0 (indent + 1) source)}")
    lines.join "\n"

value_below : &Expr -> bool
value_below held = held is Expr.Block { label = None, .. } or Expr.Ladder { .. } or Expr.If { .. } or Expr.Case { .. }

label_operand : &Expr -> bool
label_operand e =
  | e is Expr.Ident _ or Expr.Num { .. } or Expr.StrLit { .. } or Expr.StrInterp { .. } or Expr.Bool { .. } or Expr.Char { .. } or Expr.Path { .. } or Expr.Paren { .. } or Expr.Tuple { .. } or Expr.List { .. } or Expr.Unit { .. } or Expr.SelfField { .. } = true
  | e is Expr.Field { recv, .. } or Expr.Index { recv, .. }                                                                                                                                                                                                    = label_operand $ recv.as_ref!
  | e is Expr.Try { inner, .. }                                                                                                                                                                                                                                = label_operand $ inner.as_ref!
  | e is Expr.Dot { recv, args, .. } and bang_call args                                                                                                                                                                                                        = label_operand $ recv.as_ref!
  | e is Expr.Record { fields, base, .. } and labelled_record e                                                                                                                                                                                                = fields.iter!.all (field -> field.value.as_ref!.is_none_or label_operand) and base.as_deref!.is_none_or label_operand
  | _                                                                                                                                                                                                                                                          = false
```

`implied_field` is the receiver the parser put before a bare field read in a class block
under its type: an `it` whose text in the source is the field's name, so the read prints
as the bare name it was written as.

```voltaic
pub(crate) implied_field : &Expr -> bool
implied_field (Expr.Ident ident) = ArityScope.in_block! and ident.text == "it" and ArityScope.written ident.span != "it"
implied_field _ = false
```

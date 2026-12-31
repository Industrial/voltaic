# Statements and blocks

`stmt_text` prints one statement and `stmts_text` a block's statements. A run of bindings
on consecutive lines aligns its `=` signs, and trailing comments in a run align too:
`binding_run_head` finds where a binding's `=` falls and `column_targets` chooses the
column for each run.

```voltaic
import voltaic_ast.Span
import voltaic_lexer.{Trivia, TriviaKind, attribute_spelling}

import crate.expr_text.expr_text
import crate.format.{ArityScope, worded}
import crate.instance_text.{class_block_instance, continues_its_line, items_text}
import crate.item_text.{bare_block, broken_record, guard_arm, inline_body, item_text, opens_a_block}
import crate.pattern_text.{binding_pattern_text, pattern_text}
import crate.type_text.type_text

pub stmt_text : &Stmt -> usize -> &str -> String
stmt_text stmt indent source = stmts_text (std.slice.from_ref stmt) indent source

pub(crate) stmts_text : &[Stmt] -> usize -> &str -> String
stmts_text stmts indent source =
  lines : Vec (String, Option String) = (stmts.iter!.enumerate!.map (pair -> stmt_line stmts pair.0 pair.1 indent source)).collect!
  heads : Vec (Option usize) = ((stmts.iter!.zip (&lines)).map (row -> binding_run_head row.0 (&row.1.0) source)).collect!
  targets = column_targets $ heads
  start = (indent_text indent).len!
  padded : Vec (String, Option String) = Vec.new!
  i = 0
  loop
    | i >= lines.len!                      =
      break
    | heads[i].is_some! and targets[i] > 0 =
      Some stmt = stmts.get i else break
      Expr.Binding binding = &stmt.expr else break
      head = binding_head binding indent source
      gap  = " ".repeat (targets[i] - head.chars!.count!)
      cut  = lines[i].0.split_at (start + head.len!)
      padded.push (format "{cut.0}{gap}{cut.1}", lines[i].1.clone!)
      i = i.saturating_add 1
    | _                                    =
      | not absorbed stmts i source = padded.push lines[i].clone!
      i = i.saturating_add 1
  aligned_text $ padded

pub(crate) binding_run_head : &Stmt -> &str -> &str -> Option usize
binding_run_head stmt printed source =
  | &stmt.expr is Expr.Binding binding =
    | not stmt.leading.is_empty! or binding.r#otherwise.is_some! or printed.contains '\n'                           = None
    | &binding.value is Expr.Block { label = None, .. } or Expr.Ladder { .. } or Expr.If { .. } or Expr.Case { .. } = None
    | _                                                                                                             = Some $ (binding_head binding 0 source).chars!.count!
  | _                                  = None

pub(crate) column_targets : &[Option usize] -> Vec usize
column_targets heads =
  out : Vec usize = (heads.iter!.map (_h -> 0)).collect!
  at = 0
  loop
    | at >= heads.len!   =
      break
    | heads[at].is_none! =
      at = at.saturating_add 1
    | _                  =
      mut end = at
      loop
        | end < heads.len! and heads[end].is_some! =
          end = end.saturating_add 1
        | _                                        =
          break
      widths : Vec usize = (heads[at..end].iter!.map (h -> h.unwrap_or 0)).collect!
      widest             = widths.iter!.copied!.max!.unwrap_or 0
      narrowest          = widths.iter!.copied!.min!.unwrap_or 0
      | widest - narrowest <= 12 =
        mut j = at
        loop
          | j >= end =
            break
          | _        =
            out[j] = widest
            j = j.saturating_add 1
      at = end
  out
```

`stmt_parts` splits a statement into its text and trailing comment, `aligned_text` pads a
run so the comments line up, and `last_width` measures the last line of a text. A local
`data` is followed in the body by the members of its class blocks (#786), so `stmt_line`
prints it with them through `items_text`, as at module scope, and `absorbed` drops the
members' own lines (`owned_member`). A statement that opens with `*`, `-` or `&`, such as
`*e = lowered`, is read as an operator continuing the value above it when that value is a
labelled record laid out beneath its head, so a statement that ends in such a record
(`ends_in_record`) prints its records on one line before one (`opens_with_operator`,
`ArityScope::flatten`). A record closed by a bracket ends nothing, and stays laid out.

```voltaic
pub(crate) stmt_parts : &Stmt -> usize -> &str -> (String, Option String)
stmt_parts stmt indent source =
  | &stmt.expr is Expr.Item { item, .. } = (item_text item indent source, None)
  | _                                    =
    lines : Vec String = Vec.new!
    it = (&stmt.leading).into_iter!
    loop
      Some trivium = it.next! else break
      lines.push (trivia_text trivium indent)
    lines.push (format "{(indent_text indent)}{(code_text (&stmt.expr) indent source)}")
    (lines.join "\n", comment_text $ &stmt.trailing)

stmt_line : &[Stmt] -> usize -> &Stmt -> usize -> &str -> (String, Option String)
stmt_line stmts at stmt indent source =
  | &stmt.expr is Expr.Item { item, .. } and item.as_ref! is Item.Data _                                        =
    items = vec $ item.as_ref!.clone!
    rest = (stmts.iter!.skip (at + 1)).take_while (s -> owned_member (&s.expr) source)
    loop
      Some next = rest.next! else break
      | &next.expr is Expr.Item { item = member, .. } = items.push (member.as_ref!.clone!)
    whole = items_text items.as_slice! indent source
    bare  = items_text (std.slice.from_ref item.as_ref!) indent source
    tail  = (whole.strip_prefix bare.as_str!).unwrap_or ""
    (format "{(item_text item indent source)}{tail}", None)
  | ends_in_record (&stmt.expr) and (stmts.get (at + 1)).is_some_and (next -> opens_with_operator $ &next.expr) =
    was    = ArityScope.flatten true
    parts  = stmt_parts stmt indent source
    _reset = ArityScope.flatten was
    parts
  | _                                                                                                           = stmt_parts stmt indent source

ends_in_record : &Expr -> bool
ends_in_record e =
  | e is Expr.Record { fields, .. } = not fields.is_empty!
  | e is Expr.Binding b             = b.r#otherwise.is_none! and ends_in_record (&b.value)
  | e is Expr.Assign { value, .. }  = ends_in_record value
  | e is Expr.Binary { rhs, .. }    = ends_in_record rhs
  | _                               = false

opens_with_operator : &Expr -> bool
opens_with_operator e =
  | e is Expr.Unary { op, .. }                                                       = *op != UnaryOp.Not and *op != UnaryOp.Reify
  | e is Expr.Assign { target, .. }                                                  = opens_with_operator target
  | e is Expr.Binary { lhs, .. }                                                     = opens_with_operator lhs
  | e is Expr.Call { callee, .. }                                                    = opens_with_operator callee
  | e is Expr.Dot { recv, .. } or Expr.Field { recv, .. } or Expr.Index { recv, .. } = opens_with_operator recv
  | e is Expr.Try { inner, .. } or Expr.Cast { inner, .. }                           = opens_with_operator inner
  | _                                                                                = false

owned_member : &Expr -> &str -> bool
owned_member e source =
  | e is Expr.Item { item, .. } and item.as_ref! is Item.Fn f           = f.member
  | e is Expr.Item { item, .. } and item.as_ref! is Item.Instance block = class_block_instance block source
  | _                                                                   = false

absorbed : &[Stmt] -> usize -> &str -> bool
absorbed stmts at source = 'done
  | not (stmts.get at).is_some_and (s -> owned_member (&s.expr) source) =
    break 'done false
  back = at
  loop
    | back == 0 =
      break 'done false
    back -= 1
    Some before = stmts.get back else break 'done false
    | &before.expr is Expr.Item { item, .. } and item.as_ref! is Item.Data _ =
      break 'done true
    | not owned_member (&before.expr) source                                 =
      break 'done false

pub(crate) comment_text : &Option Trivia -> Option String
comment_text trailing = trailing.as_ref!.map (t -> (trivia_text t 0).trim_start!.to_string!)

pub(crate) aligned_text : &[(String, Option String)] -> String
aligned_text lines =
  widest = 0
  it = lines.into_iter!
  loop
    Some line = it.next! else break
    | line.1.is_some! =
      widest = (last_width $ &line.0).max widest
  parts : Vec String = (lines.iter!.map (line ->
    | &line.1 is Some comment =
      gap = " ".repeat (widest + 2 - last_width (&line.0))
      format "{line.0}{gap}{comment}"
    | &line.1 is None         = line.0.clone!)).collect!
  parts.join "\n"

pub(crate) last_width : &str -> usize
last_width text =
  last = (text.rsplit '\n').next!.unwrap_or ""
  last.chars!.count!
```

`binding_head` prints a binding's left side, `mut`, pattern and type, and `binding_text`
the whole binding with its value and `else` tail.

```voltaic
pub(crate) binding_head : &Binding -> usize -> &str -> String
binding_head binding indent source =
  prefix =
    | binding.is_mut = "mut "
    | _              = ""
  ty =
    | &binding.ty is Some ty = format " : {(type_text ty source)}"
    | &binding.ty is None    = String.new!
  shown = binding_pattern_text (&binding.pattern) indent
  pattern =
    | binding.r#otherwise.is_none! and bracketed_binder shown = format "({shown})"
    | _                                                       = shown
  format "{prefix}{pattern}{ty}"

pub(crate) binding_text : &Binding -> usize -> &str -> String
binding_text binding indent source =
  head = binding_head binding indent source
  separator =
    | &binding.value is Expr.Block { label = None, .. }                          = "=\n"
    | &binding.value is Expr.Ladder { .. } or Expr.If { .. } or Expr.Case { .. } = "=\n"
    | _                                                                          = "= "
  value = expr_text (&binding.value) 0 indent source
  fallback =
    | &binding.r#otherwise is Some block and block.stmts.len! == 1 = format " else {(inline_body block indent source)}"
    | &binding.r#otherwise is Some block                           = format " else\n{(block_text block (indent + 1) source)}"
    | &binding.r#otherwise is None                                 = String.new!
  format "{head} {separator}{value}{fallback}"

bracketed_binder : &str -> bool
bracketed_binder text =
  | text.starts_with '(' or text.starts_with '[' = false
  | _                                            =
    | text.find ' ' is Some at =
      rest = (text.split_at (at + 1)).1
      not rest.starts_with '{'
    | _                        = false
```

`block_text` prints an indented block, and `case_text` a `case` with its arms aligned.
`on_its_row` is whether a row's body can be printed on the row. A labelled block never
is: `| c = 'done` on the header would leave the rows after it unparseable, so its label
goes on its own line under the row (#778).

```voltaic
pub(crate) block_text : &Block -> usize -> &str -> String
block_text block indent source = stmts_text (&block.stmts) indent source

pub(crate) case_text : &Expr -> &[CaseArm] -> usize -> &str -> String
case_text scrutinee arms indent source =
  pad = indent_text indent
  last = arms.len! - 1
  rows : Vec (String, Option String) = Vec.new!
  it = arms.iter!.enumerate!
  loop
    Some pair = it.next! else break
    at  = pair.0
    arm = pair.1
    it1 = (&arm.leading).into_iter!
    loop
      Some trivium = it1.next! else break
      | trivium.kind != TriviaKind.BlankLines = rows.push (trivia_text trivium indent, None)
    wildcard =
      | &arm.pattern is Pattern.Wildcard _ = arm.r#guard.is_none! and at == last and at > 0
      | _                                  = false
    head =
      | wildcard = String.from "_"
      | _        =
        mut operands = vec (ConditionOperand.Pattern pattern: arm.pattern.clone! source: scrutinee.clone!)
        | &arm.r#guard is Some held = operands.extend (held.operands.iter!.cloned!)
        condition_text (&Condition operands: operands) indent source
    body =
      | &arm.body is Expr.Block { label = None, body, .. }                                                                            = format " =\n{(block_text body (indent + 1) source)}"
      | &arm.body is Expr.Block { label = Some _, .. }                                                                                = format " =\n{(indent_text (indent + 1))}{(code_text (&arm.body) (indent + 1) source)}"
      | at != last and crate.expr_text.labelled_record (&arm.body) and (code_text (&arm.body) indent source).contains '\n'            = format " =\n{(indent_text (indent + 1))}{(code_text (&arm.body) (indent + 1) source)}"
      | &arm.body is other and (continues_its_line source (other.span!.0) or on_its_row other (at == last and arm.trailing.is_some!)) = format " = {(code_text other indent source)}"
      | _                                                                                                                             = format " =\n{(indent_text (indent + 1))}{(code_text (&arm.body) (indent + 1) source)}"
    comment = (comment_text $ &arm.trailing).map_or String.new! (c -> format "  {c}")
    rows.push (format "{pad}| {head}", Some $ format "{body}{comment}")
  aligned_rows $ rows

pub(crate) on_its_row : &Expr -> bool -> bool
on_its_row expr commented_last =
  | expr is Expr.Do { .. } or Expr.BindBlock { .. } or Expr.TryBlock { .. } or Expr.AsyncBlock { .. } or Expr.UnsafeBlock { .. } = false
  | expr is Expr.Block { label = Some _, .. }                                                                                    = false
  | _                                                                                                                            = not commented_last and not expr.is_statement_form! and not opens_a_block expr

pub(crate) aligned_rows : &[(String, Option String)] -> String
aligned_rows rows =
  width = ((rows.iter!.filter (row -> row.1.is_some!)).map (row -> last_width $ &row.0)).max!.unwrap_or 0
  printed : Vec String = (rows.iter!.map (row ->
    | &row.1 is Some rest =
      gap = " ".repeat (width - last_width (&row.0))
      format "{row.0}{gap}{rest}"
    | &row.1 is None      = row.0.clone!)).collect!
  printed.join "\n"
```

`compound_text` prints `x = x + 1` as `x += 1` when the place is a plain place.
`handler_text` prints a handled block.

```voltaic
compound_op : &BinaryOp -> bool
compound_op (BinaryOp.Add or BinaryOp.Sub or BinaryOp.Mul or BinaryOp.Div or BinaryOp.Rem or BinaryOp.BitXor or BinaryOp.BitAnd or BinaryOp.BitOr or BinaryOp.Shl or BinaryOp.Shr) = true
compound_op _ = false

pure_place : &Expr -> bool
pure_place expr =
  | expr is Expr.Ident _ or Expr.SelfField { .. } = true
  | expr is Expr.Field { recv, .. }               = pure_place recv
  | expr is Expr.Index { recv, index, .. }        =
    | index.as_ref! is Expr.Ident _ or Expr.Num { .. } = pure_place recv
    | _                                                = false
  | _                                             = false

compound_text : &Expr -> &Expr -> usize -> &str -> Option String
compound_text target value indent source =
  | value is Expr.Binary { op, lhs, rhs, .. } =
    | not compound_op op or not pure_place target = None
    | _                                           =
      place   = expr_text target 0 indent source
      operand = expr_text rhs 0 indent source
      | expr_text lhs 0 indent source != place or operand.contains '\n' = None
      | _                                                               = Some $ format "{place} {op.voltaic_text!}= {operand}"
  | _                                         = None

pub(crate) handler_text : &Block -> usize -> &str -> String
handler_text body indent source =
  | body.handler! is Some bound =
    | body.stmts.split_first! is Some split =
      rest = stmts_text split.1 (indent + 1) source
      format "{(handler_word source split.0.span.0)} {(expr_text (&bound.value) 0 indent source)}\n{rest}"
    | _                                     = block_text body (indent + 1) source
  | _                           = block_text body (indent + 1) source

handler_word : &str -> usize -> &'static str
handler_word source at =
  before = (source.get (0..at)).unwrap_or ""
  begin  = (before.rfind '\n').map_or 0 (i -> i + 1)
  line   = (source.get (begin..source.len!)).unwrap_or ""
  | line.trim_start!.starts_with "do " = "do"
  | _                                  = "with"
```

`code_text` prints an expression in statement position, where loops, `for`, `return` and
assignments are written as statements. A `for` the parser folded from a cursor loop prints
as the cursor loop again, in the spelling it was written in: `.into_iter!` and `.next!` or
their 3.x `()`, and the cursor with or without `mut`
([doc 140 §4.4](<../../../docs/140 - 141 - What Is Implicit.md#44-the-migrator>)), read
off the source, since the folded node keeps neither call.

```voltaic
pub(crate) code_text : &Expr -> usize -> &str -> String
code_text expr indent source =
  inner = indent + 1
  | expr is Expr.Block { body, .. } and body.handler!.is_some!                                                   = handler_text body indent source
  | expr is Expr.Binding binding                                                                                 = binding_text binding indent source
  | expr is Expr.Item { item, .. }                                                                               = item_text item indent source
  | expr is Expr.Return { value = None, .. }                                                                     = String.from "return"
  | expr is Expr.Return { value = Some value, .. }                                                               = format "return {(expr_text value 0 indent source)}"
  | expr is Expr.Draw { name, value, .. }                                                                        = format "with {name.text} = {(expr_text value 0 indent source)}"
  | expr is Expr.Await { pattern, value, .. }                                                                    =
    | pattern is Some pattern = format "{(pattern_text pattern)} <- {(expr_text value 0 indent source)}"
    | pattern is None         = format "<- {(expr_text value 0 indent source)}"
  | expr is Expr.Assign { target, op = None, value, .. } and (compound_text target value indent source).is_some! = (compound_text target value indent source).unwrap_or_default!
  | expr is Expr.Assign { target, op, value, .. }                                                                =
    sigil = op.map_or (assign_sigil target value) (o -> o.voltaic_text!)
    gap =
      | value.as_ref! is Expr.If { .. } or Expr.Case { .. } = "\n"
      | _                                                   = " "
    format "{(expr_text target 0 indent source)} {sigil}={gap}{(expr_text value 0 indent source)}"
  | expr is Expr.If { .. }                                                                                       =
    rows = ladder_text expr indent source
    (rows.trim_start_matches ' ').to_string!
  | expr is Expr.Case { scrutinee, arms, .. }                                                                    =
    rows = case_text scrutinee arms indent source
    (rows.trim_start_matches ' ').to_string!
  | expr is Expr.For { binder, source = r#from, body, label, cursor = Some cursor, into_iter, span }             =
    after = ArityScope.written (r#from.span!.1, span.1)
    over =
      | *into_iter =
        at = cursor.span
        unit =
          | (after.trim_start_matches ')').starts_with ".into_iter!" = (at.0, at.0 + 1)
          | _                                                        = (at.0, at.0)
        stepped = Expr.Dot
          recv: r#from.clone!
          name: Ident text: "into_iter".to_string! span: at
          args: vec (Expr.Unit span: unit)
          span: at
        expr_text (&stepped) 0 indent source
      | _          = expr_text r#from 0 indent source
    bare = (ArityScope.written (span.0, span.1)).starts_with (&format "{cursor.text} ")
    step =
      | after.contains (&format "{cursor.text}.next!") = "!"
      | _                                              = " ()"
    binds =
      | bare = ""
      | _    = "mut "
    head = format "{binds}{cursor.text} = {over}\n{(indent_text indent)}{(label_text label)}loop\n{(indent_text inner)}Some {binder.text} = {cursor.text}.next{step} else break"
    | body.stmts.is_empty! = head
    | _                    = format "{head}\n{(block_text body inner source)}"
  | expr is Expr.For { binder, source = r#from, body, label, span, .. }                                          =
    named = Expr.For
      binder: binder.clone!
      source: r#from.clone!
      body: body.clone!
      label: label.clone!
      cursor: Some $ Ident text: "it".to_string! span: (*span)
      into_iter: true
      span: *span
    code_text (&named) indent source
  | expr is Expr.Loop { body, label, .. }                                                                        = format "{(label_text label)}loop\n{(block_text body inner source)}"
  | expr is Expr.Break { label, value, .. }                                                                      =
    out = String.from "break"
    | label is Some name = out.push_str (&format " '{name}")

    | value is Some value =
      out.push ' '
      out.push_str (&expr_text value 0 indent source)
    out
  | expr is Expr.Continue { label, .. }                                                                          =
    | label is Some name = format "continue '{name}"
    | label is None      = String.from "continue"
  | expr is value                                                                                                = expr_text value 0 indent source
```

`condition_text` prints a guard's operands, and `ladder_text` a guard ladder, its rows
aligned on `=`, with `ladder_rows` and `ladder_arm` for each row.

```voltaic
pub(crate) condition_text : &Condition -> usize -> &str -> String
condition_text condition indent source =
  required =
    | condition.operands.as_slice! is [ConditionOperand.Expr _] = 0
    | _                                                         = 10
  parts : Vec String = (condition.operands.iter!.map (operand ->
    | operand is ConditionOperand.Expr expr                          = expr_text expr required indent source
    | operand is ConditionOperand.Pattern { pattern, source = from } = format "{(expr_text from required indent source)} is {(pattern_text pattern)}")).collect!
  spans : Vec Span = (condition.operands.iter!.map operand_span).collect!
  out = String.new!
  it = parts.iter!.enumerate!
  loop
    Some pair = it.next! else break
    | pair.0 > 0 and joined_by_and spans[pair.0 - 1] spans[pair.0] = out.push_str " and "
    | pair.0 > 0                                                   = out.push_str " && "
    | _                                                            = ()
    out.push_str pair.1
  out

assign_sigil : &Expr -> &Expr -> &'static str
assign_sigil target value =
  gap = ArityScope.written (target.span!.1, value.span!.0)
  | gap.is_empty! or gap.trim_start!.starts_with ":=" = ":"
  | _                                                 = ""

joined_by_and : Span -> Span -> bool
joined_by_and left right = not (ArityScope.written (left.1, right.0)).contains '\n' and worded left.1 right.0 "and"

operand_span : &ConditionOperand -> Span
operand_span (ConditionOperand.Expr expr) = expr.span!
operand_span (ConditionOperand.Pattern { pattern, source }) = (source.span!.0, pattern.span!.1)

pub(crate) ladder_text : &Expr -> usize -> &str -> String
ladder_text expr indent source =
  mut rows : Vec (String, Option String) = Vec.new!
  ladder_rows expr indent source $ rows
  aligned_rows $ rows

pub(crate) ladder_rows : &Expr -> usize -> &str -> &mut Vec (String, Option String) -> ()
ladder_rows expr indent source rows =
  Expr.If {
    condition,
    then_block,
    r#otherwise,
    ..
  } = expr else unreachable "a ladder row is an `if`"
  pad = indent_text indent
  rows.push (format "{pad}| {(condition_text condition indent source)}", Some $ ladder_arm then_block r#otherwise.is_none! indent source)
  | r#otherwise is Some other =
    | chained_row other is Some next =
      it = (&other.stmts[0].leading).into_iter!
      loop
        Some trivium = it.next! else break
        | trivium.kind != TriviaKind.BlankLines = rows.push (trivia_text trivium indent, None)
      ladder_rows next indent source rows
      ()
    | _                              =
      rows.push (format "{pad}| _", Some $ ladder_arm other true indent source)
      ()
    ()
  | _                         = ()

pub(crate) ladder_arm : &Block -> bool -> usize -> &str -> String
ladder_arm body last indent source =
  | bare_block body is None and body.stmts.as_slice! is [only] and only.leading.is_empty! and on_its_row (&only.expr) (last and only.trailing.is_some!) and not (broken_record body last indent source) = format " = {(inline_body body indent source)}"
  | _                                                                                                                                                                                                   = guard_arm body last indent source

pub(crate) chained_row : &Block -> Option (&Expr)
chained_row block =
  | block.stmts.as_slice! is [only] and only.trailing.is_none! =
    | &only.expr is Expr.If { .. } = Some $ &only.expr
    | _                            = None
  | _                                                          = None
```

`indent_text` is the indentation for a depth, `label_text` a loop label, and `trivia_text`
one comment, attribute or blank line, with `attribute_line` writing an attribute in the
`@` spelling. The trivium holds the attribute's path in Rust's `::` spelling, so
`dotted_head` keeps the dotted path the source wrote, `@!voltaic.edition "4.0"`, as
`dotted` does for a path in code
([doc 141 §1.1](<../../../docs/141 - Names, Records and Declarations.md#11-the-40-spelling>)).

```voltaic
pub(crate) indent_text : usize -> String
indent_text indent = "  ".repeat indent

pub(crate) label_text : &Option String -> String
label_text label =
  | label is Some name = format "'{name} "
  | label is None      = String.new!

pub(crate) trivia_text : &Trivia -> usize -> String
trivia_text trivium indent =
  pad = indent_text indent
  | trivium.kind is TriviaKind.BlankLines                                                               = String.new!
  | trivium.kind is TriviaKind.LineComment and trivium.span.1 - trivium.span.0 == 2 + trivium.text.len! = format "{pad}--{trivium.text}"
  | trivium.kind is TriviaKind.LineComment                                                              = with_marker pad "--" $ &trivium.text
  | trivium.kind is TriviaKind.DocComment                                                               = with_marker pad "-- |" $ &trivium.text
  | trivium.kind is TriviaKind.InnerDocComment                                                          = with_marker pad "-- !" $ &trivium.text
  | trivium.kind is TriviaKind.FencedComment                                                            = format "{pad}{{- {trivium.text} -}}"
  | trivium.kind is TriviaKind.Attribute                                                                = attribute_line pad false (&trivium.text) trivium.span
  | trivium.kind is TriviaKind.InnerAttribute                                                           = attribute_line pad true (&trivium.text) trivium.span

pub(crate) attribute_line : &str -> bool -> &str -> Span -> String
attribute_line pad inner text span =
  bang =
    | inner = "!"
    | _     = ""
  marker  = format "@{bang}"
  written = ArityScope.written span
  body    = (written.strip_prefix (&marker)).unwrap_or ""
  | attribute_spelling text is Some spelled = format "{pad}@{bang}{(dotted_head (&spelled) body)}"
  | _                                       = format "{pad}#{bang}[{text}]"

dotted_head : &str -> &str -> String
dotted_head spelled body =
  end  = (spelled.find ([' ', '('])).unwrap_or spelled.len!
  head = spelled[0..end].replace "::" "."
  | head != spelled[0..end] and body.starts_with (&head) = format "{head}{(&spelled[end..spelled.len!])}"
  | _                                                    = spelled.to_string!

pub(crate) with_marker : &str -> &str -> &str -> String
with_marker pad marker text =
  | text.is_empty! = format "{pad}{marker}"
  | _              = format "{pad}{marker} {text}"
```

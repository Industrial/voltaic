# Statements and control flow

`emit_arm` writes one equation as a `match` arm, on one line when its body is one
expression. `ascribed_arm` and `ascribed_list` carry a type ascription into the pattern or
the literal, and `assert_call` writes an assertion macro.

```voltaic
import crate.binding.{annotated_binding, emit_bind, emit_where_locals, one_tail_expression}
import crate.expr.{at_line_start, chain, emit_expr, expr_list, receiver, sole_expression, unparen}
import crate.item.{emit_body, emit_item}
import crate.pattern.{arm_pattern_text, field_lets, pattern_text}
import crate.sink.{RUST_INDENT, emit_inline_comment, emit_trivia, nest, pad, pad_to}

pub(crate) emit_arm : &mut Sink<'_> -> &Clause -> &str -> usize -> bool -> ()
emit_arm out clause arm indent tail =
  | not clause.leading.is_empty! =
    out.unmark!
    emit_trivia out (&clause.leading) indent
    out.mark clause.span
  collapsed = .filter (_ -> clause.wheres.is_empty!) $ one_tail_expression clause tail
  | collapsed is Some stmt =
    out.mark stmt.span
    pad out indent
    out.push_str arm
    out.push_str " => "
    out.push_str (&emit_expr (unparen $ &stmt.expr) indent)
    out.push ','
    emit_inline_comment out stmt.trailing.as_ref!
    out.push '\n'
    ()
  | _                      =
    pad out indent
    out.push_str arm
    out.push_str " => {{\n"
    emit_where_locals out (&clause.wheres) (indent + RUST_INDENT)
    emit_body out (&clause.body) (indent + RUST_INDENT) tail false
    pad out indent
    out.push_str "}}\n"
    ()

pub(crate) ascribed_arm : &Pattern -> &str -> Option String
ascribed_arm pattern ty =
  binder = sole_binder pattern
  Some $ format "let {binder}: {ty} = {binder};"

pub(crate) sole_binder : &Pattern -> Option String
sole_binder pattern =
  | pattern.binders!.as_slice! is [one] = Some $ one.clone!
  | _                                   = None

pub(crate) ascribed_list : &Expr -> &TypeExpr -> usize -> Option String
ascribed_list inner ty indent =
  | unparen inner is Expr.Comprehension { element, qualifiers, container, .. } and *container != Container.Seq = Some $ emit_comprehension_into element qualifiers ".collect()" indent
  | _                                                                                                          =
    | unparen inner is Expr.List { items, .. } =
      head   = ((ty.text.split '<').next!.unwrap_or (&ty.text)).trim!
      listed = expr_list items indent
      Some $ format "{head}::from([{listed}])"
    | _                                        = None

pub(crate) assert_call : &Expr -> usize -> String
assert_call e indent = 'done
  | unparen e is Expr.Binary { op, lhs, rhs, .. } =
    chosen =
      | op is BinaryOp.Eq = Some "assert_eq"
      | op is BinaryOp.Ne = Some "assert_ne"
      | _                 = None
    | chosen is Some named =
      left  = emit_expr (unparen lhs) indent
      right = emit_expr (unparen rhs) indent
      break 'done ~format "{named}!({left}, {right})"
  inner = emit_expr (unparen e) indent
  format "assert!({inner})"
```

`emit_ladder` writes a guard ladder as an `if` chain, and `emit_case` a `case` as a
`match`, binding the values its arms share first. `arm_body` writes an arm's value, and an
arm whose block holds only an `if … else` keeps that `if` on several lines however short
it is, because rustfmt expands it there (#790).

```voltaic
pub(crate) emit_ladder : &[Guard] -> usize -> String
emit_ladder rows indent =
  | two_armed rows indent is Some one_line = one_line
  | _                                      =
    arm_pad   = " ".repeat (indent + RUST_INDENT)
    close_pad = " ".repeat indent
    out       = String.new!
    it = rows.iter!.enumerate!
    loop
      Some pair = it.next! else break
      i   = pair.0
      row = pair.1
      | (&row.condition, i) is (Some cond, 0) = out.push_str (&format "if {(emit_condition cond indent)} {{\n")
      | (&row.condition, i) is (Some cond, _) = out.push_str (&format "{close_pad}}} else if {(emit_condition cond indent)} {{\n")
      | (&row.condition, i) is (None, 0)      = out.push_str "if true {{\n"
      | (&row.condition, i) is (None, _)      = out.push_str (&format "{close_pad}}} else {{\n")
      out.push_str (&arm_pad)
      arm_text = (sole_expression row (indent + RUST_INDENT)).unwrap_or_else (-> "()".to_string!)
      out.push_str (&arm_text)
      out.push '\n'
    out.push_str (&close_pad)
    out.push '}'
    out

pub(crate) emit_case : &Expr -> &[CaseArm] -> usize -> String
emit_case scrutinee arms indent =
  arm_pad   = " ".repeat (indent + RUST_INDENT)
  close_pad = " ".repeat indent
  head      = emit_expr (unparen scrutinee) indent
  out       = format "match {head} {{\n"
  it = arms.into_iter!
  loop
    Some arm = it.next! else break
    | not arm.leading.is_empty! =
      mut inner = Sink.new ""
      emit_trivia (&mut inner) (&arm.leading) (indent + RUST_INDENT)
      finished = inner.finish ""
      out.push_str (&finished.0)
    out.push_str (&arm_pad)
    lets = field_lets $ &arm.pattern
    out.push_str (&arm_pattern_text (&arm.pattern) (indent + RUST_INDENT) 5)
    | &arm.r#guard is Some row and not lets.is_empty! =
      tested = emit_condition row $ indent + RUST_INDENT
      out.push_str " if {{ "
      each = lets.iter!
      loop
        Some line = each.next! else break
        | names_a_word (&tested) line =
          out.push_str line
          out.push ' '
      out.push_str (&tested)
      out.push_str " }}"
    | &arm.r#guard is Some row                        =
      out.push_str " if "
      out.push_str (&emit_condition row (indent + RUST_INDENT))
    | _                                               = ()
    out.push_str " => "
    | not lets.is_empty! =
      out.push_str (&arm_after_lets (&lets) arm indent)
      out.push '\n'
      ()
    | _                  =
      body =
        | &arm.body is Expr.Block { label = None, body = block, .. } and block.stmts.first!.is_some_and (stmt -> stmt.leading.is_empty! and stmt.trailing.is_none!) = block.sole_expression!.unwrap_or (&arm.body)
        | &arm.body is other                                                                                                                                        = other
      ascribed = arm.ty.as_ref!.and_then (ty -> ascribed_arm (&arm.pattern) $ &ty.text)
      | ascribed is Some binding =
        inner_pad = " ".repeat (indent + RUST_INDENT + RUST_INDENT)
        out.push_str "{{\n"
        out.push_str (&inner_pad)
        out.push_str (&binding)
        out.push '\n'
        out.push_str (&inner_pad)
        out.push_str (&emit_expr (unparen body) (indent + RUST_INDENT + RUST_INDENT))
        out.push '\n'
        out.push_str (&arm_pad)
        out.push '}'
      | ascribed is None         = out.push_str (&arm_body body (indent + RUST_INDENT))
      is_block =
        | body is Expr.Block { .. } = true
        | _                         = false
      wrapped = not is_block and arm.ty.is_none! and overlong out (indent + RUST_INDENT + RUST_INDENT)
      | wrapped                                          =
        text      = out.split_off ((out.rfind " => ").map_or out.len! (at -> at + 4))
        inner_pad = " ".repeat (indent + RUST_INDENT + RUST_INDENT)
        out.push_str (&format "{{\n{inner_pad}{(text.trim_start!)}\n{arm_pad}}}")
      | not is_block and not wrapped and arm.ty.is_none! = out.push ','

      | &arm.trailing is Some t and t.kind == voltaic_ast.TriviaKind.LineComment =
        out.push_str " //"
        | not t.text.is_empty! =
          out.push ' '
          out.push_str (&t.text)
      out.push '\n'
  out.push_str (&close_pad)
  out.push '}'
  out

arm_body : &Expr -> usize -> String
arm_body body indent =
  | body is Expr.Block { label = None, body = block, .. } and block.stmts.as_slice! is [only] and only.leading.is_empty! and only.trailing.is_none! and &only.expr is Expr.If { condition, then_block, r#otherwise = Some other, .. } =
    inner = Sink.nested ""
    inner.mark only.span
    emit_if (&mut inner) condition then_block (Some other) (indent + RUST_INDENT) true false
    finished = inner.finish ""
    out      = "{{\n".to_string!
    out.push_str (&finished.0)
    pad_to out indent
    out.push '}'
    out
  | _                                                                                                                                                                                                                                 = emit_expr (unparen body) indent

names_a_word : &str -> &str -> bool
names_a_word text line =
  name = ((line.trim_start_matches "let ").split ' ').next!.unwrap_or ""
  (text.split not_a_word_char).any (word -> word == name)

pub(crate) not_a_word_char : char -> bool
not_a_word_char c = not (c.is_alphanumeric! or c == '_')

arm_after_lets : &[String] -> &CaseArm -> usize -> String
arm_after_lets lets arm indent =
  inner_pad = " ".repeat (indent + RUST_INDENT + RUST_INDENT)
  inner     = Sink.nested ""
  | &arm.body is Expr.Block { label = None, body = block, .. } = emit_stmts (&mut inner) (&block.stmts) (indent + RUST_INDENT + RUST_INDENT) true
  | &arm.body is other                                         =
    inner.push_str (&inner_pad)
    inner.push_str (&emit_expr (unparen other) (indent + RUST_INDENT + RUST_INDENT))
    inner.push '\n'
  finished             = inner.finish ""
  prelude : Vec String = (lets.iter!.filter (line -> names_a_word (&finished.0) line)).cloned!.collect!
  | arm.ty.as_ref!.and_then (ty -> ascribed_arm (&arm.pattern) $ &ty.text) is Some binding = prelude.push binding
  out = String.from "{{\n"
  it = prelude.iter!
  loop
    Some line = it.next! else break
    out.push_str (&inner_pad)
    out.push_str line
    out.push '\n'
  out.push_str (&finished.0)
  pad_to out (indent + RUST_INDENT)
  out.push '}'
  out

overlong : &str -> usize -> bool
overlong text inner =
  last = (text.rsplit '\n').next!.unwrap_or text
  | last.find " => " is Some at =
    body = last.len! - at - 4
    last.len! + 1 > MAX_WIDTH and inner + body <= MAX_WIDTH
  | _                           = false

pub(crate) const MAX_WIDTH : usize = 100
```

`catch_fallback` writes a `catch` fallback. `emit_comprehension` writes a list
comprehension as nested loops that push into a collection, and `emit_parallel` a `par`
comprehension ([doc 108](<../../../docs/108 - 110 - Safe Data Parallelism.md>)).

```voltaic
pub(crate) catch_fallback : &Expr -> &Expr -> usize -> String
catch_fallback subject fallback indent =
  arm_pad   = " ".repeat (indent + RUST_INDENT)
  close_pad = " ".repeat indent
  parts =
    | unparen fallback is Expr.Lambda { params, body, .. } and params.len! == 1 = (voltaic_ast.rust_word $ &params[0].name.text, emit_expr (unparen body) (indent + RUST_INDENT))
    | unparen fallback is other                                                 = ("_".to_string!, emit_expr other (indent + RUST_INDENT))
  binding   = parts.0
  value     = parts.1
  scrutinee = emit_expr (unparen subject) indent
  format "match {scrutinee} {{\n{arm_pad}Ok(__vlt_v) => __vlt_v,\n{arm_pad}Err({binding}) => {value},\n{close_pad}}}"

pub(crate) emit_comprehension : &Expr -> &[Qualifier] -> Container -> usize -> String
emit_comprehension element qualifiers container indent =
  collected =
    | container is Container.Set = ".collect::<std::collections::BTreeSet<_>>()"
    | container is Container.Map = ".collect::<std::collections::BTreeMap<_, _>>()"
    | _                          = ".collect()"
  emit_comprehension_into element qualifiers collected indent

pub(crate) emit_comprehension_into : &Expr -> &[Qualifier] -> &str -> usize -> String
emit_comprehension_into element qualifiers collected indent =
  spelled : Vec (String, &Expr) = (qualifiers.iter!.filter_map (q ->
    | q is Qualifier.Draw { pattern, source } = Some (pattern_text pattern, source)
    | q is Qualifier.Guard _                  = None)).collect!
  draws : Vec (&str, &Expr) = (spelled.iter!.map (d -> (d.0.as_str!, d.1))).collect!
  guards : Vec String = (qualifiers.iter!.filter_map (q ->
    | q is Qualifier.Guard e     = Some $ emit_expr (unparen e) indent
    | q is Qualifier.Draw { .. } = None)).collect!
  | draws.is_empty! =
    only = emit_expr (unparen element) indent
    format "[{only}]"
  | draws.len! > 2  = comprehension_loops draws guards element collected indent
  | _               =
    item         = emit_expr (unparen element) indent
    built        = nest draws guards (&item) indent false
    mut segments = built.1
    segments.push collected.to_string!
    chain (&built.0) (&segments) indent

comprehension_loops : &[(&str, &Expr)] -> &[String] -> &Expr -> &str -> usize -> String
comprehension_loops draws guards element collected indent =
  body  = indent + RUST_INDENT
  out   = String.from "{{\n"
  depth = body
  pad_to out depth
  out.push_str "let mut __vlt_out = Vec::new();\n"
  it = draws.iter!
  loop
    Some draw = it.next! else break
    name   = voltaic_ast.rust_word draw.0
    source = emit_expr (unparen draw.1) depth
    held =
      | source.contains '{' = format "({source})"
      | _                   = source
    pad_to out depth
    out.push_str (&format "for {name} in {held} {{\n")
    depth += RUST_INDENT

  | not guards.is_empty! =
    joined = guards.join " && "
    pad_to out depth
    out.push_str (&format "if {joined} {{\n")
    depth += RUST_INDENT

  item = emit_expr (unparen element) depth
  pad_to out depth
  out.push_str (&format "__vlt_out.push({item});\n")
  loop
    | not (depth > body) =
      break
    depth -= RUST_INDENT
    pad_to out depth
    out.push_str "}}\n"
  pad_to out body
  out.push_str (&format "__vlt_out.into_iter(){collected}\n")
  pad_to out indent
  out.push '}'
  out

pub(crate) emit_parallel : &Expr -> &[Qualifier] -> usize -> String
emit_parallel element qualifiers indent =
  | qualifiers.iter!.position drawn is Some at =
    | &qualifiers[at] is Qualifier.Draw { pattern, source } =
      mut local = qualifiers.to_vec!
      local[at] = Qualifier.Draw {
        pattern = pattern.clone!,
        source = Expr.Ident (Ident {
          text = "__vlt_part".to_string!,
          span = source.span!,
        }),
      }
      inner = indent + RUST_INDENT
      items = chain (&receiver source inner) (&[".into_iter()".to_string!, ".collect()".to_string!]) inner
      work = emit_comprehension_into element local.as_slice! ".collect()" $ indent + RUST_INDENT * 4
      rows : Vec (usize, String) = vec (1, format "let __vlt_items: Vec<_> = {items};") (1, "let __vlt_threads = std::thread::available_parallelism().map_or(1, usize::from);".to_string!) (1, "let __vlt_size = __vlt_items.len().div_ceil(__vlt_threads).max(1);".to_string!) (1, "let mut __vlt_rest = __vlt_items.into_iter();".to_string!) (1, "std::thread::scope(|__vlt_scope| {{".to_string!) (2, "let mut __vlt_workers = Vec::new();".to_string!) (2, "loop {{".to_string!) (3, "let __vlt_part: Vec<_> = __vlt_rest.by_ref().take(__vlt_size).collect();".to_string!) (3, "if __vlt_part.is_empty() {{".to_string!) (4, "break;".to_string!) (3, "}}".to_string!) (3, "__vlt_workers.push(__vlt_scope.spawn(|| {{".to_string!) (4, format "let __vlt_done: Vec<_> = {work};") (4, "__vlt_done".to_string!) (3, "}}));".to_string!) (2, "}}".to_string!) (2, "__vlt_workers".to_string!) (3, ".into_iter()".to_string!) (3, ".flat_map(|__vlt_worker| match __vlt_worker.join() {{".to_string!) (4, "Ok(__vlt_done) => __vlt_done,".to_string!) (4, "Err(__vlt_panic) => std::panic::resume_unwind(__vlt_panic),".to_string!) (3, "}})".to_string!) (3, ".collect()".to_string!) (1, "}})".to_string!)
      out = String.from "{{"
      it = rows.iter!
      loop
        Some row = it.next! else break
        out.push '\n'
        pad_to out (indent + RUST_INDENT * row.0)
        out.push_str (&row.1)
      out.push '\n'
      pad_to out indent
      out.push '}'
      out
    | _                                                     = emit_comprehension element qualifiers Container.Seq indent
  | _                                          = emit_comprehension element qualifiers Container.Seq indent

drawn : &Qualifier -> bool
drawn (Qualifier.Draw { .. }) = true
drawn _ = false
```

`condition_head` writes an `if` or `while` head, a pattern test becoming `let`, and
`emit_condition` a guard's operands joined by `&&`.

```voltaic
pub(crate) condition_head : &str -> &Condition -> usize -> String
condition_head keyword condition indent =
  | not breaks condition =
    joined = emit_condition condition indent
    format "{keyword} {joined} {{\n"
  | _                    =
    inner = " ".repeat (indent + RUST_INDENT)
    out   = format "{keyword} "
    it = condition.operands.iter!.enumerate!
    loop
      Some pair = it.next! else break
      i       = pair.0
      operand = pair.1
      | i > 0 = out.push_str (&format "\n{inner}&& ")
      one = emit_operand operand (condition.operands.len! > 1) indent
      out.push_str (&one)
    outer = " ".repeat indent
    out.push_str (&format "\n{outer}{{\n")
    out

pub(super) breaks : &Condition -> bool
breaks condition =
  n       = condition.operands.len!
  has_let = condition.has_pattern!
  first_is_let =
    | condition.operands.first! is Some (ConditionOperand.Pattern { .. }) = true
    | _                                                                   = false
  has_let and (n > 2 or n == 2 and first_is_let)

pub(crate) control_text : &Expr -> usize -> String
control_text expr indent =
  | expr is Expr.If { condition, then_block, r#otherwise, .. } and one_line_if condition then_block r#otherwise.as_ref! indent is Some text = text
  | _                                                                                                                                       =
    inner = Sink.nested ""
    emit_control (&mut inner) expr indent true
    finished = inner.finish ""
    finished.0.trim_start!.trim_end!.to_string!

pub(crate) emit_block : &Option String -> &Block -> usize -> String
emit_block label body indent =
  inner = Sink.nested ""
  emit_stmts (&mut inner) (&body.stmts) (indent + RUST_INDENT) true
  finished = inner.finish ""
  prefix   = label_prefix label
  out      = format "{prefix}{{\n"
  out.push_str (&finished.0)
  pad_to out indent
  out.push '}'
  out

pub(crate) emit_condition : &Condition -> usize -> String
emit_condition condition indent =
  several            = condition.operands.len! > 1
  parts : Vec String = (condition.operands.iter!.map (operand -> emit_operand operand several indent)).collect!
  parts.join " && "

emit_operand : &ConditionOperand -> bool -> usize -> String
emit_operand operand several indent =
  | operand is ConditionOperand.Expr e and several and loose_operand e = emit_expr e indent
  | operand is ConditionOperand.Expr e                                 = emit_expr (unparen e) indent
  | operand is ConditionOperand.Pattern { pattern, source }            =
    lowered = pattern_text pattern
    value   = emit_expr (unparen source) indent
    out     = format "let {lowered} = {value}"
    it = (field_lets pattern).into_iter!
    loop
      Some line = it.next! else break
      out.push_str " && "
      out.push_str (line.trim_end_matches ';')
    out

loose_operand : &Expr -> bool
loose_operand e =
  | e is Expr.Paren { inner, .. } =
    | inner.as_ref! is Expr.Binary { op = BinaryOp.Or, .. } = true
    | _                                                     = false
  | _                             = false
```

`emit_while` writes a `loop` whose first row leaves on a condition as a `while`, which
`loop_head` and `negated` recognise.

```voltaic
pub(crate) emit_while : &mut Sink<'_> -> &Option String -> &Condition -> &[Stmt] -> usize -> ()
emit_while out label condition stmts indent =
  pad out indent
  out.push_str (&label_prefix label)
  out.push_str (&condition_head "while" condition indent)
  emit_stmts out stmts (indent + RUST_INDENT) false
  out.unmark!
  pad out indent
  out.push_str "}}\n"

pub(crate) bare_break : &Block -> bool
bare_break block =
  | block.stmts.as_slice! is [only] and only.leading.is_empty! and only.trailing.is_none! =
    | &only.expr is Expr.Break { label = None, value = None, .. } = true
    | _                                                           = false
  | _                                                                                     = false

pub(crate) negated : &Condition -> Option Expr
negated condition =
  | condition.operands.as_slice! is [ConditionOperand.Expr (Expr.Unary { op = UnaryOp.Not, operand, .. })] =
    | operand.as_ref! is Expr.Paren { inner, .. } = Some $ inner.as_ref!.clone!
    | operand.as_ref! is other                    = Some $ other.clone!
  | _                                                                                                      = None

pub(crate) loop_head : &Block -> Option (Condition, &[Stmt])
loop_head body =
  split = body.stmts.split_first!?
  first = split.0
  'done
    | not first.leading.is_empty! or first.trailing.is_some! = None
    | _                                                      =
      condition =
        | &first.expr is Expr.Binding b and b.ty.is_none! and not b.is_mut and b.r#otherwise.as_ref!.is_some_and bare_break = Condition {
          operands = vec (ConditionOperand.Pattern {
            pattern = b.pattern.clone!,
            source = b.value.clone!,
          }),
        }
        | &first.expr is Expr.If { condition, then_block, r#otherwise = None, .. } and bare_break then_block                =
          inner = negated condition
          Condition.plain inner
        | _                                                                                                                 =
          break 'done None
      Some (condition, split.1)
```

`emit_control` writes a control statement on its own lines, `emit_control_inline` inside
an expression, and `emit_stmts` a block's statements, the last one as the block's value
when the block has one.

```voltaic
pub(crate) emit_control : &mut Sink<'_> -> &Expr -> usize -> bool -> ()
emit_control out expr indent tail =
  | expr is Expr.If { condition, then_block, r#otherwise, .. } = emit_if out condition then_block r#otherwise.as_ref! indent tail tail
  | expr is Expr.For { binder, source, body, label, .. }       =
    pad out indent
    prefix = label_prefix label
    over   = emit_expr (unparen source) indent
    out.push_str (&format "{prefix}for {(voltaic_ast.rust_word (&binder.text))} in {over} {{\n")
    emit_stmts out (&body.stmts) (indent + RUST_INDENT) false
    out.unmark!
    pad out indent
    out.push_str "}}\n"
  | expr is Expr.Loop { body, label, .. }                      =
    | loop_head body is Some head =
      emit_while out label (&head.0) head.1 indent
      ()
    | _                           =
      pad out indent
      prefix = label_prefix label
      out.push_str (&format "{prefix}loop {{\n")
      emit_stmts out (&body.stmts) (indent + RUST_INDENT) false
      out.unmark!
      pad out indent
      out.push_str "}}\n"
      ()
  | expr is Expr.Break { label, value, .. }                    =
    pad out indent
    out.push_str "break"
    | label is Some name = out.push_str (&format " '{name}")

    | value is Some v = out.push_str (&format " {emit_expr (unparen v) indent}")
    out.push_str ";\n"
  | expr is Expr.Continue { label, .. }                        =
    pad out indent
    out.push_str "continue"
    | label is Some name = out.push_str (&format " '{name}")
    out.push_str ";\n"
  | _                                                          = unreachable "`emit_control` is called only for a control-flow form"

pub(crate) emit_control_inline : &mut Sink<'_> -> &Expr -> usize -> bool -> ()
emit_control_inline out expr indent tail =
  Expr::If {
    condition,
    then_block,
    r#otherwise,
    ..
  } = expr else unreachable "only an `if` is written inline"
  out.push_str (&condition_head "if" condition indent)
  emit_stmts out (&then_block.stmts) (indent + RUST_INDENT) $ tail and r#otherwise.is_some!
  | r#otherwise is Some other =
    out.unmark!
    pad out indent
    chained =
      | other.stmts.as_slice! is [only] =
        | only.expr is Expr.If { .. } = Some only
        | _                           = None
      | _                               = None
    | chained is Some only =
      out.push_str "}} else "
      emit_control_inline out (&only.expr) indent tail
      ()
    | _                    =
      out.push_str "}} else {{\n"
      emit_stmts out (&other.stmts) (indent + RUST_INDENT) tail
      out.unmark!
      pad out indent
      out.push_str "}}\n"
      ()
    ()
  | _                         =
    out.unmark!
    pad out indent
    out.push_str "}}\n"
    ()

pub(crate) emit_stmts : &mut Sink<'_> -> &[Stmt] -> usize -> bool -> ()
emit_stmts out stmts indent tail =
  | stmts.split_first! is Some split =
    first = split.0
    rest  = split.1
    | &first.expr is Expr.Draw { name, value, .. } =
      out.mark first.span
      emit_trivia out (&first.leading) indent
      pad out indent
      out.push_str (&emit_expr value indent)
      out.push_str "(|"
      binder = voltaic_ast.rust_word $ &name.text
      out.push_str (&binder)
      out.push_str "| {{\n"
      emit_stmts out rest (indent + crate.sink.RUST_INDENT) tail
      pad out indent
      out.push_str "}})"
      | not tail = out.push ';'
      out.push '\n'
      ()
    | _                                            =
      last = rest.is_empty!
      emit_stmt out first indent $ tail and last
      emit_stmts out rest indent tail
      ()
  | _                                = ()
```

`emit_guards` writes guarded rows, as a `match` when every row tests one scrutinee.
`one_line_if` keeps a short `if … else` on one line.

```voltaic
pub(crate) emit_guards : &mut Sink<'_> -> &[Guard] -> usize -> bool -> bool -> ()
emit_guards out guards indent tail joinable = 'done
  | joinable and two_armed guards indent is Some one_line =
    pad out indent
    out.push_str (&one_line)
    out.push '\n'
    ()
  | _                                                     =
    it = guards.iter!.enumerate!
    loop
      Some pair = it.next! else break
      i   = pair.0
      row = pair.1
      | (&row.condition, i) is (Some cond, 0) =
        pad out indent
        head = emit_condition cond indent
        out.push_str (&format "if {head} {{\n")
      | (&row.condition, i) is (Some cond, _) =
        pad out indent
        head = emit_condition cond indent
        out.push_str (&format "}} else if {head} {{\n")
      | (&row.condition, i) is (None, 0)      =
        emit_stmts out (&row.body.stmts) indent tail
        break 'done ()
      | (&row.condition, i) is (None, _)      =
        pad out indent
        out.push_str "}} else {{\n"
      emit_stmts out (&row.body.stmts) (indent + RUST_INDENT) tail
    pad out indent
    out.push_str "}}\n"
    ()

pub(crate) emit_if : &mut Sink<'_> -> &Condition -> &Block -> Option (&Block) -> usize -> bool -> bool -> ()
emit_if out condition then_block fallback indent tail single =
  | single and one_line_if condition then_block fallback indent is Some text =
    pad out indent
    out.push_str (&text)
    out.push '\n'
    ()
  | _                                                                        =
    pad out indent
    out.push_str (&condition_head "if" condition indent)
    emit_stmts out (&then_block.stmts) (indent + RUST_INDENT) $ tail and fallback.is_some!
    | fallback is Some other =
      out.unmark!
      pad out indent
      chained =
        | other.stmts.as_slice! is [only] =
          | only.expr is Expr.If { .. } = Some only
          | _                           = None
        | _                               = None
      | chained is Some only =
        out.push_str "}} else "
        emit_control_inline out (&only.expr) indent tail
        ()
      | _                    =
        out.push_str "}} else {{\n"
        emit_stmts out (&other.stmts) (indent + RUST_INDENT) tail
        out.unmark!
        pad out indent
        out.push_str "}}\n"
        ()
      ()
    | _                      =
      out.unmark!
      pad out indent
      out.push_str "}}\n"
      ()
    ()

pub(crate) label_prefix : &Option String -> String
label_prefix label =
  | label is Some name = format "'{name}: "
  | label is None      = String.new!

pub(crate) one_line_if : &Condition -> &Block -> Option (&Block) -> usize -> Option String
one_line_if condition then_block else_block indent =
  other     = else_block?
  then_expr = then_block.sole_expression!?
  else_expr = other.sole_expression!?
  | then_expr.is_statement_form! or else_expr.is_statement_form! = None
  | _                                                            =
    head = emit_condition condition indent
    a    = ~emit_expr (unparen then_expr) indent
    b    = ~emit_expr (unparen else_expr) indent
    text = format "if {head} {{ {a} }} else {{ {b} }}"
    | text.len! > SINGLE_LINE_IF_ELSE_MAX_WIDTH or text.contains '\n' = None
    | _                                                               = Some text

pub(crate) const SINGLE_LINE_IF_ELSE_MAX_WIDTH : usize = 50
```

`emit_stmt` writes one statement with its comments, marking its span so its lines map back
to it. `try_block`, `two_armed` and `emit_unsafe_block` write the remaining block forms.

```voltaic
pub(crate) emit_stmt : &mut Sink<'_> -> &Stmt -> usize -> bool -> ()
emit_stmt out stmt indent tail =
  out.mark stmt.span
  emit_trivia out (&stmt.leading) indent
  | stmt.expr.is_control_flow! =
    emit_control out (&stmt.expr) indent tail
    ()
  | _                          =
    | &stmt.expr is Expr.Item { item, .. } =
      emit_item out item indent
      ()
    | _                                    =
      pad out indent
      | &stmt.expr is Expr.Binding b and stmt.leading.iter!.any (t -> t.is_lazy!) =
        annotated = annotated_binding b
        name      = pattern_text $ &b.pattern
        typed =
          | annotated.0 is Some ty = format ": std::cell::LazyCell<{ty}, _>"
          | _                      = String.new!
        value = emit_expr (unparen annotated.1) indent
        out.push_str (&format "let {name}{typed} = std::cell::LazyCell::new(move || {value});")
        each = b.pattern.binders!.into_iter!
        loop
          Some bound = each.next! else break
          BindingScope.declare_lazy $ &bound
      | &stmt.expr is Expr.Binding b                                              =
        out.push_str "let "
        | b.is_mut = out.push_str "mut "
        out.push_str (&pattern_text (&b.pattern))
        annotated = annotated_binding b
        | annotated.0 is Some ty =
          out.push_str ": "
          out.push_str (&ty)
        out.push_str " = "
        | b.r#otherwise.is_some! = out.push_str (&emit_expr annotated.1 indent)
        | _                      = out.push_str (&emit_expr (unparen annotated.1) indent)

        | &b.r#otherwise is Some fallback =
          out.push_str " else {{\n"
          emit_stmts out (&fallback.stmts) (indent + RUST_INDENT) false
          out.unmark!
          pad out indent
          out.push_str "}}"
        out.push ';'
        shadowed = b.pattern.binders!.into_iter!
        loop
          Some bound = shadowed.next! else break
          BindingScope.shadow $ &bound
        it = (field_lets $ &b.pattern).into_iter!
        loop
          Some line = it.next! else break
          out.push '\n'
          pad out indent
          out.push_str (&line)
      | &stmt.expr is Expr.Draw { .. }                                            = unreachable "a draw arrow must be emitted by `emit_stmts`, which has the following statements its callback body needs"
      | &stmt.expr is Expr.Await { pattern, value, .. }                           = out.push_str (&emit_bind pattern value indent)
      | &stmt.expr is Expr.Assign { target, op, value, .. }                       =
        operator = (*op).map_or "" (o -> o.rust_text!.unwrap_or "/* unsupported */")
        left     = emit_expr (unparen target) indent
        right    = emit_expr (unparen value) indent
        out.push_str (&format "{left} {operator}= {right};")
      | &stmt.expr is Expr.Return { value, .. }                                   =
        out.push_str "return"
        | value is Some e =
          out.push ' '
          out.push_str (&emit_expr e indent)
        out.push ';'
      | &stmt.expr is value                                                       =
        debug_assert (not value.is_statement_form!) "every statement form has an arm of its own above"
        out.push_str (&at_line_start (emit_expr (unparen value) indent) indent)
        | not tail = out.push ';'
      emit_inline_comment out stmt.trailing.as_ref!
      out.push '\n'
      ()
    ()

pub(crate) try_block : &Block -> usize -> String
try_block body indent =
  inner = Sink.nested ""
  emit_stmts (&mut inner) (&body.stmts) (indent + RUST_INDENT) true
  finished = inner.finish ""
  out      = "(|| {{\n".to_string!
  out.push_str (&finished.0)
  pad_to out indent
  out.push_str "}})()"
  out

pub(crate) two_armed : &[Guard] -> usize -> Option String
two_armed guards indent =
  | guards is [first, second] =
    condition = first.condition.as_ref!?
    | second.condition.is_some! = None
    | _                         =
      then_text = sole_expression first indent
      else_text = sole_expression second indent
      head      = emit_condition condition indent
      text      = format "if {head} {{ {then_text} }} else {{ {else_text} }}"
      | text.len! > SINGLE_LINE_IF_ELSE_MAX_WIDTH or text.contains '\n' = None
      | _                                                               = Some text
  | _                         = None

pub(crate) unlowerable : &str -> String
unlowerable what = format "compile_error!(\"{what} is a statement in Rust and has no expression spelling; this is a Voltaic defect, not a defect in your program\")"

pub(crate) emit_unsafe_block : &Block -> usize -> String
emit_unsafe_block body indent =
  | body.sole_expression! is Some e =
    inner = emit_expr e indent
    format "unsafe {{ {inner} }}"
  | _                               =
    block = emit_block (&None) body indent
    format "unsafe {block}"
```

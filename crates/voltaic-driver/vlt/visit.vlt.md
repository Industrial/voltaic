# One traversal for every pass

Thirty-odd passes rewrite expressions, and each needs to reach every expression in a
program. They share one traversal. A pass is a variant of `Pass` carrying a reference
to its plan, the traversal visits children before parents, and at each expression
`apply_pass` calls the hook of the pass's module. Adding a pass is adding a variant
and an arm; the walk over the syntax is written once.

`Pass` lists the passes. A variant holds whatever its hook needs, usually a shared
reference to a plan with `RefCell` fields the hook records into, which is what lets
`Pass` be `Copy` and be handed down the tree by value.

```voltaic
import std::cell::RefCell

@derive Debug Clone Copy PartialEq Eq
pub data Pass
  = BlankNumbers
  | Specialise &'a crate::specialise::Rewrites
  | Substitute &'a crate::specialise::Argument
  | Binders (&'a RefCell (Vec (String, voltaic_ast::Span)))
  | MemberNames (&'a RefCell (Vec (String, voltaic_ast::Span, &'static str)))
  | Verifiable crate::verifiable::Flavour
  | Thread &'a crate::parameter::Threads
  | Receiver &'a crate::attach::Rename
  | Uses (&'a RefCell (Vec crate::refine::Use))
  | Mentions (&'a RefCell (Vec (String, voltaic_ast::Span)))
  | Constructions (&'a RefCell (Vec Expr))
  | Arrows (&'a RefCell (Vec (voltaic_ast::Span, String, bool)))
  | Discharge &'a crate::discharge::Plan
  | Propagate &'a crate::discharge::Propagation
  | Tally &'a crate::borrow::Counts
  | Borrow &'a crate::borrow::Sites
  | Derefs &'a [String]
  | Fold &'a crate::fold::Arities
  | Nullary &'a [String]
  | Unread &'a crate::unread::UnreadPlan
  | Broadcast &'a crate::broadcast::Plan
  | Record &'a crate::open_record::Plan
  | Rename &'a crate::open_record::Renames
  | Colour &'a crate::colourless::Plan
  | Effect &'a crate::effect::Plan
  | Parallel &'a crate::parallel::Plan
  | Ranged &'a crate::ranged::Plan
  | ConstLower &'a crate::const_eval::Plan
  | ConstCheck &'a crate::const_eval::Plan
  | Exits &'a crate::assertion::Exits
  | Joins (&'a RefCell (Vec (voltaic_ast::Span, bool)))
  | Resume (&'a RefCell (Vec voltaic_ast::Span))
  | Resumed (&'a RefCell (Vec (String, voltaic_ast::Span)))
  | Wrapped &'a crate::wrapped::Plan
  | LocalReceivers
  | Macros &'a crate::macro_names::MacroScope
  | Calls (&'a RefCell (Vec Expr))
  | Dotted &'a crate::dotted::DotScope
```

The traversal over declarations. `rewrite_item` enters functions, the methods of
instances, tests and constants. `rewrite_fn` visits a function's clauses, with their
guards and `where` bindings, and the functions below visit each syntactic position
that can hold an expression.

```voltaic
pub rewrite_program : &mut Program -> Pass -> ()
rewrite_program program step =
  mut it = program.items.iter_mut ()
  loop
    Some item = it.next () else break
    rewrite_item item step
  ()

pub rewrite_item : &mut Item -> Pass -> ()
rewrite_item item step =
  | item is Item::Fn f           = rewrite_fn f step
  | item is Item::Instance block =
    mut it = block.members.iter_mut ()
    loop
      Some member = it.next () else break
      | member is ClassMember::Method f = rewrite_fn f step
    ()
  | item is Item::Test t         = rewrite_block (&mut t.body) step
  | item is Item::Const c        = rewrite_expr (&mut c.value) step
  | _                            = ()

pub rewrite_fn : &mut FnDecl -> Pass -> ()
rewrite_fn f step =
  mut it = f.clauses.iter_mut ()
  loop
    Some clause = it.next () else break
    | &mut clause.body is ClauseBody::Plain block  = rewrite_block block step
    | &mut clause.body is ClauseBody::Guarded rows =
      mut it1 = rows.iter_mut ()
      loop
        Some row = it1.next () else break
        rewrite_guard row step
      ()
    mut it1 = clause.wheres.iter_mut ()
    loop
      Some stmt = it1.next () else break
      rewrite_stmt stmt step
  ()

pub rewrite_block : &mut Block -> Pass -> ()
rewrite_block block step =
  last   = block.stmts.len ()
  mut at = 0
  mut it = block.stmts.iter_mut ()
  loop
    Some stmt = it.next () else break
    at += 1
    | at < last = crate::discharge::cover_source (&stmt.expr) step
    rewrite_stmt stmt step
  ()

pub rewrite_stmt : &mut Stmt -> Pass -> ()
rewrite_stmt stmt step =
  rewrite_expr (&mut stmt.expr) step
  ()

pub rewrite_guard : &mut Guard -> Pass -> ()
rewrite_guard row step =
  | &mut row.condition is Some cond = rewrite_condition cond step
  rewrite_block (&mut row.body) step
  ()

pub rewrite_condition : &mut Condition -> Pass -> ()
rewrite_condition cond step =
  mut it = cond.operands.iter_mut ()
  loop
    Some operand = it.next () else break
    | operand is ConditionOperand::Expr e                 = rewrite_expr e step
    | operand is ConditionOperand::Pattern { source, .. } =
      crate::discharge::cover_source source step
      rewrite_expr source step
  ()

pub rewrite_arm : &mut CaseArm -> Pass -> ()
rewrite_arm arm step =
  | &mut arm.r#guard is Some cond = rewrite_condition cond step
  rewrite_expr (&mut arm.body) step
  ()

pub rewrite_field : &mut FieldInit -> Pass -> ()
rewrite_field field step =
  | &mut field.value is Some e = rewrite_expr e step
  ()

pub rewrite_part : &mut StrInterpPart -> Pass -> ()
rewrite_part part step =
  | part is StrInterpPart::Interp { expr, .. } = rewrite_expr expr step
  | part is StrInterpPart::Text _              = ()

pub rewrite_qualifier : &mut Qualifier -> Pass -> ()
rewrite_qualifier q step =
  | q is Qualifier::Draw { source, .. } = rewrite_expr source step
  | q is Qualifier::Guard e             = rewrite_expr e step

pub rewrite_section : &mut Section -> Pass -> ()
rewrite_section s step =
  | s is Section::Right { operand, .. } = rewrite_expr operand step
  | s is Section::Left { operand, .. }  = rewrite_expr operand step
  | s is Section::Field _               = ()
```

`rewrite_expr` is the step for one expression: unless the pass skips it, descend into
its children, then apply the pass to the expression itself. So a hook always sees
children that have already been rewritten.

```voltaic
pub rewrite_expr : &mut Expr -> Pass -> ()
rewrite_expr e step =
  | crate::discharge::skips e step =
    return ()
  descend e step
  apply_pass e step
  ()
```

`descend` visits the children of every expression form.

```voltaic
pub descend : &mut Expr -> Pass -> ()
descend e step =
  | e is Expr::Call { callee, args, .. }                                                                                                                                                                                                                                                                                                   =
    rewrite_expr callee step
    mut it = args.iter_mut ()
    loop
      Some a = it.next () else break
      rewrite_expr a step
    ()
  | e is Expr::Field { recv, .. }                                                                                                                                                                                                                                                                                                          = rewrite_expr recv step
  | e is Expr::Dot { recv, args, .. }                                                                                                                                                                                                                                                                                                      =
    rewrite_expr recv step
    mut it = args.iter_mut ()
    loop
      Some a = it.next () else break
      rewrite_expr a step
    ()
  | e is Expr::Index { recv, index, .. }                                                                                                                                                                                                                                                                                                   =
    rewrite_expr recv step
    rewrite_expr index step
  | e is Expr::Binary { lhs, rhs, .. }                                                                                                                                                                                                                                                                                                     =
    rewrite_expr lhs step
    rewrite_expr rhs step
  | e is Expr::UserBinary { lhs, rhs, .. }                                                                                                                                                                                                                                                                                                 =
    rewrite_expr lhs step
    rewrite_expr rhs step
  | e is Expr::Over { function, place, .. }                                                                                                                                                                                                                                                                                                =
    rewrite_expr function step
    rewrite_expr place step
  | e is Expr::Unary { operand, .. }                                                                                                                                                                                                                                                                                                       = rewrite_expr operand step
  | e is Expr::Paren { inner, .. } or Expr::Is { inner, .. }                                                                                                                                                                                                                                                                               = rewrite_expr inner step
  | e is Expr::Lambda { body, .. }                                                                                                                                                                                                                                                                                                         = rewrite_expr body step
  | e is Expr::AsyncBlock { body, .. }                                                                                                                                                                                                                                                                                                     = rewrite_block body step
  | e is Expr::UnsafeBlock { body, .. }                                                                                                                                                                                                                                                                                                    = rewrite_block body step
  | e is Expr::TryBlock { body, .. }                                                                                                                                                                                                                                                                                                       = rewrite_block body step
  | e is Expr::BindBlock { body, .. }                                                                                                                                                                                                                                                                                                      = rewrite_block body step
  | e is Expr::Do { body, .. }                                                                                                                                                                                                                                                                                                             = rewrite_block body step
  | e is Expr::Ascribe { inner, .. } or Expr::Cast { inner, .. } or Expr::ModeAscribe { inner, .. }                                                                                                                                                                                                                                        = rewrite_expr inner step
  | e is Expr::StrInterp { parts, .. }                                                                                                                                                                                                                                                                                                     =
    mut it = parts.iter_mut ()
    loop
      Some p = it.next () else break
      rewrite_part p step
    ()
  | e is Expr::Tuple { items, .. }                                                                                                                                                                                                                                                                                                         =
    mut it = items.iter_mut ()
    loop
      Some i = it.next () else break
      rewrite_expr i step
    ()
  | e is Expr::ArrayRepeat { value, count, .. }                                                                                                                                                                                                                                                                                            =
    rewrite_expr value step
    rewrite_expr count step
  | e is Expr::BinaryBuild { fields, tail, .. }                                                                                                                                                                                                                                                                                            =
    mut it = fields.iter_mut ()
    loop
      Some field = it.next () else break
      rewrite_expr (&mut field.value) step
    | tail is Some rest = rewrite_expr rest step
    ()
  | e is Expr::Record { head, fields, base, .. }                                                                                                                                                                                                                                                                                           =
    rewrite_expr head step
    mut it = fields.iter_mut ()
    loop
      Some f = it.next () else break
      rewrite_field f step
    | base is Some spread = rewrite_expr spread step
    ()
  | e is Expr::List { items, .. }                                                                                                                                                                                                                                                                                                          =
    mut it = items.iter_mut ()
    loop
      Some i = it.next () else break
      rewrite_expr i step
    ()
  | e is Expr::Comprehension { element, qualifiers, .. }                                                                                                                                                                                                                                                                                   =
    rewrite_expr element step
    mut it = qualifiers.iter_mut ()
    loop
      Some q = it.next () else break
      rewrite_qualifier q step
    ()
  | e is Expr::If { condition, then_block, r#otherwise, .. }                                                                                                                                                                                                                                                                               =
    rewrite_condition condition step
    rewrite_block then_block step
    | r#otherwise is Some block = rewrite_block block step
    ()
  | e is Expr::Block { body, .. }                                                                                                                                                                                                                                                                                                          = rewrite_block body step
  | e is Expr::Try { inner, .. }                                                                                                                                                                                                                                                                                                           = rewrite_expr inner step
  | e is Expr::Section { section, .. }                                                                                                                                                                                                                                                                                                     = rewrite_section section step
  | e is Expr::Case { scrutinee, arms, .. }                                                                                                                                                                                                                                                                                                =
    rewrite_expr scrutinee step
    mut it = arms.iter_mut ()
    loop
      Some a = it.next () else break
      rewrite_arm a step
    ()
  | e is Expr::Ladder { rows, .. }                                                                                                                                                                                                                                                                                                         =
    mut it = rows.iter_mut ()
    loop
      Some row = it.next () else break
      rewrite_guard row step
    ()
  | e is Expr::Binding b                                                                                                                                                                                                                                                                                                                   =
    | b.pattern is Pattern::Apply { .. } = crate::discharge::cover_source (&b.value) step
    rewrite_expr (&mut b.value) step
    | &mut b.r#otherwise is Some block = rewrite_block block step
    ()
  | e is Expr::Item { item, .. }                                                                                                                                                                                                                                                                                                           = rewrite_item item step
  | e is Expr::Return { value, .. }                                                                                                                                                                                                                                                                                                        =
    | value is Some v = rewrite_expr v step
    ()
  | e is Expr::Draw { value, .. }                                                                                                                                                                                                                                                                                                          = rewrite_expr value step
  | e is Expr::Quantity { value, .. }                                                                                                                                                                                                                                                                                                      = rewrite_expr value step
  | e is Expr::Await { value, .. }                                                                                                                                                                                                                                                                                                         = rewrite_expr value step
  | e is Expr::Assign { target, value, .. }                                                                                                                                                                                                                                                                                                =
    rewrite_expr target step
    rewrite_expr value step
  | e is Expr::For { source, body, .. }                                                                                                                                                                                                                                                                                                    =
    rewrite_expr source step
    rewrite_block body step
  | e is Expr::Loop { body, .. }                                                                                                                                                                                                                                                                                                           = rewrite_block body step
  | e is Expr::Break { value, .. }                                                                                                                                                                                                                                                                                                         =
    | value is Some v = rewrite_expr v step
    ()
  | e is Expr::MacroCall { args, .. }                                                                                                                                                                                                                                                                                                      =
    mut it = args.iter_mut ()
    loop
      Some a = it.next () else break
      rewrite_expr a step
    ()
  | e is Expr::Path { .. } or Expr::MethodRef { .. } or Expr::StrLit { .. } or Expr::RawLit { .. } or Expr::Unit { .. } or Expr::Num { .. } or Expr::Bool { .. } or Expr::Char { .. } or Expr::SelfField { .. } or Expr::SelfType { .. } or Expr::Ident _ or Expr::Continue { .. } or Expr::RustHatch { .. } or Expr::MacroVerbatim { .. } = ()
```

`apply_pass` is the dispatch from a pass to its hook.

```voltaic
pub apply_pass : &mut Expr -> Pass -> ()
apply_pass e pass =
  | pass is Pass::BlankNumbers        = blank_number e
  | pass is Pass::Specialise plan     = crate::specialise_sites::rewrite_site e plan
  | pass is Pass::Substitute argument = crate::specialise_sites::substitute_site e argument
  | pass is Pass::Binders names       = crate::scope::bound_site e names
  | pass is Pass::MemberNames names   = crate::scope::binder_site e names
  | pass is Pass::Verifiable flavour  = crate::verifiable::lower_try e flavour
  | pass is Pass::Thread threads      = crate::parameter::stray_site e threads
  | pass is Pass::Receiver rename     = crate::attach::rename_site e rename
  | pass is Pass::Uses found          = crate::refine::record e found
  | pass is Pass::Mentions names      = crate::capture::mention_site e names
  | pass is Pass::Constructions found = crate::migrate4::record::construction_site e found
  | pass is Pass::Arrows found        = crate::arrow::arrow_site e found
  | pass is Pass::Discharge plan      = crate::discharge::discharge_site e plan
  | pass is Pass::Propagate plan      = crate::discharge::propagate_site e plan
  | pass is Pass::Tally tally         = crate::borrow::tally_site e tally
  | pass is Pass::Borrow sites        = crate::borrow::borrow_site e sites
  | pass is Pass::Derefs names        = crate::borrow::deref_site e names
  | pass is Pass::Fold table          = crate::fold::fold_site e table
  | pass is Pass::Nullary names       = crate::fold::nullary_site e names
  | pass is Pass::Unread plan         = crate::unread::unread_site e plan
  | pass is Pass::Broadcast plan      = crate::broadcast::lower_site e plan
  | pass is Pass::Record plan         = crate::open_record::record_site e plan
  | pass is Pass::Rename renames      = crate::open_record::rename_site e renames
  | pass is Pass::Colour plan         = crate::colourless::colour_site e plan
  | pass is Pass::Effect plan         = crate::effect::effect_site e plan
  | pass is Pass::Parallel plan       = crate::parallel::check_site e plan
  | pass is Pass::Ranged plan         = crate::ranged::lower_site e plan
  | pass is Pass::ConstLower plan     = crate::const_eval::lower_site e plan
  | pass is Pass::ConstCheck plan     = crate::const_eval::check_site e plan
  | pass is Pass::Exits watch         = crate::assertion::exit_site e watch
  | pass is Pass::Joins marks         = crate::conversion::mark_site e marks
  | pass is Pass::Resume sites        = crate::suspend::resume_site e sites
  | pass is Pass::Resumed found       = crate::suspend::resumed_site e found
  | pass is Pass::Wrapped plan        = crate::wrapped::wrapped_site e plan
  | pass is Pass::LocalReceivers      = crate::attach::local_site e
  | pass is Pass::Macros known        = crate::macro_names::macro_site e known
  | pass is Pass::Calls found         = crate::macro_names::call_site e found
  | pass is Pass::Dotted scope        = crate::dotted::dotted_site e scope
```

`blank_number` is the one hook that lives here: it replaces a numeric literal's text,
for comparisons that should not depend on the number.

```voltaic
pub(crate) blank_number : &mut Expr -> ()
blank_number e =
  | e is Expr::Num { text, .. } =
    *text := "9".to_string ()
  ()

test "a leaf has no children, so descending it is a no-op"
  mut e = Expr::Bool {
    value = true,
    span = (0, 1),
  }
  before = e.clone ()
  rewrite_expr (&mut e) Pass::BlankNumbers
  assert_eq! \-> e \-> before

test "the traversal reaches a numeral in every expression position"
  source      = "f : u64 -> u64\nf n =\n  m = n + 1\n  xs = [2, 3] : Vec u64\n  | m is 4 = 5\n  | _ = m * 6\n"
  mut program = (voltaic_parser::parse_source source).expect "should parse"
  rewrite_program (&mut program) Pass::BlankNumbers
  shown = format! \-> "{program | ?}"
  mut it = (&["\"1\"", "\"2\"", "\"3\"", "\"5\"", "\"6\""]).into_iter ()
  loop
    Some digit = it.next () else break
    assert! \-> !shown.as_str ().contains (*digit)

test "a numeral in a pattern is left alone, because a pass must not change what matches"
  source      = "f : u64 -> u64\nf n =\n  | n is 4 = 5\n  | _ = 6\n"
  mut program = (voltaic_parser::parse_source source).expect "should parse"
  rewrite_program (&mut program) Pass::BlankNumbers
  shown = format! \-> "{program | ?}"
  assert! \-> shown.as_str ().contains "\"4\""
  assert! \-> !shown.as_str ().contains "\"5\""
  assert! \-> !shown.as_str ().contains "\"6\""

test "a numeral the traversal cannot reach would survive, which is what this pins"
  source      = "f : u64 -> u64\nf n = n + 7\n"
  mut program = (voltaic_parser::parse_source source).expect "should parse"
  before      = format! \-> "{program | ?}"
  assert! \-> before.as_str ().contains "\"7\""
  rewrite_program (&mut program) Pass::BlankNumbers
  after = format! \-> "{program | ?}"
  assert! \-> !after.as_str ().contains "\"7\""
```

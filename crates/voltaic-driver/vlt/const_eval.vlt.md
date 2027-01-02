# Constants rustc can evaluate

A `const` is evaluated by rustc during compilation, where only what a `const fn` allows
may run. This pass rewrites what Voltaic can express inside that limit and refuses, with
the reason, what it cannot.

`Plan` carries the effect row of each definition, the names of the program's plain
functions, members and traits, the locals in scope, a counter for fresh names and the
refusals.

```voltaic
import std.cell.{Cell, RefCell}

import voltaic_ast.{BinaryOp, Binding, Block, ClassMember, Condition, ConstDecl, Container, Expr, Ident, Item, Pattern, Program, Qualifier, Span, Stmt, TypeExpr, UnaryOp}
import voltaic_diag.Code
import voltaic_lattice.{Effect, Inferred, Row}

import crate.annotate.Unresolved
import crate.visit.Pass

HELP : &str = "a `const` is evaluated by rustc while it compiles, so its value may use only what a `const fn` allows: arithmetic, arrays, `case` and ladders, calls to `const` functions, and comprehensions and folds over ranges and arrays, which Voltaic writes as index loops. No heap types, closures, trait methods, `io`, `async` or `fail`, and `mut` only on the const's own locals (#150)."
HEAP_TYPES : &[&str] = &["Vec", "String", "Box", "Rc", "Arc", "HashMap", "HashSet", "BTreeMap", "BTreeSet", "VecDeque", "BinaryHeap", "LinkedList", "Cow"]
TRAIT_METHODS : &[&str] = &["clone", "default", "from", "into", "try_from", "try_into", "to_string", "to_owned", "as_ref", "as_mut", "borrow", "borrow_mut", "deref", "deref_mut", "eq", "ne", "cmp", "partial_cmp", "lt", "le", "gt", "ge", "max", "min", "clamp", "add", "sub", "mul", "div", "rem", "neg", "not", "hash", "fmt", "iter", "iter_mut", "into_iter", "next", "map", "filter", "filter_map", "flat_map", "collect", "sum", "product", "zip", "enumerate", "rev", "take", "skip", "chain", "count", "any", "all", "find", "position", "for_each", "push", "insert", "extend"]
UNFILLED : &str = "\"a comprehension in a const fills its whole array\""
CONST_MACROS : &[&str] = &["panic", "assert", "unreachable", "todo", "unimplemented", "matches", "concat", "stringify", "include_bytes", "include_str", "env", "option_env", "line", "column", "file", "module_path", "cfg"]

@derive Debug PartialEq Eq
pub data Plan
  pub rows    (Vec (String, Row))
  pub plain   (Vec String)
  pub members (Vec String)
  pub traits  (Vec String)
  pub locals  (RefCell (Vec String))
  pub next    (Cell usize)
  pub refused (RefCell (Vec Unresolved))
```

`infer_const_fns` is #521's `const fn`, inferred
([doc 140 §10](<../../../docs/140 - 141 - What Is Implicit.md#10-521--const-is-inferred-for-pure-total-bindings>)).
A free function is emitted `const fn` when it is private, its row is empty, its parameters
and result are written primitive types, it has one clause binding plain names, no
attribute of its own (a file's inner attribute, such as `@!voltaic::propagate`, sits in the
first item's leading trivia and is not one), and its body uses only `const_expr`'s list: literals, names, arithmetic,
comparison and logic, casts, tuples, blocks, bindings, `if` and ladders over plain
conditions, pattern rows, `case` and `is` whose patterns are `const_pattern`'s (literals, `_`,
names, ranges, tuples, alternatives and `@`), and calls to functions already chosen. The
owner ruled pattern rows in on 2027-01-01 (#521), since a `match` on a primitive is what a
`const fn` may run. The choice is a least fixed point, so a
recursive function is never chosen, and every other function stays a plain `fn` silently,
because nothing was asked for. A published function never gets `const fn` (Q15). rustc's
const evaluator is the check: a `const fn` it rejects is a gap in this list, therefore a
Lattice bug. A refinement does not stop a function being chosen: one proved is erased
and leaves the body as it was, and one checked at run time has already become an
`assert!` in the body by the time this runs, which the list refuses, so a refinement never
changes the generated Rust (doc 95 §5).

```voltaic
PRIMITIVES : &[&str]
PRIMITIVES = &["i8", "i16", "i32", "i64", "i128", "isize", "u8", "u16", "u32", "u64", "u128", "usize", "f32", "f64", "bool", "char"]

pub(crate) infer_const_fns : &mut Program -> &[Inferred] -> ()
infer_const_fns program definitions =
  chosen : Vec String = Vec.new!
  loop
    grew = false
    it = program.items.iter!
    loop
      Some item = it.next! else break
      | item is Item.Fn f and not chosen.contains (&f.name.text) and const_shaped f definitions and const_clauses f chosen.as_slice! =
        chosen.push f.name.text.clone!
        grew = true
    | not grew =
      break
  it = program.items.iter_mut!
  loop
    Some item = it.next! else break
    | item is Item.Fn f and chosen.contains (&f.name.text) =
      f.sig.is_const = true

const_shaped : &voltaic_ast.FnDecl -> &[Inferred] -> bool
const_shaped f definitions =
  sig   = &f.sig
  plain = f.visibility == voltaic_ast.Visibility.Private and not f.member and f.owner.is_none! and f.name.text != "main"
  bare  = not sig.is_const and not sig.is_async and not sig.is_unsafe and sig.abi.is_none! and sig.generics.is_empty! and sig.r#given.is_none!
  typed = sig.ret.as_ref!.is_some_and primitive and sig.params.iter!.all (p -> p.ty.as_ref!.is_some_and primitive)
  quiet = f.leading.iter!.all (t -> t.kind != voltaic_ast.TriviaKind.Attribute)
  pure  = definitions.iter!.any (d -> d.name == f.name.text and d.row.effects!.is_empty!)
  plain and bare and typed and quiet and pure and f.clauses.len! == 1

primitive : &TypeExpr -> bool
primitive ty = PRIMITIVES.contains (&ty.text.trim!)

const_clauses : &voltaic_ast.FnDecl -> &[String] -> bool
const_clauses f chosen =
  | f.clauses.first! is Some clause =
    | not clause.wheres.is_empty! or not clause.patterns.iter!.all (p -> p is Pattern.Binding _) = false
    | _                                                                                          = const_body (&clause.body) chosen
  | _                               = false

const_body : &voltaic_ast.ClauseBody -> &[String] -> bool
const_body (voltaic_ast.ClauseBody.Plain block) chosen  = const_block block chosen
const_body (voltaic_ast.ClauseBody.Guarded rows) chosen = rows.iter!.all (r -> const_guard r chosen)

const_guard : &voltaic_ast.Guard -> &[String] -> bool
const_guard row chosen = row.condition.as_ref!.is_none_or (c -> const_condition c chosen) and const_block (&row.body) chosen

const_condition : &Condition -> &[String] -> bool
const_condition cond chosen = cond.operands.iter!.all (o -> const_operand o chosen)

const_operand : &voltaic_ast.ConditionOperand -> &[String] -> bool
const_operand (voltaic_ast.ConditionOperand.Expr e) chosen = const_expr e chosen
const_operand (voltaic_ast.ConditionOperand.Pattern { pattern, source }) chosen = const_pattern pattern and const_expr source chosen

const_pattern : &Pattern -> bool
const_pattern p =
  | p is Pattern.Binding _ or Pattern.Wildcard _ or Pattern.Range { .. } = true
  | p is Pattern.Literal { text, .. }                                    = not text.contains '"'
  | p is Pattern.Tuple { items, .. }                                     = items.iter!.all const_pattern
  | p is Pattern.Or alts                                                 = alts.iter!.all const_pattern
  | p is Pattern.As { inner, .. }                                        = const_pattern inner
  | _                                                                    = false

const_arm : &voltaic_ast.CaseArm -> &[String] -> bool
const_arm arm chosen = arm.ty.is_none! and const_pattern (&arm.pattern) and arm.r#guard.as_ref!.is_none_or (c -> const_condition c chosen) and const_expr (&arm.body) chosen

const_block : &Block -> &[String] -> bool
const_block block chosen = block.stmts.iter!.all (s -> const_expr (&s.expr) chosen)

const_expr : &Expr -> &[String] -> bool
const_expr e chosen =
  | e is Expr.Num { .. } or Expr.Bool { .. } or Expr.Char { .. } or Expr.Ident _ = true
  | e is Expr.Paren { inner, .. } or Expr.Cast { inner, .. }                     = const_expr inner chosen
  | e is Expr.Unary { op, operand, .. }                                          = (*op == UnaryOp.Neg or *op == UnaryOp.Not) and const_expr operand chosen
  | e is Expr.Binary { op, lhs, rhs, .. }                                        = const_operator op and const_expr lhs chosen and const_expr rhs chosen
  | e is Expr.Tuple { items, .. }                                                = items.iter!.all (i -> const_expr i chosen)
  | e is Expr.Block { body, .. }                                                 = const_block body chosen
  | e is Expr.If { condition, then_block, r#otherwise, .. }                      = const_condition condition chosen and const_block then_block chosen and r#otherwise.as_ref!.is_none_or (b -> const_block b chosen)
  | e is Expr.Ladder { rows, .. }                                                = rows.iter!.all (r -> const_guard r chosen)
  | e is Expr.Case { scrutinee, arms, .. }                                       = const_expr scrutinee chosen and arms.iter!.all (a -> const_arm a chosen)
  | e is Expr.Is { inner, pattern, .. }                                          = const_expr inner chosen and const_pattern pattern
  | e is Expr.Binding b                                                          = b.pattern is Pattern.Binding _ and b.r#otherwise.is_none! and const_expr (&b.value) chosen
  | e is Expr.Call { callee, args, .. }                                          = const_callee callee.as_ref! chosen and args.iter!.all (a -> const_expr a chosen)
  | _                                                                            = false

const_callee : &Expr -> &[String] -> bool
const_callee (Expr.Ident name) chosen = chosen.contains (&name.text)
const_callee _ _ = false

const_operator : &BinaryOp -> bool
const_operator op = [BinaryOp.Add, BinaryOp.Sub, BinaryOp.Mul, BinaryOp.Div, BinaryOp.Rem, BinaryOp.Eq, BinaryOp.Ne, BinaryOp.Lt, BinaryOp.Gt, BinaryOp.Le, BinaryOp.Ge, BinaryOp.And, BinaryOp.Or, BinaryOp.BitAnd, BinaryOp.BitOr, BinaryOp.BitXor, BinaryOp.Shl, BinaryOp.Shr].contains op
```

`lower` gathers the names and visits every constant, at the top level and inside
instances.

```voltaic
pub(crate) lower : &mut Program -> &[Inferred] -> Vec Unresolved
lower program definitions =
  plain   = Vec.new!
  members = Vec.new!
  traits  = Vec.new!
  gather program.items.as_slice! plain members $ traits
  plan = Plan
    rows: (definitions.iter!.map (d -> (d.name.clone!, d.row.clone!))).collect!
    plain: plain
    members: members
    traits: traits
    locals: RefCell.new $ Vec.new!
    next: Cell.new 0
    refused: RefCell.new $ Vec.new!
  lower_items plan $ program.items.as_mut_slice!
  values = inferred_values $ program.items.as_slice!
  open : Vec Unresolved = (plan.refused.into_inner!.into_iter!.filter_map (u -> as_value u $ values.as_slice!)).collect!
  open.extend (interior_mutable program $ values.as_slice!)
  open.sort_by_key (u -> u.span)
  open.dedup_by (a b -> a.span == b.span)
  open
```

#521's module-scope value, `NAME : T = v`, is a `const` whose `const` was not written
([doc 140 §10.1](<../../../docs/140 - 141 - What Is Implicit.md#101-the-40-spelling-q15>)).
Where its value cannot be computed at compile time, the refusal `lower` found is
`VLT0150`, with help that names `@lazy`, because nothing asked for a `const` and laziness,
which changes when the value is computed, is never chosen silently. A value of an
interior-mutable type (`Cell`, `RefCell`, `UnsafeCell`, `OnceCell`, `Mutex`, `RwLock`, an
atomic, or a `data` of this file holding one) is never made `const`: every use of a
`const` is a fresh copy, so a write through one use would vanish before the next (doc 141
§5.7). It is `VLT0150` too.

A refusal anywhere else is dropped, and rustc reports what the constant cannot do. By the
owner's ruling of 2027-01-02, `VLT0150` replaces `VLT0145` at module scope and `VLT0145` is
retired ([doc 140 §10.9](<../../../docs/140 - 141 - What Is Implicit.md#109-ruling-owner-2027-01-02>)):
a written module-scope `const` is `VLT0118` ([`retired`](retired.vlt.md)), so what is left
is an associated constant, `const CORNERS Square : u32 = 4`, whose keyword is its 4.0
spelling and whose value rustc checks.

```voltaic
VALUE_HELP : &str
VALUE_HELP = "a module-scope value `NAME : T = v` is a `const`, computed while rustc compiles (#521); to compute it at its first use instead, write it as a signature `NAME : T` over an equation `NAME = v` and mark it `@lazy` (doc 116)"

INTERIOR_HELP : &str
INTERIOR_HELP = "shared mutable state at module scope is a `static`, which Voltaic does not infer: write it in a `rust` block (#524), or make the value a local that is passed where it is used"

INTERIOR : &[&str]
INTERIOR = &["Cell", "RefCell", "UnsafeCell", "OnceCell", "LazyCell", "Mutex", "RwLock", "OnceLock", "LazyLock", "AtomicBool", "AtomicU8", "AtomicU16", "AtomicU32", "AtomicU64", "AtomicUsize", "AtomicI8", "AtomicI16", "AtomicI32", "AtomicI64", "AtomicIsize", "AtomicPtr"]

inferred_values : &[Item] -> Vec (Span, String, String)
inferred_values items =
  found : Vec (Span, String, String) = Vec.new!
  it = items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Const c and c.inferred = found.push (c.span, c.name.text.clone!, c.ty.text.clone!)
  found

as_value : Unresolved -> &[(Span, String, String)] -> Option Unresolved
as_value refusal values =
  | refusal.code != Code.ConstIneligible                                        = Some refusal
  | values.iter!.any (v -> v.0.0 <= refusal.span.0 and refusal.span.1 <= v.0.1) = Some $ Unresolved name: VALUE_HELP.to_string! code: Code.ModuleValueNotConst ...refusal
  | _                                                                           = None

interior_mutable : &Program -> &[(Span, String, String)] -> Vec Unresolved
interior_mutable program values =
  found : Vec Unresolved = Vec.new!
  it = values.iter!
  loop
    Some value = it.next! else break
    | holds_interior program value.2.as_str! 0 = found.push (Unresolved
      name: INTERIOR_HELP.to_string!
      shown: format "`{value.1}` has an interior-mutable type, `{value.2}`, and a module-scope value of one cannot be a `const`: every use would get a fresh copy"
      span: value.0
      code: Code.ModuleValueNotConst
      related: Vec.new!)
  found

holds_interior : &Program -> &str -> usize -> bool
holds_interior program ty depth =
  words : Vec (&str) = ((ty.split ((c : char) -> not c.is_alphanumeric! and c != '_')).filter (w -> not w.is_empty!)).collect!
  | words.iter!.any (w -> INTERIOR.contains w) = true
  | depth > 4                                  = false
  | _                                          = words.iter!.any (w -> (data_fields program w).iter!.any (f -> holds_interior program f $ depth + 1))

data_fields : &Program -> &str -> Vec String
data_fields program name =
  found : Vec String = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Data d and d.name.text == name = found.extend (field_types d)
  found

field_types : &voltaic_ast.DataDecl -> Vec String
field_types d =
  found : Vec String = Vec.new!
  it = d.constructors.iter!
  loop
    Some c = it.next! else break
    | &c.fields is voltaic_ast.ConstructorFields.Tuple types   = found.extend (types.iter!.map (t -> t.text.clone!))
    | &c.fields is voltaic_ast.ConstructorFields.Record fields = found.extend (fields.iter!.map (f -> f.ty.text.clone!))
    | _                                                        = ()
  found

gather : &[Item] -> &mut Vec String -> &mut Vec String -> &mut Vec String -> ()
gather items plain members traits =
  it = items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f and not f.sig.is_const               = plain.push f.name.text.clone!
    | item is Item.Class block                               = traits.extend (member_names block.members.as_slice! false)
    | item is Item.Instance block and block.r#class.is_some! = traits.extend (member_names block.members.as_slice! false)
    | item is Item.Instance block                            = members.extend (member_names block.members.as_slice! true)
    | item is Item.Module m                                  = gather (m.items.as_deref!.unwrap_or_default!) plain members traits
    | _                                                      = ()

member_names : &[ClassMember] -> bool -> Vec String
member_names members only_plain =
  found = Vec.new!
  it = members.iter!
  loop
    Some member = it.next! else break
    | member is ClassMember.Method f and not (only_plain and f.sig.is_const) = found.push f.name.text.clone!
  found
```

`lower_const` checks a constant's value. `lower_top` also handles a constant whose value
is an array comprehension.

```voltaic
lower_items : &Plan -> &mut [Item] -> ()
lower_items plan items =
  it = items.iter_mut!
  loop
    Some item = it.next! else break
    | item is Item.Const c  = lower_const plan c
    | item is Item.Module m =
      | &mut m.items is Some inner = lower_items plan $ inner.as_mut_slice!
      | _                          = ()
    | _                     = ()

lower_const : &Plan -> &mut ConstDecl -> ()
lower_const plan c =
  crate.visit.rewrite_expr (&mut c.value) (Pass.ConstLower plan)
  lower_top plan c
  names = RefCell.new $ Vec.new!
  crate.visit.rewrite_expr (&mut c.value) (Pass.Binders $ &names)
  plan.locals.replace (names.into_inner!.into_iter!.map (n -> n.0)).collect!
  crate.visit.rewrite_expr (&mut c.value) (Pass.ConstCheck plan)

lower_top : &Plan -> &mut ConstDecl -> ()
lower_top plan c = 'done
  Expr.Comprehension {
    element,
    qualifiers,
    container,
    parallel,
    span,
  } = &c.value else break 'done ()
  at = *span
  | *parallel or *container != Container.Seq or not qualifiers.iter!.all draws_a_name = ()
  | _                                                                                 =
    | (array_type $ &c.ty.text) is Some shape =
      | zero_of (&shape.0) at is Some zero =
        count = literal_count $ qualifiers.as_slice!
        holds = literal $ &shape.1
        | count.is_some! and holds.is_some! and count != holds =
          refuse plan at $ format "this comprehension yields {(count.unwrap_or_default!)} elements, and `{c.ty.text}` holds {(holds.unwrap_or_default!)}"
          ()
        | _                                                    =
          n      = fresh plan
          out    = format "__vlt_out{n}"
          pos    = format "__vlt_at{n}"
          stored = vec (assign (Expr.Index recv: (Box.new $ var out at) index: (Box.new $ var pos at) span: at) None (unparen element).clone! at) (assign (var pos at) (Some BinaryOp.Add) (num "1" at) at)
          body   = stored
          it = qualifiers.iter!.rev!
          loop
            Some q = it.next! else break
            | q is Qualifier.Draw { pattern = Pattern.Binding name, source } =
              body = draw_loop plan name source body at
          filled = Expr.ArrayRepeat
            value: Box.new zero
            count: Box.new $ Expr.RawLit text: shape.1.clone! span: at
            span: at
          stmts = vec (binding out (Some $ c.ty.clone!) filled true at) (binding pos None (num "0" at) true at)
          stmts.extend body
          | count.is_none! or holds.is_none! = stmts.push (unfilled pos out at)
          stmts.push (var out at)
          c.value = block stmts at
          ()
        ()
      | _                                  = ()
      ()
    | _                                       = ()
    ()
```

`lower_site` rewrites a comprehension inside a constant into a block that declares the
array filled with zeros and assigns each element in a `while` loop, because iterators
are not `const`. `draw_loop` builds one loop per drawn name.

```voltaic
pub(crate) lower_site : &mut Expr -> &Plan -> ()
lower_site e plan = 'done
  Expr.Dot {
    recv,
    name,
    args,
    span,
  } = e else break 'done ()
  | name.text != "fold" or args.len! != 2 = ()
  | _                                     =
    Expr.Lambda {
      params,
      body,
      ..
    } = unparen $ &args[1] else break 'done ()
    | params.len! != 2 = ()
    | _                =
      at   = *span
      n    = fresh plan
      acc  = format "__vlt_acc{n}"
      step = Vec.new!
      | params[0].name.text != "_" = step.push (binding (&params[0].name.text) None (var acc at) false at)
      step.push (assign (var acc at) None (unparen body).clone! at)
      stmts = vec $ binding acc None (unparen $ &args[0]).clone! true at
      stmts.extend (draw_loop plan (&params[1].name) recv.as_ref! step at)
      stmts.push (var acc at)
      *e = block stmts at
      ()
    ()

draw_loop : &Plan -> &Ident -> &Expr -> Vec Expr -> Span -> Vec Expr
draw_loop plan binder source inner at =
  n     = fresh plan
  index = format "__vlt_i{n}"
  stmts = Vec.new!
  body  = Vec.new!
  | unparen source is Expr.Binary { op, lhs, rhs, .. } and op.is_range! =
    end = format "__vlt_end{n}"
    stmts.push (binding index None (lhs.as_ref!.clone!) true at)
    stmts.push (binding end None (rhs.as_ref!.clone!) false at)
    compare =
      | *op == BinaryOp.RangeInclusive = BinaryOp.Le
      | _                              = BinaryOp.Lt
    body.push (leave_unless (binop compare (var index at) (var end at) at) at)
    | binder.text != "_" = body.push (binding (&binder.text) None (var index at) false at)
    body.extend inner
    | *op == BinaryOp.RangeInclusive = body.push (leave_when (binop BinaryOp.Eq (var index at) (var end at) at) at)
  | _                                                                   =
    held = format "__vlt_src{n}"
    stmts.push (binding held None source.clone! false at)
    stmts.push (binding index None (num "0" at) true at)
    body.push (leave_unless (binop BinaryOp.Lt (var index at) (len_of (var held at) at) at) at)
    | binder.text != "_" = body.push (binding (&binder.text) None (Expr.Index recv: (Box.new $ var held at) index: (Box.new $ var index at) span: at) false at)
    body.extend inner
  body.push (assign (var index at) (Some BinaryOp.Add) (num "1" at) at)
  stmts.push (Expr.Loop body: (Block stmts: (statements body at) span: at) label: None span: at)
  stmts
```

`check_site` refuses what a constant may not contain: an I/O macro, a method that
belongs to a trait, a call of a function with an effect, a heap type. Each refusal
names the construct and carries the same help.

```voltaic
pub(crate) check_site : &mut Expr -> &Plan -> ()
check_site e plan =
  at = e.span!
  | e is Expr.Lambda { .. } or Expr.MethodRef { .. } or Expr.Section { .. }                 = refuse plan at $ "a closure cannot be called in a const; a fold's step is the one lambda a const takes, written in place".to_string!
  | e is Expr.Await { .. } or Expr.AsyncBlock { .. }                                        = refuse plan at $ "this carries `async`, which a const cannot".to_string!
  | e is Expr.Try { .. } or Expr.TryBlock { .. } or Expr.BindBlock { .. } or Expr.Do { .. } = refuse plan at $ "this carries `fail`, which a const cannot".to_string!
  | e is Expr.StrInterp { .. }                                                              = refuse plan at $ "an interpolated string builds a `String` on the heap, which a const cannot".to_string!
  | e is Expr.For { .. }                                                                    = refuse plan at $ "a loop over an iterator calls a trait method, which a const cannot; write a comprehension or a fold over a range or an array".to_string!
  | e is Expr.Comprehension { qualifiers, container, parallel, .. }                         = refuse plan at $ comprehension_reason (*parallel) container $ qualifiers.as_slice!
  | e is Expr.MacroCall { name, .. }                                                        = check_macro plan name at
  | e is Expr.MacroVerbatim { name, .. }                                                    = check_macro plan name at
  | e is Expr.Dot { recv, .. } and generated recv.as_ref!                                   = ()
  | e is Expr.Dot { name, .. } and name.text == "fold"                                      = refuse plan at $ "a fold in a const takes its step as a lambda of two parameters, written in place, as in `xs.fold 0 (\\a x -> a + x)`".to_string!
  | e is Expr.Dot { name, .. }                                                              = check_method plan (&name.text) at
  | e is Expr.Call { callee, .. }                                                           = check_callee plan callee.as_ref! at
  | e is Expr.Path { text, .. }                                                             = check_path plan text at
  | e is Expr.Ascribe { ty, .. } or Expr.Cast { ty, .. }                                    = check_type plan ty
  | e is Expr.Assign { target, .. }                                                         = check_target plan target.as_ref! at
  | _                                                                                       = ()

check_macro : &Plan -> &str -> Span -> ()
check_macro plan name at =
  | (voltaic_ast.std_macro name).is_some_and (row -> row.io) = refuse plan at $ format "`{name}!` carries `io`, which a const cannot"
  | not CONST_MACROS.contains (&name)                        = refuse plan at $ format "`{name}!` cannot run in a const"

check_method : &Plan -> &str -> Span -> ()
check_method plan name at =
  | TRAIT_METHODS.contains (&name) or plan.traits.iter!.any (t -> t == name) = refuse plan at $ format "`.{name}` is a trait method, which a const cannot call"
  | blocked plan name is Some label                                          = refuse plan at $ format "`.{name}` carries `{label}` in its row, which a const cannot"
  | plan.members.iter!.any (m -> m == name)                                  = refuse plan at $ format "`.{name}` is not a `const fn`, so a const cannot call it; Voltaic infers `const fn` only for a private free function, so write it in a `rust` block if a const must call it"

check_callee : &Plan -> &Expr -> Span -> ()
check_callee plan callee at =
  | callee is Expr.Ident name                                                        =
    text = name.text.as_str!
    | blocked plan text is Some label       = refuse plan at $ format "`{text}` carries `{label}` in its row, which a const cannot"
    | plan.plain.iter!.any (p -> p == text) = refuse plan at $ format "`{text}` is not a `const fn`, so a const cannot call it; Voltaic infers `const fn` for a private function that is pure, total and over primitives, and `{text}` is not one"
  | callee is Expr.Path { text, .. } and TRAIT_METHODS.contains (&last_segment text) = refuse plan at $ format "`{text}` is a trait method, which a const cannot call"
  | _                                                                                = ()

check_path : &Plan -> &str -> Span -> ()
check_path plan text at =
  | voltaic_lattice.io_path text = refuse plan at $ format "`{text}` carries `io`, which a const cannot"
  | heap_in text is Some word    = refuse plan at $ format "`{word}` lives on the heap, and a const cannot allocate"

check_type : &Plan -> &TypeExpr -> ()
check_type plan ty =
  | heap_in (&ty.text) is Some word = refuse plan ty.span $ format "`{word}` lives on the heap, and a const cannot allocate"

check_target : &Plan -> &Expr -> Span -> ()
check_target plan target at =
  root  = root_name target
  local = root.as_ref!.is_some_and (r -> plan.locals.borrow!.contains r)
  | not local = refuse plan at $ "this assigns to something that is not the const's own local, and a const may mutate only its own locals".to_string!
```

The reasons a comprehension is refused, and the small tests the checks share.

```voltaic
comprehension_reason : bool -> &Container -> &[Qualifier] -> String
comprehension_reason parallel container qualifiers =
  | parallel                          = "`par` runs a comprehension on threads, which a const cannot; drop `par`, since rustc evaluates a const once while it compiles".to_string!
  | *container != Container.Seq       = "a comprehension in braces collects into a set or a map on the heap; a const builds an array, written in brackets".to_string!
  | qualifiers.iter!.any destructures = "a const comprehension draws each element by name, so that it lowers to an indexed loop; draw a name and read its parts in the element".to_string!
  | qualifiers.iter!.any is_guard     = "a guard leaves the array's length unknown until the comprehension runs, so a const comprehension takes none; filter in a fold instead".to_string!
  | _                                 = "a comprehension in a const is the const's whole value, and its type is an array `[T; N]` of a primitive `T`, which says the array it fills".to_string!

blocked : &Plan -> &str -> Option String
blocked plan name =
  held  = plan.rows.iter!.find (r -> r.0 == name)
  found = held.1.effects!.into_iter!.find (e -> refused_effect e)
  Some $ found.label!.to_string!

refuse : &Plan -> Span -> String -> ()
refuse plan span shown = plan.refused.borrow_mut!.push (Unresolved
  name: HELP.to_string!
  shown: shown
  span: span
  code: Code.ConstIneligible
  related: Vec.new!)

is_guard : &Qualifier -> bool
is_guard (Qualifier.Guard _) = true
is_guard _ = false

draws_a_name : &Qualifier -> bool
draws_a_name (Qualifier.Draw { pattern = Pattern.Binding _, .. }) = true
draws_a_name _ = false

destructures : &Qualifier -> bool
destructures q = not is_guard q and not draws_a_name q

is_word : char -> bool
is_word ch = ch.is_alphanumeric! or ch == '_'

heap_in : &str -> Option String
heap_in text =
  found = ~(text.split (ch -> not is_word ch)).find (w -> HEAP_TYPES.contains w)
  found.map (w -> w.to_string!)

last_segment : &str -> &str
last_segment text =
  parts = text.rsplit "::"
  parts.next!.unwrap_or text

root_name : &Expr -> Option String
root_name (Expr.Ident name) = Some $ name.text.clone!
root_name (Expr.Index { recv, .. } or Expr.Field { recv, .. }) = root_name $ recv.as_ref!
root_name (Expr.Paren { inner, .. }) = root_name $ inner.as_ref!
root_name (Expr.Unary { op = UnaryOp.Deref, operand, .. }) = root_name $ operand.as_ref!
root_name _ = None

array_type : &str -> Option (String, String)
array_type text =
  opened = text.trim!.strip_prefix "["
  inner  = opened.strip_suffix "]"
  split  = (inner.rsplit_once ";")?
  Some (split.0.trim!.to_string!, split.1.trim!.to_string!)
```

`zero_of` gives the literal an array is filled with before the loop runs, and
`literal_count` the length of a comprehension whose draws are all literal ranges.

```voltaic
zero_of : &str -> Span -> Option Expr
zero_of element at =
  | element == "bool"                                       = Some $ Expr.Bool value: false span: at
  | element == "char"                                       = Some $ Expr.RawLit text: "'\\0'".to_string! span: at
  | element == "f32" or element == "f64"                    = Some $ num "0.0" at
  | voltaic_ast.primitive_type element and element != "str" = Some $ num "0" at
  | _                                                       = None

literal : &str -> Option u128
literal text =
  plain = text.replace "_" ""
  plain.parse!.ok!

literal_count : &[Qualifier] -> Option u128
literal_count qualifiers =
  total : u128 = 1
  it = qualifiers.iter!
  loop
    Some q = it.next! else break
    | q is Qualifier.Draw { source, .. } =
      each  = ~draws $ unparen source
      total = total.checked_mul each?
  Some total

draws : &Expr -> Option u128
draws source =
  | source is Expr.List { items, .. }                           = Some (items.len! as u128)
  | source is Expr.Binary { op, lhs, rhs, .. } and op.is_range! =
    lo = ~number $ unparen lhs
    hi = ~number $ unparen rhs
    top =
      | *op == BinaryOp.RangeInclusive = hi? .saturating_add 1
      | _                              = hi?
    Some $ top.saturating_sub lo?
  | _                                                           = None

number : &Expr -> Option u128
number (Expr.Num { text, .. }) = literal text
number _ = None

unparen : &Expr -> &Expr
unparen e =
  | e is Expr.Paren { inner, .. } = unparen $ inner.as_ref!
  | _                             = e
```

The rest of the file builds syntax for the generated loop.

```voltaic
fresh : &Plan -> usize
fresh plan =
  n = plan.next.get!
  plan.next.set (n + 1)
  n

name : &str -> Span -> Ident
name text at = Ident text: text.to_string! span: at

var : &str -> Span -> Expr
var text at = Expr.Ident $ name text at

num : &str -> Span -> Expr
num text at = Expr.Num text: text.to_string! span: at

binop : BinaryOp -> Expr -> Expr -> Span -> Expr
binop op lhs rhs at = Expr.Binary op: op lhs: (Box.new lhs) rhs: (Box.new rhs) span: at

len_of : Expr -> Span -> Expr
len_of recv at = Expr.Dot recv: (Box.new recv) name: (name "len" at) args: Vec.new! span: at

assign : Expr -> Option BinaryOp -> Expr -> Span -> Expr
assign target op value at = Expr.Assign target: (Box.new target) op: op value: (Box.new value) span: at

binding : &str -> Option TypeExpr -> Expr -> bool -> Span -> Expr
binding text ty value is_mut at = Expr.Binding $ Box.new (Binding
  pattern: Pattern.Binding $ name text at
  ty: ty
  value: value
  is_mut: is_mut
  r#otherwise: None
  span: at)

unfilled : &str -> &str -> Span -> Expr
unfilled pos out at =
  short = binop BinaryOp.Ne (var pos at) (len_of (var out at) at) at
  stop = Expr.MacroCall
    name: "panic".to_string!
    args: vec (Expr.StrLit value: UNFILLED.to_string! span: at)
    span: at
  Expr.If
    condition: Condition.plain short
    then_block: Block stmts: (statements (vec stop) at) span: at
    r#otherwise: None
    span: at

leave_unless : Expr -> Span -> Expr
leave_unless condition at =
  negated = Expr.Unary
    op: UnaryOp.Not
    operand: Box.new $ Expr.Paren inner: (Box.new condition) span: at
    span: at
  leave_when negated at

leave_when : Expr -> Span -> Expr
leave_when condition at = Expr.If
  condition: Condition.plain condition
  then_block: Block stmts: (statements (vec (Expr.Break label: None value: None span: at)) at) span: at
  r#otherwise: None
  span: at

statements : Vec Expr -> Span -> Vec Stmt
statements exprs at = (exprs.into_iter!.map (e -> Stmt expr: e span: at leading: Vec.new! trailing: None)).collect!

block : Vec Expr -> Span -> Expr
block exprs at = Expr.Block label: None body: (Block stmts: (statements exprs at) span: at) span: at

refused_effect : &Effect -> bool
refused_effect (Effect.Performs or Effect.Suspends or Effect.Absent) = true
refused_effect (Effect.Fails _) = true
refused_effect _ = false

generated : &Expr -> bool
generated (Expr.Ident name) = name.text.starts_with "__vlt_"
generated _ = false
```

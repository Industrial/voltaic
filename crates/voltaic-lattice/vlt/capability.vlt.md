# User-declared effects

A user-declared effect is a class whose methods take `&self` or `&mut self`: each method
is an operation, and a function that calls an operation by its bare name needs the
effect. A `with handler = value` block supplies the effects that the value's type
implements, for the rest of the block. This module computes which function needs which
effect, which handler supplies each call, and which calls nothing supplies, so the
emitter can pass a capability parameter down the call graph. What Lattice infers is
[doc 114 §3](<../../../docs/114 - 116 - User-Declared Effects.md#3-what-lattice-infers>),
and the lowering it feeds is
[§4](<../../../docs/114 - 116 - User-Declared Effects.md#4-the-lowering>).

```voltaic
import voltaic_ast::{Block, CaseArm, ClassMember, ClauseBody, Condition, ConditionOperand, Expr, FnDecl, Guard, HANDLER, Item, Pattern, Program, Qualifier, Section, Span, StrInterpPart}

import crate::declarations::Declarations
import crate::driver::Outcome
import crate::generate::Inferred
import crate::query::Site
import crate::store::Store
import crate::ty::Ty
```

An `Operation` is one method of an effect, and whether it needs the handler unique.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Operation
  pub effect String
  pub name   String
  pub unique bool
```

A `Handler` is a `with handler` block: the binder's span and the block's extent, the
local the handler is when it is one, the type it handles and whether it is borrowed,
and the effects that type implements. `supplies` says whether it supplies an effect to
a call at a span.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Handler
  pub binder   Span
  pub extent   Span
  pub place    (Option String)
  pub handled  (Option String)
  pub borrowed bool
  pub effects  (Vec String)

  pub supplies : &Self -> Span -> &str -> bool
  supplies at effect = binder.1 <= at.0 && at.1 <= extent.1 && effects.iter ().any (\e -> e == effect)
```

A `Reach` is one call to an operation or to a function that needs effects: its name,
span, the function it is in, and each effect it wants with the handler that supplies it,
if any.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Reach
  pub name    String
  pub span    Span
  pub owner   (Option String)
  pub effects (Vec (String, Option Span))
```

`Capabilities` is the whole answer for a program: the operations, the handlers, the
reaches, and the effects each function needs. Its accessors look up an operation, a
function's needs, whether an effect is unique, the reach at a span, and the handler of
a binder.

```voltaic
@derive Debug Clone PartialEq Eq Default
pub data Capabilities
  pub operations (Vec Operation)
  pub handlers   (Vec Handler)
  pub reaches    (Vec Reach)
  pub needs      (Vec (String, Vec String))

  pub operation : &str -> Option (&Operation)
  operation name = ~operations.iter ().find (\o -> o.name == name)

  pub needs_of : &str -> Vec String
  needs_of name =
    | needs.iter ().find (\n -> n.0 == name) is Some held = held.1.clone ()
    | _                                                        = Vec::new ()

  pub unique : &str -> bool
  unique effect = operations.iter ().any (\o -> o.effect == effect && o.unique)

  pub reach_at : Span -> Option (&Reach)
  reach_at at = ~reaches.iter ().find (\r -> r.span == at)

  pub handler_at : Span -> Option (&Handler)
  handler_at binder = ~handlers.iter ().find (\h -> h.binder == binder)
```

`Walk` gathers, for one item, every mention of a name with its span and whether it was
called, the names bound locally, and the `with handler` scopes.

```voltaic
@derive Debug Clone Default
data Walk
  mentions (Vec (String, Span, bool))
  binders  (Vec String)
  scopes   (Vec (Span, Span, Option String, Option String))
```

`capabilities` walks every item. A mention counts as a reach when it is not bound
locally and is either a call to an operation or a mention of a function that may need
effects. With the handlers resolved, `settle` works out the needs. A program with no
operations and no handlers has no capabilities. `attach_needs` writes each free
function's needs into its definition.

```voltaic
pub capabilities : &Program -> &Store -> &Outcome -> Capabilities
capabilities program store outcome =
  operations  = operations_of program
  takers      = takers_of program
  mut reaches = Vec::new ()
  mut scopes  = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    mut walk = Walk::default ()
    owner =
      | item is Item::Fn f =
        walk_fn f $ &mut walk
        (takers.iter ().find (\t -> t.as_str () == f.name.text)).cloned ()
      | _                  =
        walk_item item $ &mut walk
        None
    mut each = walk.mentions.iter ()
    loop
      Some mention = each.next () else break
      | walk.binders.contains (&mention.0) =
        continue

      | !(mention.2 && operations.iter ().any (\o -> o.name == mention.0)) && !takers.contains (&mention.0) =
        continue
      reaches.push (Reach {
        name = mention.0.clone (),
        span = mention.1,
        owner = owner.clone (),
        effects = Vec::new (),
      })
    scopes.extend walk.scopes
  | operations.is_empty () && scopes.is_empty () =
    return Capabilities::default ()
  handlers = handlers_of program store outcome (operations.as_slice ()) $ scopes.as_slice ()
  needs    = settle (operations.as_slice ()) (handlers.as_slice ()) (&mut reaches) $ takers.as_slice ()
  Capabilities {
    operations,
    handlers,
    reaches,
    needs,
  }

pub(crate) attach_needs : &mut [Inferred] -> &Program -> &Store -> &Declarations -> ()
attach_needs definitions program store known =
  | (operations_of program).is_empty () =
    return ()
  found = capabilities program store $ &crate::driver::solve_with store known
  mut it = definitions.iter_mut ()
  loop
    Some definition = it.next () else break
    | definition.owner.is_none () = definition.needs := found.needs_of (&definition.name)
  ()
```

`operations_of` reads the operations: the methods of a class with no parameters and no
associated types whose first parameter is an untyped `&self` or `&mut self`, and whose
name no free function or import takes. `taken_names` lists those names, and
`takers_of` the free functions other than `main`, which are the functions that can need
effects.

```voltaic
operations_of : &Program -> Vec Operation
operations_of program =
  taken     = taken_names program
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    Item::Class c = item else continue
    | !c.params.is_empty () || c.members.iter ().any associated_type =
      continue
    mut it1 = c.members.iter ()
    loop
      Some member = it1.next () else break
      ClassMember::Method f = member else continue
      Some first = f.sig.params.first () else continue
      | first.ty.is_some () || first.name.text != "&self" && first.name.text != "&mut self" || taken.contains (&f.name.text) =
        continue
      found.push (Operation {
        effect = c.name.text.clone (),
        name = f.name.text.clone (),
        unique = first.name.text == "&mut self",
      })
  found

associated_type : &ClassMember -> bool
associated_type (ClassMember::AssocType { .. }) = true
associated_type _ = false

taken_names : &Program -> Vec String
taken_names program =
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Fn f && f.owner.is_none () && !f.member = found.push (f.name.text.clone ())
    | item is Item::Import i                                =
      found.extend ((i.path.split boundary).map (\w -> w.to_string ()))
      | &i.alias is Some alias = found.push (alias.text.clone ())
    | _                                                     = ()
  found

boundary : char -> bool
boundary c = !c.is_alphanumeric () && c != '_'

takers_of : &Program -> Vec String
takers_of program =
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    Item::Fn f = item else continue
    | f.owner.is_none () && !f.member && f.name.text != "main" = found.push (f.name.text.clone ())
  found
```

The walk visits each item, function, block, guard, condition, arm and expression. It
records every identifier, marking the ones in call position, and every name a
parameter, pattern, lambda, draw or loop binds. A block with a handler records its
scope, with the type the handler's value spells and the local it names.

```voltaic
walk_item : &Item -> &mut Walk -> ()
walk_item item walk =
  | item is Item::Instance block =
    mut it = block.members.iter ()
    loop
      Some member = it.next () else break
      | member is ClassMember::Method f = walk_fn f walk
    ()
  | item is Item::Test t         = walk_block (&t.body) walk
  | item is Item::Const c        = walk_expr (&c.value) walk
  | _                            = ()

walk_fn : &FnDecl -> &mut Walk -> ()
walk_fn f walk =
  mut it = f.sig.params.iter ()
  loop
    Some p = it.next () else break
    walk.binders.push (p.name.text.clone ())
  mut it = f.clauses.iter ()
  loop
    Some clause = it.next () else break
    mut each = clause.patterns.iter ()
    loop
      Some p = each.next () else break
      walk.binders.extend (p.binders ())
    mut each = clause.wheres.iter ()
    loop
      Some stmt = each.next () else break
      walk_expr (&stmt.expr) walk
    | &clause.body is ClauseBody::Plain block  = walk_block block walk
    | &clause.body is ClauseBody::Guarded rows =
      mut each = rows.iter ()
      loop
        Some row = each.next () else break
        walk_guard row walk
  ()

walk_block : &Block -> &mut Walk -> ()
walk_block block walk =
  | block.handler () is Some bound && &bound.pattern is Pattern::Binding binder =
    place =
      | &bound.value is Expr::Ident held && held.text.chars ().next ().is_some_and char::is_lowercase = Some $ held.text.clone ()
      | _                                                                                             = None
    walk.scopes.push (binder.span, block.span, spelled_type $ &bound.value, place)
  mut it = block.stmts.iter ()
  loop
    Some stmt = it.next () else break
    walk_expr (&stmt.expr) walk
  ()

walk_guard : &Guard -> &mut Walk -> ()
walk_guard row walk =
  | &row.condition is Some held = walk_condition held walk
  walk_block (&row.body) walk
  ()

walk_condition : &Condition -> &mut Walk -> ()
walk_condition condition walk =
  mut it = condition.operands.iter ()
  loop
    Some operand = it.next () else break
    | operand is ConditionOperand::Expr held                   = walk_expr held walk
    | operand is ConditionOperand::Pattern { pattern, source } =
      walk.binders.extend (pattern.binders ())
      walk_expr source walk
  ()

walk_arm : &CaseArm -> &mut Walk -> ()
walk_arm arm walk =
  walk.binders.extend (arm.pattern.binders ())
  | &arm.r#guard is Some held = walk_condition held walk
  walk_expr (&arm.body) walk
  ()

walk_all : &[Expr] -> &mut Walk -> ()
walk_all items walk =
  mut it = items.iter ()
  loop
    Some e = it.next () else break
    walk_expr e walk
  ()

walk_expr : &Expr -> &mut Walk -> ()
walk_expr e walk =
  | e is Expr::Ident name                                                                               = walk.mentions.push (name.text.clone (), name.span, false)
  | e is Expr::Call { callee, args, .. }                                                                =
    | callee.as_ref () is Expr::Ident name = walk.mentions.push (name.text.clone (), name.span, true)
    | _                                    = walk_expr callee walk
    walk_all (args.as_slice ()) walk
  | e is Expr::Dot { recv, args, .. }                                                                   =
    walk_expr recv walk
    walk_all (args.as_slice ()) walk
  | e is Expr::MacroCall { args, .. }                                                                   = walk_all (args.as_slice ()) walk
  | e is Expr::Tuple { items, .. } or Expr::List { items, .. }                                          = walk_all (items.as_slice ()) walk
  | e is Expr::Field { recv, .. }                                                                       = walk_expr recv walk
  | e is Expr::Index { recv, index, .. }                                                                =
    walk_expr recv walk
    walk_expr index walk
  | e is Expr::Binary { lhs, rhs, .. } or Expr::UserBinary { lhs, rhs, .. }                             =
    walk_expr lhs walk
    walk_expr rhs walk
  | e is Expr::Over { function, place, .. }                                                             =
    walk_expr function walk
    walk_expr place walk
  | e is Expr::Assign { target, value, .. }                                                             =
    walk_expr target walk
    walk_expr value walk
  | e is Expr::ArrayRepeat { value, count, .. }                                                         =
    walk_expr value walk
    walk_expr count walk
  | e is Expr::BinaryBuild { fields, tail, .. }                                                         =
    mut it = fields.iter ()
    loop
      Some field = it.next () else break
      walk_expr (&field.value) walk
    | tail is Some rest = walk_expr rest walk
  | e is Expr::Unary { operand, .. }                                                                    = walk_expr operand walk
  | e is Expr::Paren { inner, .. } or Expr::Is { inner, .. } or Expr::Try { inner, .. }                 = walk_expr inner walk
  | e is Expr::Ascribe { inner, .. } or Expr::Cast { inner, .. } or Expr::ModeAscribe { inner, .. }     = walk_expr inner walk
  | e is Expr::Quantity { value, .. }                                                                   = walk_expr value walk
  | e is Expr::Lambda { params, body, .. }                                                              =
    walk.binders.extend (params.iter ().map (\p -> p.name.text.clone ()))
    walk_expr body walk
  | e is Expr::AsyncBlock { body, .. } or Expr::UnsafeBlock { body, .. } or Expr::TryBlock { body, .. } = walk_block body walk
  | e is Expr::BindBlock { body, .. } or Expr::Do { body, .. }                                          = walk_block body walk
  | e is Expr::Block { body, .. } or Expr::Loop { body, .. }                                            = walk_block body walk
  | e is Expr::StrInterp { parts, .. }                                                                  =
    mut it = parts.iter ()
    loop
      Some part = it.next () else break
      | part is StrInterpPart::Interp { expr, .. } = walk_expr expr walk
    ()
  | e is Expr::Record { head, fields, base, .. }                                                        =
    walk_expr head walk
    mut it = fields.iter ()
    loop
      Some field = it.next () else break
      | &field.value is Some held = walk_expr held walk
    | base is Some spread = walk_expr spread walk
    ()
  | e is Expr::Comprehension { element, qualifiers, .. }                                                =
    walk_expr element walk
    mut it = qualifiers.iter ()
    loop
      Some q = it.next () else break
      | q is Qualifier::Draw { pattern, source } =
        walk.binders.extend (pattern.binders ())
        walk_expr source walk
      | q is Qualifier::Guard held               = walk_expr held walk
    ()
  | e is Expr::If { condition, then_block, r#otherwise, .. }                                            =
    walk_condition condition walk
    walk_block then_block walk
    | r#otherwise is Some other = walk_block other walk
    ()
  | e is Expr::Section { section, .. }                                                                  =
    | section is Section::Right { operand, .. } or Section::Left { operand, .. } = walk_expr operand walk
    ()
  | e is Expr::Case { scrutinee, arms, .. }                                                             =
    walk_expr scrutinee walk
    mut it = arms.iter ()
    loop
      Some arm = it.next () else break
      walk_arm arm walk
    ()
  | e is Expr::Ladder { rows, .. }                                                                      =
    mut it = rows.iter ()
    loop
      Some row = it.next () else break
      walk_guard row walk
    ()
  | e is Expr::Binding b                                                                                =
    walk.binders.extend (b.pattern.binders ())
    walk_expr (&b.value) walk
    | &b.r#otherwise is Some other = walk_block other walk
    ()
  | e is Expr::Return { value, .. } or Expr::Break { value, .. }                                        =
    | value is Some held = walk_expr held walk
    ()
  | e is Expr::Draw { name, value, .. }                                                                 =
    walk.binders.push (name.text.clone ())
    walk_expr value walk
  | e is Expr::Await { pattern, value, .. }                                                             =
    | pattern is Some bound = walk.binders.extend (bound.binders ())
    walk_expr value walk
  | e is Expr::For { binder, source, body, .. }                                                         =
    walk.binders.push (binder.text.clone ())
    walk_expr source walk
    walk_block body walk
  | _                                                                                                   = ()
```

`handlers_of` resolves each scope to a `Handler`. The handled type comes from
`handled_type`: the solved type of the handler binder, else the type the value spells,
else the solved type of the local it names. The handler supplies every effect that has
an `instance` for that type. `spelled_type`, `head_of` and `type_name` read a type's
head name from an expression or a solved type, and whether it is behind a reference.

```voltaic
handlers_of : &Program -> &Store -> &Outcome -> &[Operation] -> &[(Span, Span, Option String, Option String)] -> Vec Handler
handlers_of program store outcome operations scopes =
  mut implemented : Vec (String, String) = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    Item::Instance block = item else continue
    Some named = &block.r#class else continue
    | operations.iter ().any (\o -> o.effect == named.head.text) = implemented.push (block.target.head.text.clone (), named.head.text.clone ())
  mut found = Vec::new ()
  mut it = scopes.iter ()
  loop
    Some scope = it.next () else break
    shown = handled_type store outcome scope
    mut effects : Vec String = Vec::new ()
    | &shown.0 is Some handled =
      mut each = implemented.iter ()
      loop
        Some pair = each.next () else break
        | &pair.0 == handled && !effects.contains (&pair.1) = effects.push (pair.1.clone ())
    found.push (Handler {
      binder = scope.0,
      extent = scope.1,
      place = scope.3.clone (),
      handled = shown.0,
      borrowed = shown.1,
      effects,
    })
  found

handled_type : &Store -> &Outcome -> &(Span, Span, Option String, Option String) -> (Option String, bool)
handled_type store outcome scope =
  bound = (store.locals ().iter ().find (\l -> l.name == HANDLER && l.span == scope.0)).map (\l -> type_name $ &outcome.resolved (&l.ty))
  | &bound is Some held && held.0.is_some () =
    return held.clone ()

  | &scope.2 is Some spelled =
    return (Some $ spelled.clone (), false)

  | &scope.3 is Some place && store.locals ().iter ().rev ().find (\l -> &l.name == place && l.site != Site::Reference && l.span.1 <= scope.0.0) is Some local =
    return type_name $ &outcome.resolved (&local.ty)
  (None, false)

pub(crate) spelled_type : &Expr -> Option String
spelled_type e =
  | e is Expr::Paren { inner, .. }                                                     = spelled_type inner
  | e is Expr::Ascribe { ty, .. }                                                      = Some $ head_of $ &ty.text
  | e is Expr::Ident name && name.text.chars ().next ().is_some_and char::is_uppercase = Some $ name.text.clone ()
  | e is Expr::Path { text, .. }                                                       = Some $ head_of text
  | e is Expr::Record { head, .. }                                                     = spelled_type head
  | e is Expr::Call { callee, .. }                                                     =
    | callee.as_ref () is Expr::Path { text, .. } && text.rsplit_once "::" is Some halves = Some $ head_of halves.0
    | _                                                                                   = spelled_type callee
  | _                                                                                  = None

head_of : &str -> String
head_of text =
  stem = (text.split type_end).next ().unwrap_or ""
  ((stem.rsplit "::").next ().unwrap_or "").to_string ()

type_end : char -> bool
type_end c = c == '<' || c == ' '

type_name : &Ty -> (Option String, bool)
type_name t =
  | t is Ty::Con { name, args } && (name == "&" || name == "&mut") && args.len () == 1 =
    inner = type_name $ &args[0]
    (inner.0, true)
  | t is Ty::Con { name, .. } && name.chars ().next ().is_some_and char::is_uppercase  =
    last = (name.rsplit "::").next ().unwrap_or ""
    (Some $ last.to_string (), false)
  | _                                                                                  = (None, false)
```

`settle` runs to a fixed point. Each round gives every reach the effects it wants, an
operation's own effect or a function's current needs, each with its nearest enclosing
supplier from `supplier`. An effect no handler supplies is added to the needs of the
function the reach is in. When no need grows, the functions that need nothing and the
reaches that want nothing are dropped.

```voltaic
settle : &[Operation] -> &[Handler] -> &mut Vec Reach -> &[String] -> Vec (String, Vec String)
settle operations handlers reaches takers =
  mut needs : Vec (String, Vec String) = (takers.iter ().map (\t -> (t.clone (), Vec::new ()))).collect ()
  loop
    mut grew = false
    mut it = reaches.iter_mut ()
    loop
      Some reach = it.next () else break
      wanted = wanted_by (&reach.name) operations $ needs.as_slice ()
      reach.effects := (wanted.iter ().map (\e -> (e.clone (), supplier handlers reach.span e))).collect ()
      Some owner = reach.owner.clone () else continue
      Some at = needs.iter ().position (\n -> n.0 == owner) else continue
      mut each = reach.effects.iter ()
      loop
        Some pair = each.next () else break
        | pair.1.is_none () && !needs[at].1.contains (&pair.0) =
          needs[at].1.push (pair.0.clone ())
          needs[at].1.sort ()
          grew := true
    | !grew =
      break
  needs.retain (\n -> !n.1.is_empty ())
  reaches.retain (\r -> !r.effects.is_empty ())
  needs

wanted_by : &str -> &[Operation] -> &[(String, Vec String)] -> Vec String
wanted_by name operations needs =
  | operations.iter ().find (\o -> o.name == name) is Some op = vec! \-> op.effect.clone ()
  | needs.iter ().find (\n -> n.0 == name) is Some held       = held.1.clone ()
  | _                                                         = Vec::new ()

supplier : &[Handler] -> Span -> &str -> Option Span
supplier handlers at effect =
  mut best : Option Span = None
  mut it = handlers.iter ()
  loop
    Some h = it.next () else break
    | h.supplies at effect && best.is_none_or (\b -> b.0 < h.binder.0) =
      best := Some h.binder
  best
```

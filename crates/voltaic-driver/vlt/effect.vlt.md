# Threading capabilities

A user-declared effect is a capability: a function that performs the effect's
operations takes a handler value, and a call of such a function passes one on. None of
that is written in the source. This pass writes it, from what Lattice found: which
functions need which effects, where handlers are installed, and which calls reach an
effect. [doc 114, User-Declared Effects](<../../../docs/114 - 116 - User-Declared Effects.md>) is the design.

`Supply` is where one call gets its capability from, and `Access` how it is held there:
as the caller's own parameter, as a local bound by a handler block, as a place, or
already borrowed.

```voltaic
import std.cell.RefCell

import voltaic_ast.{Block, Expr, FnDecl, Ident, Item, Param, Pattern, Program, Span, TypeExpr, UnaryOp}
import voltaic_diag.Code
import voltaic_lattice.{Capabilities, Reach}

import crate.annotate.Unresolved
import crate.visit.Pass

@derive Debug Clone Copy PartialEq Eq
data Access
  = Parameter
  | Local
  | Place
  | Borrowed

@derive Debug Clone PartialEq Eq
data Supply
  effect String
  access Access
  name   String
  binder (Option Span)
```

`Plan` is the walk's state: Lattice's findings, the effects the current function needs,
its name, the handler bindings that turned out to be used uniquely, the reaches a call
site accounted for, and the refusals.

```voltaic
@derive Debug PartialEq Eq
pub data Plan
  pub found   Capabilities
  pub own     (RefCell (Vec String))
  pub context (RefCell String)
  pub unique  (RefCell (Vec Span))
  pub claimed (RefCell (Vec Span))
  pub open    (RefCell (Vec Unresolved))
```

`thread` walks every item, rewriting calls, and then gives each function a parameter
for every effect it needs. A reach that no call site claimed is an operation used as a
value, which is refused.

```voltaic
pub(crate) thread : &mut Program -> &Capabilities -> Vec Unresolved
thread program found =
  | found.operations.is_empty! and found.handlers.is_empty! = Vec.new!
  | _                                                       =
    plan = Plan
      found: found.clone!
      own: RefCell.new $ Vec.new!
      context: RefCell.new $ String.new!
      unique: RefCell.new $ Vec.new!
      claimed: RefCell.new $ Vec.new!
      open: RefCell.new $ handler_problems found
    it = program.items.iter_mut!
    loop
      Some item = it.next! else break
      | item is Item.Fn f =
        *plan.own.borrow_mut! = own_of f found
        *plan.context.borrow_mut! = f.name.text.clone!
        crate.visit.rewrite_fn f (Pass.Effect $ &plan)
      | _                 =
        *plan.own.borrow_mut! = Vec.new!
        *plan.context.borrow_mut! = String.new!
        crate.visit.rewrite_item item (Pass.Effect $ &plan)
    it = program.items.iter_mut!
    loop
      Some item = it.next! else break
      | item is Item.Fn f =
        needs = own_of f found
        takes f needs.as_slice! found
    claimed = plan.claimed.into_inner!
    open    = plan.open.into_inner!
    it = found.reaches.iter!
    loop
      Some reach = it.next! else break
      | not claimed.contains (&reach.span) = open.push (value_use reach)
    open.sort_by_key (u -> u.span)
    open
```

`own_of` lists the effects a function needs, `capability_name` names the parameter that
carries one, and `takes` adds those parameters to a signature and to every clause.

```voltaic
own_of : &FnDecl -> &Capabilities -> Vec String
own_of f found =
  | f.owner.is_some! or f.member or f.name.text == "main" = Vec.new!
  | _                                                     = found.needs_of (&f.name.text)

pub capability_name : &str -> String
capability_name effect =
  out = String.from "__vlt_"
  it = effect.chars!.enumerate!
  loop
    Some pair = it.next! else break
    | pair.1.is_uppercase! and pair.0 > 0 = out.push '_'
    out.extend pair.1.to_lowercase!
  out

handler_name : &Capabilities -> Span -> String
handler_name found at =
  index = (found.handlers.iter!.position (h -> h.binder == at)).unwrap_or 0
  format "__vlt_with_{index}"

takes : &mut FnDecl -> &[String] -> &Capabilities -> ()
takes f needs found =
  at = f.name.span
  it = needs.iter!
  loop
    Some effect = it.next! else break
    named = capability_name effect
    mark =
      | found.unique effect = "&mut "
      | _                   = "&"
    f.sig.params.push (Param
      name: Ident text: named.clone! span: at
      ty: Some $ TypeExpr text: (format "{mark}impl {effect}") span: at
      span: at)
    each = f.clauses.iter_mut!
    loop
      Some clause = each.next! else break
      clause.patterns.push (Pattern.Binding $ Ident text: named.clone! span: at)
```

`effect_site` is the hook for [`visit`](visit.vlt.md). A call of an operation becomes a
method call on the supplied handler. A call of a function that needs effects gets one
more argument per effect. A block that installs handlers is closed by `close`, which
binds each handler value at the top of the block.

```voltaic
pub(crate) effect_site : &mut Expr -> &Plan -> ()
effect_site e plan = 'done
  | e is Expr.Block { body, .. } and body.handler!.is_some! =
    close body plan
    ()
  | _                                                       =
    Expr::Call {
      callee,
      args,
      span,
      ..
    } = e else break 'done ()
    | callee.as_ref! is Expr.Ident name =
      | plan.found.reach_at name.span is Some reach =
        called = name.clone!
        at     = *span
        plan.claimed.borrow_mut!.push reach.span
        mut supplied = Vec.new!
        it = reach.effects.iter!
        loop
          Some pair = it.next! else break
          Some supply = supply_of plan (&pair.0) pair.1 $ &called else break 'done ()
          supplied.push supply
        | plan.found.operation (&called.text) is Some op =
          | supplied.first! is Some supply =
            | plan.found.unique (&op.effect) and supply.access == Access.Local and &supply.binder is Some binder = plan.unique.borrow_mut!.push (*binder)
            kept =
              | args.as_slice! is [Expr.Unit { .. }] = Vec.new!
              | _                                    = args.clone!
            *e = Expr.Dot
              recv: Box.new $ named_expr (&supply.name) called.span
              name: called
              args: kept
              span: at
            ()
          | _                              = ()
        | _                                              =
          | args.as_slice! is [Expr.Unit { .. }] = args.clear!
          it1 = supplied.iter!
          loop
            Some supply = it1.next! else break
            args.push (passed plan supply called.span)
          ()
        ()
      | _                                           = ()
      ()
    | _                                 = ()
    ()

close : &mut Block -> &Plan -> ()
close body plan =
  | body.handler! is Some bound =
    | &bound.pattern is Pattern.Binding binder =
      at = binder.span
      | (plan.found.handler_at at).is_some_and (h -> h.place.is_some!) =
        _ = body.stmts.remove 0
        ()
      | _                                                              =
        unique = plan.unique.borrow!.contains (&at)
        | &mut body.stmts[0].expr is Expr.Binding held =
          held.pattern = Pattern.Binding $ Ident text: (handler_name (&plan.found) at) span: at
          held.is_mut = unique
          ()
        | _                                            = ()
        ()
      ()
    | _                                        = ()
    ()
  | _                           = ()
```

`supply_of` finds the capability for one effect at one call: the innermost enclosing
handler, or else the caller's own parameter. With neither, the call is refused as
unhandled. `passed` builds the argument, borrowing as the access requires.

```voltaic
supply_of : &Plan -> &str -> Option Span -> &Ident -> Option Supply
supply_of plan effect supplier called =
  | supplier is Some binder =
    borrowed = (plan.found.handler_at binder).is_some_and (h -> h.borrowed)
    place    = (plan.found.handler_at binder).and_then (h -> h.place.clone!)
    access =
      | place.is_some! and borrowed = Access.Borrowed
      | place.is_some!              = Access.Place
      | _                           = Access.Local
    name =
      | &place is Some held = held.clone!
      | _                   = handler_name (&plan.found) binder
    Some (Supply effect: effect.to_string! access: access name: name binder: (Some binder))
  | _                       =
    | plan.own.borrow!.iter!.any (o -> o == effect) = Some (Supply
      effect: effect.to_string!
      access: Access.Parameter
      name: capability_name effect
      binder: None)
    | _                                             =
      plan.open.borrow_mut!.push (unhandled plan effect called)
      None

passed : &Plan -> &Supply -> Span -> Expr
passed plan supply at =
  unique = plan.found.unique (&supply.effect)
  base   = named_expr (&supply.name) at
  | supply.access == Access.Parameter and not unique                      = base
  | supply.access == Access.Parameter or supply.access == Access.Borrowed = refer unique (unary UnaryOp.Deref base at) at
  | _                                                                     =
    | unique and supply.access == Access.Local and &supply.binder is Some binder = plan.unique.borrow_mut!.push (*binder)
    refer unique base at

refer : bool -> Expr -> Span -> Expr
refer unique inner at =
  | unique = unary UnaryOp.RefMut inner at
  | _      = unary UnaryOp.Ref inner at

unary : UnaryOp -> Expr -> Span -> Expr
unary op operand at = Expr.Unary
  op: op
  operand: Box.new operand
  span: at

named_expr : &str -> Span -> Expr
named_expr name at = Expr.Ident $ Ident text: name.to_string! span: at
```

The refusals: a handler block that is malformed, an effect nothing handles, and an
operation used as a value.

```voltaic
handler_problems : &Capabilities -> Vec Unresolved
handler_problems found =
  open = Vec.new!
  it = found.handlers.iter!
  loop
    Some h = it.next! else break
    | &h.handled is None                               = open.push (Unresolved
      name: "a handler supplies the effects its type has instances of, so Lattice must know the type: write the handler as a value whose type it can tell, such as a constructor, a record, or a local bound with a written type (#135).".to_string!
      shown: "Lattice cannot tell the type of this handler".to_string!
      span: h.binder
      code: Code.HandlerShape
      related: Vec.new!)
    | &h.handled is Some named and h.effects.is_empty! = open.push (Unresolved
      name: format "an effect is a `class` whose members take `&Self` or `&mut Self`, and a handler is a value of a type with an instance of one. Write the instance for `{named}`, as in `log (h {named}) message = …` (#135)."
      shown: format "`{named}` has an instance of no effect, so this `with` handles nothing"
      span: h.binder
      code: Code.HandlerShape
      related: Vec.new!)
    | _                                                = ()
  open

unhandled : &Plan -> &str -> &Ident -> Unresolved
unhandled plan effect called =
  context = plan.context.borrow!.clone!
  help =
    | context == "main" = format "`main` takes no parameters, so no capability can be passed to it. Run this code under a handler: `with h`, then the code indented below it, where `h` is a value of a type with a `{effect}` instance (#135)."
    | _                 = format "a capability is threaded through top-level functions only, and this code is not in one: a member, a test and a constant take no capability. Run it under a handler, `with h` and the code indented below it, where `h` is a value of a type with a `{effect}` instance (#135)."
  Unresolved
    name: help
    shown: format "`{called.text}` needs `{effect}`, and nothing here handles it"
    span: called.span
    code: Code.UnhandledEffect
    related: Vec.new!

value_use : &Reach -> Unresolved
value_use reach =
  needed : Vec String = (reach.effects.iter!.map (pair -> format "`{pair.0}`")).collect!
  Unresolved
    name: format "a capability is passed at a call, so a function that needs one is called, never passed as a value. Wrap it in a lambda that calls it, as in `\\x -> {reach.name} x`: the lambda's call is threaded like any other (#135)."
    shown: format "`{reach.name}` needs {(.join ", " (.as_slice needed))}, so it must be called here, not used as a value"
    span: reach.span
    code: Code.UnhandledEffect
    related: Vec.new!
```

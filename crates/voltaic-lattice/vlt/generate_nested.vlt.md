# Constraint generation for nested forms

The half of constraint generation that `generate`'s `expr_shape` hands over to: `?`, record
construction, tuples, `do` blocks, statements and bindings, and, in the deep scope, every
compound form. Each function returns the type of its expression and adds the obligations
the solver needs to settle it
([doc 92 §10.9](<../../../docs/92 - 94 - The Lattice Crate.md#109-constraint-generation-and-the-corpus-2026-11-14>)).

```voltaic
@!voltaic::propagate

import voltaic_ast::{Block, ConditionOperand, Expr, Item, Pattern, Qualifier, Section, Span, StrInterpPart}

import crate::annotation
import crate::constraint::Obligation
import crate::generate::{block_type, expr_type, one, plain_statement}
import crate::query::Site
import crate::reason::Reason
import crate::scope::{Scope, bind_pattern, lookup}
import crate::store::Store
import crate::ty::Ty
import crate::variant::record_of
```

`tried_type` types `x?`. The result is a fresh hole, with two `Payload` obligations: one
reading it as the value of a `Result` and one as the value of an `Option`, of which the
solver keeps the one whose shape matches.

```voltaic
pub(crate) tried_type : &Expr -> Span -> &mut Store -> &Scope -> Ty
tried_type inner span store env =
  seen   = expr_type inner store env
  result = store.fresh_hole ()
  value  = store.fresh_hole ()
  error  = store.fresh_hole ()
  some   = store.fresh_hole ()
  store.require (Obligation::Payload {
    recv = seen.clone (),
    shape = Ty::applied "Result" (vec! \-> value.clone () \-> error),
    field = value,
    result = result.clone (),
  }) span Reason::PayloadOf
  store.require (Obligation::Payload {
    recv = seen,
    shape = Ty::applied "Option" (vec! \-> some.clone ()),
    field = some,
    result = result.clone (),
  }) span Reason::PayloadOf
  result
```

`record_type` types a record construction. When the head names a constructor, it
instantiates the constructor's record, records the construction site, unifies each field's
value with its declared type and a spread base with the whole. Otherwise each field becomes
a `Member` obligation on the head's type. `field_type` types one field, a punned field by
looking its name up, and `constructor_path` reads a head as a capitalised path.

```voltaic
pub(crate) record_type : &Expr -> &[voltaic_ast::FieldInit] -> Option (&Expr) -> Span -> &mut Store -> &Scope -> Option Ty
record_type head fields base span store env =
  | constructor_path head is Some path =
    held = record_of (env.variants.as_slice ()) path
    labels = held.labels.clone ().unwrap_or_default ()
    (shape, variables) = held.instantiate store
    store.record span (shape.clone ())
    mut it = fields.iter ()
    loop
      Some field = it.next () else break
      value = field_type field store env
      | labels.iter ().position (\l -> l == &field.name.text) is Some at =
        declared = crate::scheme::wrapped (&held.fields[at]) (variables.as_slice ()) store
        | crate::scheme::applies_hole $ &declared =
          continue
        store.require (Obligation::Unify {
          left = value,
          right = declared,
        }) field.span Reason::FieldValue
    | base is Some spread =
      seen = expr_type spread store env
      store.require (Obligation::Unify {
        left = seen,
        right = shape.clone (),
      }) span Reason::FieldValue
    return Some shape

  | base.is_some () =
    return None
  seen = expr_type head store env
  mut it = fields.iter ()
  loop
    Some field = it.next () else break
    value = field_type field store env
    store.require (Obligation::Member {
      recv = seen.clone (),
      name = field.name.text.clone (),
      args = Vec::new (),
      result = value,
    }) field.span Reason::FieldValue
  Some seen

field_type : &voltaic_ast::FieldInit -> &mut Store -> &Scope -> Ty
field_type field store env =
  | field.value.as_ref () is Some held =
    return expr_type held store env
  lookup (&field.name.text) field.name.span store env

constructor_path : &Expr -> Option (&str)
constructor_path head =
  text =
    | head is Expr::Ident name        = name.text.as_str ()
    | head is Expr::Path { text, .. } = text.as_str ()
    | _                               =
      return None
  last = (text.rsplit "::").next ()
  | last.chars ().next ().is_some_and char::is_uppercase =
    return Some text
  None
```

`tuple_type` builds a tuple of the items' types, the unit when there are none, and
`holds_do` recognises a `do` block.

```voltaic
pub(crate) tuple_type : &[Expr] -> &mut Store -> &Scope -> Ty
tuple_type items store env =
  | items.is_empty () =
    return Ty::unit ()
  mut parts = Vec::new ()
  mut it = items.iter ()
  loop
    Some item = it.next () else break
    parts.push (expr_type item store env)
  Ty::tuple parts

pub(crate) holds_do : &Expr -> bool
holds_do (Expr::Do { .. }) = true
holds_do _ = false
```

`do_type` types a `do` block over a fresh constructor variable `m`, recording the site for
specialisation. Each `<-` statement unifies its value with `m` applied to a fresh element
and binds the pattern to the element; the last statement has the type of the whole.

```voltaic
pub(crate) do_type : &Block -> Span -> &mut Store -> &Scope -> Ty
do_type body span store env =
  m = store.fresh ()
  store.site span (Ty::hole m)
  whole     = Ty::apply m (vec! \-> store.fresh_hole ())
  mut inner = env.within body.span
  count     = body.stmts.len ()
  mut it = body.stmts.iter ().enumerate ()
  loop
    Some pair = it.next () else break
    | &pair.1.expr is Expr::Await { pattern, value, span, .. } =
      element = store.fresh_hole ()
      seen    = expr_type value store $ &inner
      store.require (Obligation::Unify {
        left = seen,
        right = Ty::apply m (vec! \-> element.clone ()),
      }) (*span) Reason::Discharged
      | pattern is Some (Pattern::Binding name) = inner.bind name element Site::Matched store
      | inner.deep && pattern is Some held      = bind_pattern held element store (&mut inner)
    | _                                                        =
      seen =
        | inner.deep = statement_type (&pair.1.expr) store $ &mut inner
        | _          = plain_statement (&pair.1.expr) store $ &mut inner
      | pair.0 + 1 == count = store.require (Obligation::Unify {
        left = seen,
        right = whole.clone (),
      }) pair.1.span Reason::EquationBody
  whole
```

`deep_block` and `statement_type` type a block in the deep scope: a draw, an awaited pattern
and a local function each bind their names, and a local function is generated with `one`.
`bind_statement` types a binding, unifying it with its written type, typing its `else`
block, and binding its pattern. `condition_scope` types a condition and binds the names its
patterns introduce.

```voltaic
pub(crate) deep_block : &Block -> &mut Store -> &Scope -> Ty
deep_block block store env =
  mut inner = env.within block.span
  mut last  = Ty::unit ()
  mut it = block.stmts.iter ()
  loop
    Some stmt = it.next () else break
    last := statement_type (&stmt.expr) store $ &mut inner
  crate::generate::tail_type block last

pub(crate) statement_type : &Expr -> &mut Store -> &mut Scope -> Ty
statement_type e store env =
  | e is Expr::Binding b                    = bind_statement b store env
  | e is Expr::Draw { name, value, .. }     =
    _    = expr_type value store env
    held = store.fresh_hole ()
    env.bind name held Site::Matched store
    store.fresh_hole ()
  | e is Expr::Await { pattern, value, .. } =
    _ = expr_type value store env
    | pattern is Some held =
      fresh = store.fresh_hole ()
      bind_pattern held fresh store env
    store.fresh_hole ()
  | e is Expr::Item { item, .. }            =
    | item.as_ref () is Item::Fn f && f.sig.generics.is_empty () =
      local = one f None store env $ &[]
      env.values.push (f.name.text.clone (), local.ty)
    store.fresh_hole ()
  | _                                       = expr_type e store env

pub(crate) bind_statement : &voltaic_ast::Binding -> &mut Store -> &mut Scope -> Ty
bind_statement b store env =
  seen = expr_type (&b.value) store env
  bound =
    | b.ty.as_ref () is Some written =
      declared = annotation::read written
      store.require (Obligation::Unify {
        left = seen,
        right = declared.clone (),
      }) b.span Reason::Ascribed
      declared
    | _                              = seen
  | b.r#otherwise.as_ref () is Some other =
    _ = block_type other store env
  bind_pattern (&b.pattern) bound store env
  store.let_bound b
  store.fresh_hole ()

pub(crate) condition_scope : &voltaic_ast::Condition -> &mut Store -> &mut Scope -> ()
condition_scope condition store env =
  mut it = condition.operands.iter ()
  loop
    Some operand = it.next () else break
    | operand is ConditionOperand::Expr held                   =
      _ = expr_type held store env
      ()
    | operand is ConditionOperand::Pattern { pattern, source } =
      seen = expr_type source store env
      bind_pattern pattern seen store env
  ()
```

`widened` lists the forms that `deeper` types. `deeper` types each one: `if`, `case` and a
guard ladder unify their branches into one result in a scope that sees each branch's
bindings; a lambda binds its parameters; a method call becomes a `Member` obligation; a
comprehension draws each source's element through an `Element` obligation; and `over`
walks its selector as a chain of `Member` obligations to the field it updates. Forms whose
type the deep scope does not need still have their parts typed, so their constraints
reach the store.

```voltaic
pub(crate) widened : &Expr -> bool
widened (Expr::If { .. } or Expr::Case { .. } or Expr::Ladder { .. } or Expr::StrInterp { .. } or Expr::Lambda { .. } or Expr::Dot { .. } or Expr::MacroCall { .. } or Expr::Tuple { .. } or Expr::List { .. } or Expr::Record { .. } or Expr::Try { .. } or Expr::Unary { .. } or Expr::Index { .. } or Expr::UserBinary { .. } or Expr::ArrayRepeat { .. } or Expr::Return { .. } or Expr::Break { .. } or Expr::For { .. } or Expr::Loop { .. } or Expr::AsyncBlock { .. } or Expr::UnsafeBlock { .. } or Expr::TryBlock { .. } or Expr::BindBlock { .. } or Expr::Comprehension { .. } or Expr::Over { .. } or Expr::Section { .. }) = true
widened (Expr::Call { callee, args, .. }) = is_method_ref callee && !args.is_empty ()
widened _ = false

pub(crate) deeper : &Expr -> &mut Store -> &Scope -> Ty
deeper e store env =
  | e is Expr::If { condition, then_block, r#otherwise, span }                                                                                                     =
    mut inner = env.within then_block.span
    condition_scope condition store $ &mut inner
    taken = block_type then_block store $ &inner
    | (*r#otherwise).as_ref () is Some other =
      skipped = block_type other store env
      store.require (Obligation::Unify {
        left = taken.clone (),
        right = skipped,
      }) (*span) Reason::EquationBody
    taken
  | e is Expr::Case { scrutinee, arms, .. }                                                                                                                        =
    seen   = expr_type scrutinee store env
    result = store.fresh_hole ()
    mut it = arms.iter ()
    loop
      Some arm = it.next () else break
      mut inner = env.within arm.span
      bind_pattern (&arm.pattern) (seen.clone ()) store (&mut inner)
      | arm.r#guard.as_ref () is Some held = condition_scope held store $ &mut inner
      found = expr_type (&arm.body) store $ &inner
      store.require (Obligation::Unify {
        left = result.clone (),
        right = found,
      }) arm.span Reason::EquationBody
    result
  | e is Expr::Ladder { rows, .. }                                                                                                                                 =
    result = store.fresh_hole ()
    mut it = rows.iter ()
    loop
      Some row = it.next () else break
      mut inner = env.within row.span
      | row.condition.as_ref () is Some held = condition_scope held store $ &mut inner
      found = block_type (&row.body) store $ &inner
      store.require (Obligation::Unify {
        left = result.clone (),
        right = found,
      }) row.span Reason::EquationBody
    result
  | e is Expr::StrInterp { parts, .. }                                                                                                                             =
    mut it = parts.iter ()
    loop
      Some part = it.next () else break
      | part is StrInterpPart::Interp { expr, .. } =
        _ = expr_type expr store env
    Ty::named "String"
  | e is Expr::Lambda { params, body, span, .. }                                                                                                                   =
    mut inner = env.within $ *span
    mut it = params.iter ()
    loop
      Some p = it.next () else break
      seen =
        | p.ty.as_ref () is Some written = annotation::read written
        | _                              = store.fresh_hole ()
      inner.bind (&p.name) seen Site::Parameter store
    _ = expr_type body store $ &inner
    store.fresh_hole ()
  | e is Expr::Dot { recv, name, args, span }                                                                                                                      =
    typed = arguments (args.as_slice ()) true store env
    called_method (&name.text) recv typed (*span) store env
  | e is Expr::Call { callee, args, span, .. }                                                                                                                     =
    mut typed = Vec::new ()
    mut it = args.iter ().take (args.len () - 1)
    loop
      Some a = it.next () else break
      typed.push (argument_type a store env)
    method_result callee (args.as_slice ()) (without_unit typed) (*span) store env
  | e is Expr::MacroCall { name, args, .. }                                                                                                                        = crate::typed_macro::macro_type name (args.as_slice ()) store env
  | e is Expr::Tuple { items, .. }                                                                                                                                 = tuple_type (items.as_slice ()) store env
  | e is Expr::List { items, .. }                                                                                                                                  = each (items.as_slice ()) store env
  | e is Expr::Record { head, fields, base, span }                                                                                                                 =
    | record_type head (fields.as_slice ()) (base.as_deref ()) (*span) store env is Some typed =
      return typed
    mut it = fields.iter ()
    loop
      Some field = it.next () else break
      | field.value.as_ref () is Some held =
        _ = expr_type held store env
    | (*base).as_ref () is Some held =
      _ = expr_type held store env
    store.fresh_hole ()
  | e is Expr::Try { inner, span }                                                                                                                                 = tried_type inner (*span) store env
  | e is Expr::Unary { op, operand, .. }                                                                                                                           =
    inner = expr_type operand store env
    | env.borrows && *op == voltaic_ast::UnaryOp::Ref    = Ty::applied "&" (vec! \-> inner)
    | env.borrows && *op == voltaic_ast::UnaryOp::RefMut = Ty::applied "&mut" (vec! \-> inner)
    | _                                                  = crate::ranged::negated e store
  | e is Expr::Index { recv, index, .. }                                                                                                                           =
    _ = expr_type recv store env
    _ = expr_type index store env
    store.fresh_hole ()
  | e is Expr::UserBinary { lhs, rhs, .. }                                                                                                                         =
    _ = expr_type lhs store env
    _ = expr_type rhs store env
    store.fresh_hole ()
  | e is Expr::ArrayRepeat { value, count, .. }                                                                                                                    =
    _ = expr_type value store env
    _ = expr_type count store env
    store.fresh_hole ()
  | e is Expr::BinaryBuild { fields, tail, .. }                                                                                                                    =
    mut it = fields.iter ()
    loop
      Some field = it.next () else break
      _ = expr_type (&field.value) store env
    | tail is Some rest =
      _ = expr_type rest store env
      return Ty::applied "Vec" (vec! \-> Ty::named "u8")
    store.fresh_hole ()
  | e is Expr::Return { value, .. } or Expr::Break { value, .. }                                                                                                   =
    | (*value).as_ref () is Some held =
      _ = expr_type held store env
    store.fresh_hole ()
  | e is Expr::For { binder, source, body, .. }                                                                                                                    =
    _         = expr_type source store env
    mut inner = env.within body.span
    held      = store.fresh_hole ()
    inner.bind binder held Site::Matched store
    _ = block_type body store $ &inner
    Ty::unit ()
  | e is Expr::Loop { body, .. } or Expr::AsyncBlock { body, .. } or Expr::UnsafeBlock { body, .. } or Expr::TryBlock { body, .. } or Expr::BindBlock { body, .. } =
    _ = block_type body store env
    store.fresh_hole ()
  | e is Expr::Comprehension { element, qualifiers, span, .. }                                                                                                     =
    mut inner = env.within $ *span
    mut it = qualifiers.iter ()
    loop
      Some q = it.next () else break
      | q is Qualifier::Draw { pattern, source } =
        collection = expr_type source store $ &inner
        held       = store.fresh_hole ()
        store.require (Obligation::Element {
          collection,
          element = held.clone (),
        }) (pattern.span ()) Reason::ElementOf
        bind_pattern pattern held store (&mut inner)
      | q is Qualifier::Guard held               =
        _ = expr_type held store $ &inner
        ()
    _ = expr_type element store $ &inner
    store.fresh_hole ()
  | e is Expr::Over { selector, function, place, .. }                                                                                                              =
    mut field = expr_type place store env
    mut it = selector.iter ()
    loop
      Some name = it.next () else break
      result = store.fresh_hole ()
      store.require (Obligation::Member {
        recv = field,
        name = name.text.clone (),
        args = Vec::new (),
        result = result.clone (),
      }) name.span Reason::FieldAccess
      field := result
    over_function function field store env
    Ty::unit ()
  | e is Expr::Section { section, .. }                                                                                                                             =
    | section is Section::Right { operand, .. } or Section::Left { operand, .. } =
      _ = expr_type operand store env
      ()
    | section is Section::Field _                                                = ()
    store.fresh_hole ()
  | _                                                                                                                                                              = store.fresh_hole ()
```

`over_function` binds the parameter of `over`'s function to the field's type.
`method_result` and `called_method` type a method call through a `Member` obligation on the
receiver, carrying the types of its arguments. `arguments` types those, a lambda as the
arrow from its parameters to its body (`argument_type`), so a dependency's member scheme can
read a closure's result
([doc 112 §14](<../../../docs/112 - 114 - Dependency Signatures.md#14-member-schemes-deref-and-the-default-std-import-623-2026-12-23>));
in the deep scope it takes the same holes `each` and the lambda's own arm would, and elsewhere no trailing one (`trailing`), so no other type moves.
`without_unit` drops the `()` of a call with no argument. `is_method_ref` recognises a
method reference, `each` types every item of a list, and `str_ref` is `&str`.

```voltaic
over_function : &Expr -> Ty -> &mut Store -> &Scope -> ()
over_function function field store env =
  | function is Expr::Paren { inner, .. }                                     = over_function inner field store env
  | function is Expr::Lambda { params, body, span, .. } && params.len () == 1 =
    mut inner = env.within $ *span
    | params[0].ty.as_ref () is Some written = store.require (Obligation::Unify {
      left = field.clone (),
      right = annotation::read written,
    }) params[0].span Reason::Ascribed
    inner.bind (&params[0].name) field Site::Parameter store
    _ = expr_type body store $ &inner
    ()
  | _                                                                         =
    _ = expr_type function store env
    ()

pub(crate) method_result : &Expr -> &[Expr] -> Vec Ty -> voltaic_ast::Span -> &mut Store -> &Scope -> Ty
method_result callee args typed span store env =
  | callee is Expr::MethodRef { name, .. } && args.last () is Some recv = called_method (&name.text) recv typed span store env
  | _                                                                   = store.fresh_hole ()

pub(crate) called_method : &str -> &Expr -> Vec Ty -> voltaic_ast::Span -> &mut Store -> &Scope -> Ty
called_method name recv args span store env =
  owner  = expr_type recv store env
  result = store.fresh_hole ()
  store.require (Obligation::Member {
    recv = owner,
    name = name.to_string (),
    args,
    result = result.clone (),
  }) span Reason::MethodCall
  result

pub(crate) arguments : &[Expr] -> bool -> &mut Store -> &Scope -> Vec Ty
arguments items trailing store env =
  mut found = Vec::new ()
  mut it = items.iter ()
  loop
    Some item = it.next () else break
    found.push (argument_type item store env)
  | trailing =
    _hole = store.fresh_hole ()
  without_unit found

argument_type : &Expr -> &mut Store -> &Scope -> Ty
argument_type e store env =
  | e is Expr::Paren { inner, .. } && inner.as_ref () is Expr::Lambda { .. } =
    pair = typed_lambda inner store env
    store.typed (e.span ()) (pair.1.clone ())
    pair.0
  | e is Expr::Lambda { .. }                                                 = (typed_lambda e store env).0
  | _                                                                        = expr_type e store env

typed_lambda : &Expr -> &mut Store -> &Scope -> (Ty, Ty)
typed_lambda e store env =
  Expr::Lambda {
    params,
    body,
    span,
    ..
  } = e else return (store.fresh_hole (), store.fresh_hole ())
  mut inner = env.within $ *span
  mut seen  = Vec::new ()
  mut it = params.iter ()
  loop
    Some p = it.next () else break
    held =
      | p.ty.as_ref () is Some written = annotation::read written
      | _                              = store.fresh_hole ()
    inner.bind (&p.name) (held.clone ()) Site::Parameter store
    seen.push held
  mut arrow = expr_type body store $ &inner
  trailing  = store.fresh_hole ()
  store.typed (e.span ()) (trailing.clone ())
  mut it1 = seen.into_iter ().rev ()
  loop
    Some p = it1.next () else break
    arrow := Ty::arrow p arrow
  (arrow, trailing)

without_unit : Vec Ty -> Vec Ty
without_unit found =
  | found.len () == 1 && found[0] == Ty::unit () = Vec::new ()
  | _                                            = found

pub(crate) is_method_ref : &Expr -> bool
is_method_ref (Expr::MethodRef { .. }) = true
is_method_ref _ = false

each : &[Expr] -> &mut Store -> &Scope -> Ty
each items store env =
  mut it = items.iter ()
  loop
    Some item = it.next () else break
    _ = expr_type item store env
  store.fresh_hole ()

pub(crate) str_ref : Ty
str_ref = Ty::applied "&" (vec! \-> Ty::named "str")
```

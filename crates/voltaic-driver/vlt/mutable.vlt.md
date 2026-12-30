# Bindings a closure, a handler or an array makes `mut`

The sources of #518's inference that [`borrow`](borrow.vlt.md)'s `mutable_bindings` reads
beside a binding's own mutating uses.

`called_closures` is the sixth source of doc 141 §4.2 seen from the other side: a binding
whose value is a closure that mutates a capture holds an `FnMut`, and calling it needs the
binding `mut`. A call with a hole, `.insert "a" _ (&mut counts)`, is such a closure too
(`holed`), whose every name is a capture. `lent_handlers` adds the `let` of a local
lent to a `do` block as the handler of an effect whose operations take `&mut Self`, which
[`effect`](effect.vlt.md) passes as `&mut` (#788). `mutates_capture` asks the first, by the test a binding's own uses get
(`mutates_outside`), and `calls_binder` whether a call's callee is
the binding; [`borrow`](borrow.vlt.md)'s `bindings_of` lists the program's bindings of a plain name as `bound`
records them.

Lattice gives an array literal no type, so a binding of one would never be judged.
`arrays_of` lists the `let`s whose value is an array literal, or `.to_vec` of one
(`array_site`, `owned_literal`), and `borrow`'s `binding_reached` reads such a binding as a `Vec`
when Lattice left it unsettled: an array and a `Vec` share the slice methods that take
`&mut self`, and both hold a value an index write needs `mut` for (#788).

```voltaic
import std.cell.RefCell

import voltaic_ast.Span

import crate.visit.Pass

pub(crate) called_closures : &Program -> &voltaic_lattice.Query -> Vec Span
called_closures program query =
  mut closures = crate.borrow.closures_of program
  calls        = crate.borrow.calls_of program
  closures.extend (calls.iter!.filter (c -> holed c)).cloned!
  found = Vec.new!
  it = (crate.borrow.bindings_of program).into_iter!
  loop
    Some held = it.next! else break
    value = held.2
    | not held.3 and closures.iter!.any (c -> c.span!.0 <= value.0 + 1 and value.1 <= c.span!.1 + 1 and crate.borrow.within c.span! value and mutates_capture c query) and calls.iter!.any (call -> calls_binder call held.1 query) = found.push held.1
  found

mutates_capture : &Expr -> &voltaic_lattice.Query -> bool
mutates_capture closure query =
  | closure is Expr.Lambda { body, span, .. } = (voltaic_lattice.mutations_in body).iter!.any (m -> mutates_outside m (*span) query)
  | holed closure                             = (voltaic_lattice.mutations_in closure).iter!.any (m -> mutates_outside m closure.span! query)
  | _                                         = false

pub(crate) lent_handlers : &voltaic_lattice.Capabilities -> &voltaic_lattice.Query -> Vec Span
lent_handlers capabilities query =
  found = Vec.new!
  it = capabilities.handlers.iter!
  loop
    Some handler = it.next! else break
    lends = not handler.borrowed and capabilities.reaches.iter!.any (r -> r.effects.iter!.any (p -> p.1 == Some handler.binder and capabilities.unique (&p.0)))
    | &handler.place is Some name and lends =
      held = (query.report.store.locals!.iter!.filter (l -> l.name == *name and l.site == voltaic_lattice.Site.Let and l.reaches handler.binder.0)).min_by_key (l -> (l.visible.1 - l.visible.0, usize.MAX - l.span.0))
      | held is Some local and not found.contains (&local.span) = found.push local.span
  found

holed : &Expr -> bool
holed e =
  | e is Expr.Call { args, .. }      = args.iter!.any hole_argument
  | e is Expr.Dot { recv, args, .. } = hole_argument recv or args.iter!.any hole_argument
  | _                                = false

hole_argument : &Expr -> bool
hole_argument (Expr.Ident i) = i.text == "_"
hole_argument _ = false

mutates_outside : &voltaic_lattice.Mutation -> Span -> &voltaic_lattice.Query -> bool
mutates_outside used closure query =
  | crate.capture.binder_at (&used.name) used.at.0 closure query is Some binder =
    | query.type_at binder.span.0 is Some typing = used.touch != voltaic_lattice.Touch.Named and crate.borrow.needs_mut used (&typing.ty) query
    | _                                          = false
  | _                                                                           = false

calls_binder : &Expr -> Span -> &voltaic_lattice.Query -> bool
calls_binder call binder query =
  | call is Expr.Call { callee, .. } and callee.as_ref! is Expr.Ident id = (crate.borrow.reached_by id query).is_some_and (l -> l.span == binder)
  | _                                                                    = false

pub(crate) arrays_of : &Program -> Vec Span
arrays_of program =
  copy  = program.clone!
  found = RefCell.new $ Vec.new!
  crate.visit.rewrite_program (&mut copy) (Pass.Arrays $ &found)
  found.into_inner!

pub(crate) array_site : &Expr -> &RefCell (Vec Span) -> ()
array_site e found =
  | e is Expr.Binding b and &b.pattern is Pattern.Binding name and owned_literal (&b.value) = found.borrow_mut!.push name.span

owned_literal : &Expr -> bool
owned_literal e =
  | e is Expr.List { .. } or Expr.ArrayRepeat { .. }           = true
  | e is Expr.Paren { inner, .. }                              = owned_literal inner
  | e is Expr.Dot { recv, name, .. } and name.text == "to_vec" = owned_literal recv
  | _                                                          = false
```

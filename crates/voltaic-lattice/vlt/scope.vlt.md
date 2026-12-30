# Scopes

Constraint generation keeps a `Scope` as it walks a body: what each name in reach stands
for. A lookup through it answers a type, instantiating a generic definition's scheme
afresh at each use, and records the use in the store so queries can find it later
([doc 92 Leaf 3](<../../../docs/92 - 94 - The Lattice Crate.md#leaf-3--unification-generalisation-instantiation>)).

```voltaic
import voltaic_ast.{Expr, Ident, Pattern, Span, StrInterpPart}

import crate.constraint.Obligation
import crate.query.Site
import crate.reason.Reason
import crate.scheme.quantified
import crate.store.{Store, binds}
import crate.ty.Ty
import crate.variable.Variable
import crate.variant.{Variant, variant_of}
```

A `Scope` holds the local values bound so far, innermost last; the schemes of definitions
generalised in this file, each with the variables to report at a use site; the generic
definitions whose uses are recorded for specialisation; the constructors of the program's
`data` declarations; whether record patterns are typed deeply; whether the body borrows;
the extent the bindings reach; and the names of the methods a dependency gives a member
scheme, whose arguments are typed wherever they are called. `within` narrows the extent for a nested block, and
`bind` adds a local and tells the store where it was bound and how far it reaches.

```voltaic
@derive Debug Clone
pub(crate) data Scope
  pub(crate) values   (Vec (String, Ty))
  pub(crate) schemes  (Vec (String, crate.scheme.Scheme, Vec Variable))
  pub(crate) generic  (Vec crate.scheme.Generic)
  pub(crate) variants (std.rc.Rc (Vec Variant))
  pub(crate) deep     bool
  pub(crate) borrows  bool
  pub(crate) extent   Span
  pub(crate) schemed  (std.rc.Rc (Vec String))

  pub(crate) within : &Self -> Span -> Self
  within extent_local = Scope extent: extent_local ...it.clone!

  pub(crate) bind : &mut Self -> &Ident -> Ty -> Site -> &mut Store -> ()
  bind name held site store =
    store.bind (&name.text) name.span held.clone! site extent
    values.push (name.text.clone!, held)
```

`bind_pattern` binds the names a pattern introduces to the type it matches. A plain or
`as` binding takes the matched type, a `ref` binding a fresh hole. A constructor pattern
with a known variant instantiates the variant and requires each argument's type to be the
payload of its field; a record pattern unifies the matched type with the record's shape;
a tuple pattern gives each element a positional member. Any other pattern binds its names
to fresh holes. `binds` decides which spellings are binders at all, and `is_rest` spots a
`..` that stops a pattern's arity from being read.

```voltaic
pub(crate) bind_pattern : &Pattern -> Ty -> &mut Store -> &mut Scope -> ()
bind_pattern pattern seen store env =
  | pattern is Pattern.Binding name =
    | binds $ &name.text = env.bind name seen Site.Matched store
    ()
  | _                               =
    | pattern is Pattern.RefBinding { name, .. } =
      | binds $ &name.text =
        held = store.fresh_hole!
        env.bind name held Site.Matched store
      ()
    | _                                          =
      | pattern is Pattern.As { name, inner, .. } =
        | binds $ &name.text = env.bind name seen.clone! Site.Matched store
        bind_pattern inner seen store env
      | _                                         =
        | pattern is Pattern.Apply { path, args, span } and not args.iter!.any is_rest and variant_of env.variants.as_slice! path args.len! is Some held =
          (shape, variables) = held.instantiate store
          it = args.iter!.zip held.fields.iter!
          loop
            Some pair = it.next! else break
            element = store.fresh_hole!
            field   = quantified pair.1 variables.as_slice! store
            store.require (Obligation.Payload
              recv: seen.clone!
              shape: shape.clone!
              field: field
              result: element.clone!) (*span) Reason.PayloadOf
            bind_pattern pair.0 element store env
          ()
        | _                                                                                                                                              =
          | pattern is Pattern.Record { path, span, .. } and env.deep and crate.variant.record_of env.variants.as_slice! path is Some held =
            (shape, _) = held.instantiate store
            store.record (*span) shape.clone!
            store.require (Obligation.Unify left: seen.clone! right: shape) (*span) Reason.FieldValue

          | pattern is Pattern.Tuple { items, span } and not items.iter!.any is_rest =
            it = items.iter!.enumerate!
            loop
              Some pair = it.next! else break
              element = store.fresh_hole!
              store.require (Obligation.Member
                recv: seen.clone!
                name: pair.0.to_string!
                args: Vec.new!
                result: element.clone!) (*span) Reason.ElementOf
              bind_pattern pair.1 element store env
            ()
          | _                                                                        =
            it = pattern.binders!.into_iter!
            loop
              Some name = it.next! else break
              | binds $ &name =
                held = store.fresh_hole!
                env.values.push (name, held)
            ()
          ()
      ()
    ()

pub(crate) is_rest : &Pattern -> bool
is_rest (Pattern.Rest _ or Pattern.NamedRest { .. }) = true
is_rest _ = false
```

`mention` is the shallow walk for expressions Lattice does not otherwise type: it records
each name it reaches as a use of the type the scope gives it, or a fresh hole, and descends
through interpolations, calls, method calls, operators and wrappers. `mention_all` applies
it to a list.

```voltaic
pub(crate) mention : &Expr -> &mut Store -> &Scope -> ()
mention e store env =
  | e is Expr.Ident name                                                                                                                                                                     =
    held =
      | env.values.iter!.rev!.find (pair -> pair.0 == name.text) is Some pair = pair.1.clone!
      | _                                                                     = store.fresh_hole!
    store.typed name.span held.clone!
    store.bind (&name.text) name.span held Site.Reference name.span
  | e is Expr.StrInterp { parts, .. }                                                                                                                                                        =
    it = parts.iter!
    loop
      Some part = it.next! else break
      | part is StrInterpPart.Interp { expr, .. } = mention expr store env
  | e is Expr.MacroCall { args, .. } or Expr.Tuple { items = args, .. } or Expr.List { items = args, .. }                                                                                    = mention_all args.as_slice! store env
  | e is Expr.Call { callee, args, .. }                                                                                                                                                      =
    mention callee store env
    mention_all args.as_slice! store env
  | e is Expr.Dot { recv, args, .. }                                                                                                                                                         =
    mention recv store env
    mention_all args.as_slice! store env
  | e is Expr.Binary { lhs, rhs, .. } or Expr.Index { recv = lhs, index = rhs, .. }                                                                                                          =
    mention lhs store env
    mention rhs store env
  | e is Expr.Unary { operand = inner, .. } or Expr.Paren { inner, .. } or Expr.Is { inner, .. } or Expr.Field { recv = inner, .. } or Expr.Cast { inner, .. } or Expr.Ascribe { inner, .. } = mention inner store env
  | _                                                                                                                                                                                        = ()

mention_all : &[Expr] -> &mut Store -> &Scope -> ()
mention_all items store env =
  it = items.iter!
  loop
    Some item = it.next! else break
    mention item store env
```

`lookup` resolves a name and records the reference. `resolve` tries the locals innermost
first, then the generic definitions, whose instantiation it records as a use for
specialisation ([doc 103](<../../../docs/103 - 105 - Specialised Classes.md>)), then the
file's own schemes, whose instantiated variables it records at the site; an unknown name
is a fresh hole.

```voltaic
pub(crate) lookup : &str -> Span -> &mut Store -> &Scope -> Ty
lookup name span store env =
  found = resolve name span store env
  store.bind name span found.clone! Site.Reference span
  found

resolve : &str -> Span -> &mut Store -> &Scope -> Ty
resolve name span store env = 'done
  it = env.values.iter!.rev!
  loop
    Some pair = it.next! else break
    | pair.0 == name =
      break 'done ~pair.1.clone!
  it = env.generic.iter!
  loop
    Some held = it.next! else break
    | held.0 == name =
      made = crate.scheme.instantiate_with (&held.1) store
      store.used name span (held.2.iter!.map (v -> (v.0.clone!, made.1.resolve (&v.1)))).collect!
      break 'done ~made.0
  it = env.schemes.iter!
  loop
    Some held = it.next! else break
    | held.0 == name =
      made = crate.scheme.instantiate_with (&held.1) store
      it1 = held.2.iter!
      loop
        Some m = it1.next! else break
        store.site span (made.1.resolve (&Ty.hole (*m)))
      break 'done ~made.0
  store.fresh_hole!
```

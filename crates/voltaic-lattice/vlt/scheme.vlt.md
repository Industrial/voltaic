# Type schemes

A scheme is a type with some of its holes quantified: `∀a. a -> a`. A definition's type
is generalised into a scheme once it is solved, and each use of the definition
instantiates the scheme with fresh holes, so two uses at different types do not
constrain each other. The type system is rank-1
([doc 92 §1.2](<../../../docs/92 - 94 - The Lattice Crate.md#12-the-type-system-is-rank-1-on-purpose>)),
so a scheme's quantifiers are always outermost; generalisation and instantiation are
[leaf 3](<../../../docs/92 - 94 - The Lattice Crate.md#leaf-3--unification-generalisation-instantiation>).

```voltaic
import voltaic_ast::{Item, Program, Signature}

import crate::ty::Ty
```

A `Scheme` holds the quantified variables and the body. It is polymorphic when it
quantifies anything, and its arity is how many variables it quantifies.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Scheme
  pub quantified (Vec Variable)
  pub body       Ty

  pub is_polymorphic : bool
  is_polymorphic = !quantified.is_empty ()

  pub arity : usize
  arity = quantified.len ()
```

`Scheme::monomorphic` wraps a type with nothing quantified.

```voltaic
pub Scheme::monomorphic : Ty -> Self
Scheme::monomorphic body = Scheme {
  quantified = Vec::new (),
  body,
}
```

`generalise` quantifies every hole of a type except those bound in the enclosing scope.

```voltaic
pub generalise : &Ty -> &[Variable] -> Scheme
generalise t bound_outside =
  quantified = (t.holes ().into_iter ().filter (\v -> !bound_outside.contains v)).collect ()
  Scheme {
    quantified,
    body = t.clone (),
  }
```

`instantiate_with` replaces each quantified variable with a fresh hole from the store
and answers the type with the substitution it used; `instantiate` keeps only the type.
A fresh hole that happens to be the quantified variable itself is left as it is, which
the tests after it cover along with the rest of this file's behaviour.

```voltaic
pub instantiate : &Scheme -> &mut Store -> Ty
instantiate scheme store = (instantiate_with scheme store).0

pub instantiate_with : &Scheme -> &mut Store -> (Ty, Substitution)
instantiate_with scheme store =
  mut fresh = Substitution::new ()
  mut it = scheme.quantified.iter ()
  loop
    Some v = it.next () else break
    replacement = store.fresh_hole ()
    | replacement != Ty::hole (*v) = fresh.bind (*v) replacement
  made = fresh.resolve (&scheme.body)
  (made, fresh)

test "a type with no free holes generalises to a monomorphic scheme"
  s = generalise (&Ty::named "u64") $ &Vec::new ()
  assert! \-> !s.is_polymorphic ()
  assert_eq! \-> s.body \-> Ty::named "u64"

test "a free hole is quantified"
  t = Ty::arrow (Ty::hole $ Variable::new 0) (Ty::hole $ Variable::new 0)
  s = generalise (&t) $ &Vec::new ()
  assert_eq! \-> s.arity () \-> 1
  assert_eq! \-> s.quantified \-> vec! \-> Variable::new 0

test "a hole bound in the enclosing scope is not quantified"
  t     = Ty::arrow (Ty::hole $ Variable::new 0) (Ty::hole $ Variable::new 1)
  outer = vec! \-> Variable::new 0
  s     = generalise (&t) $ outer.as_slice ()
  assert_eq! \-> s.quantified \-> vec! \-> Variable::new 1

test "instantiating a monomorphic scheme changes nothing"
  mut store = Store::new ()
  s         = Scheme::monomorphic $ Ty::named "u64"
  assert_eq! \-> instantiate (&s) $ &mut store \-> Ty::named "u64"

test "instantiating a polymorphic scheme hands out fresh holes"
  mut store = Store::new ()
  s         = generalise (&Ty::arrow (Ty::hole $ Variable::new 0) (Ty::hole $ Variable::new 0)) $ &Vec::new ()
  first     = instantiate (&s) $ &mut store
  second    = instantiate (&s) $ &mut store
  assert! \-> first != second \-> "{first} and {second} should not share a hole"
  assert_eq! \-> first.to_string () \-> "?0 -> ?0"
  assert_eq! \-> second.to_string () \-> "?1 -> ?1"

test "instantiation keeps a repeated variable repeated"
  mut store = Store::new ()
  s         = generalise (&Ty::applied "Pair" (vec! \-> Ty::hole $ Variable::new 0 \-> Ty::hole $ Variable::new 0)) $ &Vec::new ()
  made      = instantiate (&s) $ &mut store
  assert_eq! \-> made.holes ().len () \-> 1

test "a fresh hole that collides with a quantified variable is the identity"
  mut store = Store::new ()
  s         = generalise (&Ty::hole (Variable::new 0)) $ &Vec::new ()
  made      = instantiate (&s) $ &mut store
  assert_eq! \-> made \-> Ty::hole $ Variable::new 0

test "a substitution binding a hole to itself resolves rather than diverging"
  mut subst = Substitution::new ()
  subst.bind (Variable::new 0) (Ty::hole $ Variable::new 0)
  assert_eq! \-> subst.resolve (&Ty::hole (Variable::new 0)) \-> Ty::hole $ Variable::new 0
```

`reads_records` says whether any function is bounded by a record requirement, a bound
whose class name starts `__vlt_record_`.

```voltaic
pub(crate) reads_records : &Program -> bool
reads_records program = program.items.iter ().any bounds_a_record

bounds_a_record : &Item -> bool
bounds_a_record (Item::Fn f) = f.sig.bounds.iter ().any (\b -> b.1.starts_with "__vlt_record_")
bounds_a_record _            = false
```

`generic_functions` lists the functions with a written signature that names type
variables, except the ones skipped, and `generic_schemes` turns each into a scheme: one
fresh hole per type variable, put in place of the variable's name, then generalised.
Each use of the function then instantiates its own copy
([doc 103 §2.3](<../../../docs/103 - 105 - Specialised Classes.md#23-templates-need-a-written-signature>)).
A `Generic` is a name, its scheme, and the hole that stands for each type variable.
`external_schemes` does the same for the generic functions a dependency's signatures
declare.

```voltaic
pub(crate) generic_functions : &Program -> &[String] -> Vec (String, Signature)
generic_functions program skipped =
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Fn f && !skipped.contains (&f.name.text) && !(crate::annotation::type_variables $ &f.sig).is_empty () && (crate::generate::signature_type (&f.sig) None).is_some () = found.push (f.name.text.clone (), f.sig.clone ())
  found

pub(crate) type Generic = (String, Scheme, Vec (String, Ty))

pub(crate) generic_schemes : &[(String, Signature)] -> &mut Store -> Vec Generic
generic_schemes generic store =
  mut found = Vec::new ()
  mut it = generic.iter ()
  loop
    Some held = it.next () else break
    | crate::generate::signature_type (&held.1) None is Some written =
      mut variables = Vec::new ()
      mut it1 = (crate::annotation::type_variables $ &held.1).into_iter ()
      loop
        Some name = it1.next () else break
        variables.push (name, store.fresh_hole ())
      body = quantified (&written) (variables.as_slice ()) store
      found.push (held.0.clone (), crate::scheme::generalise (&body) (&[]), variables)
  found

pub(crate) external_schemes : &[(String, Ty, Vec String)] -> &mut Store -> Vec Generic
external_schemes imported store =
  mut found = Vec::new ()
  mut it = imported.iter ()
  loop
    Some held = it.next () else break
    variables : Vec (String, Ty) = (held.2.iter ().map (\name -> (name.clone (), store.fresh_hole ()))).collect ()
    body = quantified (&held.1) (variables.as_slice ()) store
    found.push (held.0.clone (), crate::scheme::generalise (&body) (&[]), variables)
  found
```

`quantified` replaces each named type variable in a type with its hole. A constructor
with no arguments whose name is a variable becomes that variable's hole; one whose name
merely mentions a variable, such as an associated type, becomes a fresh hole.
`wrapped` also turns a variable applied to arguments into a hole applied to them, so a
higher-kinded variable is kept as an application. `applies_hole` says whether a type
holds such an application anywhere.

```voltaic
pub(crate) quantified : &Ty -> &[(String, Ty)] -> &mut Store -> Ty
quantified t variables store =
  | t is Ty::Con { name, args, .. }   =
    | args.is_empty () =
      | variables.iter ().find (\v -> &v.0 == name) is Some held =
        return held.1.clone ()

      | variables.iter ().any (\v -> mentions name $ &v.0) =
        return store.fresh_hole ()
    mut inner = Vec::new ()
    mut it = args.iter ()
    loop
      Some a = it.next () else break
      inner.push (quantified a variables store)
    Ty::applied name inner
  | t is Ty::Apply { head, args, .. } =
    mut inner = Vec::new ()
    mut it = args.iter ()
    loop
      Some a = it.next () else break
      inner.push (quantified a variables store)
    Ty::apply (*head) inner
  | _                                 = t.clone ()

pub(crate) wrapped : &Ty -> &[(String, Ty)] -> &mut Store -> Ty
wrapped t variables store =
  Ty::Con {
    name,
    args,
    ..
  } = t else return quantified t variables store
  | args.is_empty () =
    return quantified t variables store
  mut inner = Vec::new ()
  mut it = args.iter ()
  loop
    Some a = it.next () else break
    inner.push (wrapped a variables store)
  | variables.iter ().find (\v -> &v.0 == name) is Some held && &held.1 is Ty::Hole head =
    return Ty::apply (*head) inner
  Ty::applied name inner

pub(crate) applies_hole : &Ty -> bool
applies_hole (Ty::Apply { .. }) = true
applies_hole (Ty::Con { args, .. }) = args.iter ().any applies_hole
applies_hole _ = false

mentions : &str -> &str -> bool
mentions text word = (text.split separates).any (\piece -> piece == word)

separates c = !c.is_alphanumeric () && c != '_'
```

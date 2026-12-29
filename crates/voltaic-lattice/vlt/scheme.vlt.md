# Type schemes

A scheme is a type with some of its holes quantified: `∀a. a -> a`. A definition's type
is generalised into a scheme once it is solved, and each use of the definition
instantiates the scheme with fresh holes, so two uses at different types do not
constrain each other. The type system is rank-1
([doc 92 §1.2](<../../../docs/92 - 94 - The Lattice Crate.md#12-the-type-system-is-rank-1-on-purpose>)),
so a scheme's quantifiers are always outermost; generalisation and instantiation are
[leaf 3](<../../../docs/92 - 94 - The Lattice Crate.md#leaf-3--unification-generalisation-instantiation>).

```voltaic
import voltaic_ast.{Item, Program, Signature}

import crate.ty.Ty
```

A `Scheme` holds the quantified variables and the body. It is polymorphic when it
quantifies anything, and its arity is how many variables it quantifies.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Scheme
  pub quantified (Vec Variable)
  pub body       Ty

  pub is_polymorphic : bool
  is_polymorphic = not quantified.is_empty!

  pub arity : usize
  arity = quantified.len!
```

`Scheme::monomorphic` wraps a type with nothing quantified.

```voltaic
pub Scheme.monomorphic : Ty -> Self
Scheme.monomorphic body = Scheme quantified: Vec.new! body: body
```

`generalise` quantifies every hole of a type except those bound in the enclosing scope.

```voltaic
pub generalise : &Ty -> &[Variable] -> Scheme
generalise t bound_outside =
  quantified = (t.holes!.into_iter!.filter (v -> not bound_outside.contains v)).collect!
  Scheme quantified: quantified body: t.clone!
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
  mut fresh = Substitution.new!
  it = scheme.quantified.iter!
  loop
    Some v = it.next! else break
    replacement = store.fresh_hole!
    | replacement != Ty.hole (*v) = fresh.bind (*v) replacement
  made = fresh.resolve (&scheme.body)
  (made, fresh)

test "a type with no free holes generalises to a monomorphic scheme"
  s = generalise (&Ty.named "u64") $ &Vec.new!
  assert $ not s.is_polymorphic!
  assert_eq s.body (Ty.named "u64")

test "a free hole is quantified"
  t = Ty.arrow (Ty.hole $ Variable.new 0) (Ty.hole $ Variable.new 0)
  s = generalise (&t) $ &Vec.new!
  assert_eq s.arity! 1
  assert_eq s.quantified (vec $ Variable.new 0)

test "a hole bound in the enclosing scope is not quantified"
  t     = Ty.arrow (Ty.hole $ Variable.new 0) (Ty.hole $ Variable.new 1)
  outer = vec $ Variable.new 0
  s     = generalise (&t) $ outer.as_slice!
  assert_eq s.quantified (vec $ Variable.new 1)

test "instantiating a monomorphic scheme changes nothing"
  mut store = Store.new!
  s         = Scheme.monomorphic $ Ty.named "u64"
  assert_eq (instantiate (&s) $ &mut store) (Ty.named "u64")

test "instantiating a polymorphic scheme hands out fresh holes"
  mut store = Store.new!
  s         = generalise (&Ty.arrow (Ty.hole $ Variable.new 0) (Ty.hole $ Variable.new 0)) $ &Vec.new!
  first     = instantiate (&s) $ &mut store
  second    = instantiate (&s) $ &mut store
  assert (first != second) "{first} and {second} should not share a hole"
  assert_eq first.to_string! "?0 -> ?0"
  assert_eq second.to_string! "?1 -> ?1"

test "instantiation keeps a repeated variable repeated"
  mut store = Store.new!
  s         = generalise (&Ty.applied "Pair" (vec (Ty.hole $ Variable.new 0) (Ty.hole $ Variable.new 0))) $ &Vec.new!
  made      = instantiate (&s) $ &mut store
  assert_eq (made.holes!.len!) 1

test "a fresh hole that collides with a quantified variable is the identity"
  mut store = Store.new!
  s         = generalise (&Ty.hole (Variable.new 0)) $ &Vec.new!
  made      = instantiate (&s) $ &mut store
  assert_eq made (Ty.hole $ Variable.new 0)

test "a substitution binding a hole to itself resolves rather than diverging"
  mut subst = Substitution.new!
  subst.bind (Variable.new 0) (Ty.hole $ Variable.new 0)
  assert_eq (subst.resolve (&Ty.hole (Variable.new 0))) (Ty.hole $ Variable.new 0)
```

`reads_records` says whether any function is bounded by a record requirement, a bound
whose class name starts `__vlt_record_`.

```voltaic
pub(crate) reads_records : &Program -> bool
reads_records program = program.items.iter!.any bounds_a_record

bounds_a_record : &Item -> bool
bounds_a_record (Item.Fn f) = f.sig.bounds.iter!.any (b -> b.1.starts_with "__vlt_record_")
bounds_a_record _           = false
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
  found = Vec.new!
  it = program.items.iter!
  loop
    Some item = it.next! else break
    | item is Item.Fn f and not skipped.contains (&f.name.text) and not (crate.annotation.type_variables $ &f.sig).is_empty! and (crate.generate.signature_type (&f.sig) None).is_some! = found.push (f.name.text.clone!, f.sig.clone!)
  found

pub(crate) type Generic = (String, Scheme, Vec (String, Ty))

pub(crate) generic_schemes : &[(String, Signature)] -> &mut Store -> Vec Generic
generic_schemes generic store =
  found = Vec.new!
  it = generic.iter!
  loop
    Some held = it.next! else break
    | crate.generate.signature_type (&held.1) None is Some written =
      mut variables = Vec.new!
      it1 = (crate.annotation.type_variables $ &held.1).into_iter!
      loop
        Some name = it1.next! else break
        variables.push (name, store.fresh_hole!)
      body = quantified (&written) variables.as_slice! store
      found.push (held.0.clone!, crate.scheme.generalise (&body) (&[]), variables)
  found

pub(crate) external_schemes : &[(String, Ty, Vec String)] -> &mut Store -> Vec Generic
external_schemes imported store =
  found = Vec.new!
  it = imported.iter!
  loop
    Some held = it.next! else break
    variables : Vec (String, Ty) = (held.2.iter!.map (name -> (name.clone!, store.fresh_hole!))).collect!
    body = quantified (&held.1) variables.as_slice! store
    found.push (held.0.clone!, crate.scheme.generalise (&body) (&[]), variables)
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
quantified t variables store = 'done
  | t is Ty.Con { name, args, .. }   =
    | args.is_empty! =
      | variables.iter!.find (v -> &v.0 == name) is Some held =
        break 'done ~held.1.clone!

      | variables.iter!.any (v -> mentions name $ &v.0) =
        break 'done ~store.fresh_hole!
    mut inner = Vec.new!
    it = args.iter!
    loop
      Some a = it.next! else break
      inner.push (quantified a variables store)
    Ty.applied name inner
  | t is Ty.Apply { head, args, .. } =
    mut inner = Vec.new!
    it = args.iter!
    loop
      Some a = it.next! else break
      inner.push (quantified a variables store)
    Ty.apply (*head) inner
  | _                                = t.clone!

pub(crate) wrapped : &Ty -> &[(String, Ty)] -> &mut Store -> Ty
wrapped t variables store =
  | t is Ty.Con { name, args, .. } =
    | args.is_empty! = quantified t variables store
    | _              =
      mut inner = Vec.new!
      it = args.iter!
      loop
        Some a = it.next! else break
        inner.push (wrapped a variables store)
      | variables.iter!.find (v -> &v.0 == name) is Some held and &held.1 is Ty.Hole head = Ty.apply (*head) inner
      | _                                                                                 = Ty.applied name inner
  | _                              = quantified t variables store

pub(crate) applies_hole : &Ty -> bool
applies_hole (Ty.Apply { .. }) = true
applies_hole (Ty.Con { args, .. }) = args.iter!.any applies_hole
applies_hole _ = false

mentions : &str -> &str -> bool
mentions text word = (text.split separates).any (piece -> piece == word)

separates c = not c.is_alphanumeric! and c != '_'
```

## Member schemes

A dependency's method whose type names a variable of its own, `.map` or `.collect`, has a
**member scheme**: its whole type with the receiver first, `Iter<a> -> (&a -> b) -> Map<Iter<a>, (&a -> b)>`,
each one-letter name a quantified variable
([doc 112 §14](<../../../docs/112 - 114 - Dependency Signatures.md#14-member-schemes-deref-and-the-default-std-import-623-2026-12-23>)).
`member_call` reads one at a call: it instantiates the scheme, unifies its receiver with the
call's and its parameters with the call's arguments, and answers the result in a
substitution of its own, which the solve then merges. A call whose arguments were not typed
gives none, and then every parameter is left free. Nothing is answered when the receiver or
an argument does not unify, so a scheme never forces a type on a call it does not fit, nor
while the result still holds one of the scheme's own variables (`unquantified`): a
variable the call did not settle is not a type, and the solve sees none of them.

The solve re-applies each constraint every round, so the instance's variables must be the
same each time: they are numbered from `SCHEME_BASE` by the constraint's index and the
depth of the projection being read, rather than taken from the store. `PROJECTION` is the
name an iterator's `I::Item` is written under; `projected` replaces it by what the
iterator's `next` yields (`item_of`), through its own row or scheme, or through
`into_iter`, and answers nothing while the iterator is still unknown. `POINTEE` names what a
reference points to, so `__vlt_Pointee<__vlt_Item<a>>` is the `T` of an iterator whose
`Item` is `&T`, which is what `Copied` and `Cloned` yield; `projected` reads it by reading the
projection inside and taking off one `&` (`pointee`)
([#681](https://github.com/Industrial/voltaic/issues/681) item 3). `INTO_ITER` is what `U::IntoIter` names, so
`zip` has a row: it reads a type's own `into_iter`, or the type itself when it is an iterator
with a `next` of its own, and nothing for a reference, whose `IntoIterator` is not its
referent's (`into_iter_of`, item 4). In the receiver any of the three
projections is only a hole (`unprojected`), since the receiver already holds what it stands
for; a parameter is unified once its projections are read, and skipped while they are not.

```voltaic
pub PROJECTION : &str = "__vlt_Item"
pub POINTEE : &str = "__vlt_Pointee"
pub INTO_ITER : &str = "__vlt_IntoIter"

pub(crate) const SCHEME_BASE : u32 = 1073741824

pub(crate) type Answered = (Substitution, Option Ty)

pub(crate) member_call : usize -> &Ty -> &Ty -> &[Ty] -> &crate.declarations.Declarations -> &Substitution -> usize -> Option Answered
member_call at scheme receiver args known subst depth = 'done
  | depth > 3 = None
  | _         =
    made   = copied scheme at depth
    parts  = (~peeled (&made) $ args.len!)?
    local  = Substitution.new!
    opened = 0
    | (crate.unify.unify (&unprojected (&parts.0) at depth (&mut opened)) (&stripped receiver) (&mut local)).is_err! = None
    | _                                                                                                              =
      at1 = 0
      loop
        | not (at1 < args.len!)                                                                =
          break
        | projected (&local.resolve (&parts.1[at1])) at known subst local depth is Some wanted =
          | (crate.unify.unify (&wanted) (&subst.resolve (&args[at1])) (&mut local)).is_err! =
            break 'done None
          at1 += 1
        | _                                                                                    =
          at1 += 1
      answer = (projected (&local.resolve (&parts.2)) at known subst local depth).filter (t -> unquantified $ &local.resolve t)
      Some (local, answer)

pub(crate) unquantified : &Ty -> bool
unquantified t = t.holes!.iter!.all (v -> v.index! < SCHEME_BASE)

copied : &Ty -> usize -> usize -> Ty
copied t at depth =
  | t is Ty.Con { name, args, .. } and args.is_empty! and letter_of name is Some index = Ty.hole $ numbered at depth index
  | _                                                                                  =
    | t is Ty.Con { name, args, .. } = Ty.applied name (args.iter!.map (a -> copied a at depth)).collect!
    | _                              = t.clone!

unprojected : &Ty -> usize -> usize -> &mut u32 -> Ty
unprojected t at depth opened =
  | t is Ty.Con { name, .. } and (name == PROJECTION or name == POINTEE or name == INTO_ITER) =
    index = 26 + (*opened).min 5
    *opened += 1
    Ty.hole $ numbered at depth index
  | _                                                                                         =
    | t is Ty.Con { name, args, .. } =
      mut inner = Vec.new!
      it = args.iter!
      loop
        Some a = it.next! else break
        inner.push (unprojected a at depth opened)
      Ty.applied name inner
    | _                              = t.clone!

numbered : usize -> usize -> u32 -> Variable
numbered at depth index =
  offset = (u32.try_from $ at * 128 + depth * 32).unwrap_or 0
  Variable.new $ SCHEME_BASE.saturating_add (offset + index)

letter_of : &str -> Option u32
letter_of name =
  mut letters = name.chars!
  first       = letters.next!
  | letters.next!.is_some! or not first.is_ascii_lowercase! = None
  | _                                                       = Some $ u32.from first - u32.from 'a'

peeled : &Ty -> usize -> Option (Ty, Vec Ty, Ty)
peeled t count =
  | not t.is_arrow! = None
  | _               =
    | t is Ty.Con { args, .. } =
      receiver = args[0].clone!
      rest     = args[1].clone!
      params   = Vec.new!
      loop
        | count > 0 and params.len! == count =
          break
        Ty::Con {
          args = inner,
          ..
        } = rest.clone! else break
        | not rest.is_arrow! =
          break
        params.push inner[0].clone!
        rest = inner[1].clone!
      | count > 0 and params.len! != count or rest.is_arrow! = None
      | _                                                    = Some (receiver, params, rest)
    | _                        = None

stripped : &Ty -> Ty
stripped t =
  | t is Ty.Con { name, args, .. } and (name == "&" or name == "&mut") and args.len! == 1 = stripped $ &args[0]
  | _                                                                                     = t.clone!

projected : &Ty -> usize -> &crate.declarations.Declarations -> &Substitution -> &Substitution -> usize -> Option Ty
projected t at known subst local depth =
  | t is Ty.Con { name, args, .. } =
    | name == PROJECTION and args.len! == 1 = ~item_of (&projected (&subst.resolve (&local.resolve (&args[0]))) at known subst local depth) at known subst (depth + 1)
    | name == POINTEE and args.len! == 1    = ~pointee $ &projected (&args[0]) at known subst local depth
    | name == INTO_ITER and args.len! == 1  = ~into_iter_of (&projected (&subst.resolve (&local.resolve (&args[0]))) at known subst local depth) known
    | _                                     =
      mut mapped = Vec.new!
      it = args.iter!
      loop
        Some a = it.next! else break
        mapped.push (projected a at known subst local depth)
      Some $ Ty.applied name mapped
  | _                              = Some $ t.clone!

item_of : &Ty -> usize -> &crate.declarations.Declarations -> &Substitution -> usize -> Option Ty
item_of t at known subst depth =
  under = stripped t
  owner = (crate.driver.owner_of $ &under)?
  supplied =
    | &under is Ty.Con { args, .. } = args.clone!
    | _                             = Vec.new!
  | known.foreign_method_at (&owner) "next" supplied.as_slice! is Some yielded = ~payload $ &yielded
  | _                                                                          =
    | known.foreign_scheme (&owner) "next" is Some scheme and member_call at scheme under (&[]) known subst depth is Some (_, Some yielded) = ~payload $ &yielded
    | _                                                                                                                                     =
      | known.foreign_method_at (&owner) "into_iter" supplied.as_slice! is Some iterator and depth < 4 = ~item_of (&iterator) at known subst $ depth + 1
      | _                                                                                              = None

into_iter_of : &Ty -> &crate.declarations.Declarations -> Option Ty
into_iter_of t known =
  | t is Ty.Con { name, .. } and (name == "&" or name == "&mut") = None
  | _                                                            =
    owner = (crate.driver.owner_of t)?
    supplied =
      | t is Ty.Con { args, .. } = args.clone!
      | _                        = Vec.new!
    | known.foreign_method_at (&owner) "into_iter" supplied.as_slice! is Some iterator = Some iterator
    | _                                                                                =
      | (known.foreign_method_at (&owner) "next" supplied.as_slice!).is_some! = Some t.clone!
      | _                                                                     = None

pointee : &Ty -> Option Ty
pointee t =
  | t is Ty.Con { name, args, .. } and (name == "&" or name == "&mut") and args.len! == 1 = Some $ args[0].clone!
  | _                                                                                     = None

payload : &Ty -> Option Ty
payload t =
  | t is Ty.Con { name, args, .. } and name == "Option" and args.len! == 1 = Some $ args[0].clone!
  | _                                                                      = None

test "a member scheme peels the receiver, the arguments and the result"
  scheme = crate.annotation.from_text "std::str::Chars -> (char -> a) -> std::iter::Map<std::str::Chars, (char -> a)>"
  parts  = peeled (&scheme) 1
  assert $ parts.is_some!
  held = parts.unwrap_or (Ty.unit!, Vec.new!, Ty.unit!)
  assert_eq held.0 (Ty.named "std::str::Chars")
  assert_eq held.1.len! 1
  assert $ peeled (&scheme) 2 == None

test "an instance numbers its variables by the constraint, not the store"
  scheme = crate.annotation.from_text "Option<a> -> (a -> b) -> Option<b>"
  assert_eq (copied (&scheme) 3 0) (copied (&scheme) 3 0)
  assert $ copied (&scheme) 3 0 != copied (&scheme) 4 0
```

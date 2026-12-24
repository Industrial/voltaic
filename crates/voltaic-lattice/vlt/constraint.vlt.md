# Constraints

Constraint generation walks a program and records what each expression's type must
satisfy; the solver then discharges those obligations against one another
([doc 92 Leaf 1](<../../../docs/92 - 94 - The Lattice Crate.md#leaf-1--the-constraint-store>)).
This module is the vocabulary: an `Obligation` says what must hold, and a `Constraint`
pairs it with the `Provenance` that says where it came from.

```voltaic
import crate::ty::Ty
```

An obligation is one of seven shapes. `Unify` makes two types equal. `Member` gives a
receiver's field or method a result type, and carries a method call's arguments where they
were typed, which a dependency's member scheme reads
([doc 112 §14](<../../../docs/112 - 114 - Dependency Signatures.md#14-member-schemes-deref-and-the-default-std-import-623-2026-12-23>));
`Callable` says a callee applied to arguments
yields a result, and `Payload` relates a constructor pattern's receiver, its shape and the
field it binds. `Arithmetic` types an operator's operands and result, `Element` ties a
collection to its element, and `Measured` does the same for an operator over units of
measure, carrying whether it multiplies and the dimensions involved. `is_written` marks
the two shapes that unify types directly rather than through a lookup.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Obligation
  = Unify
    left  Ty
    right Ty
  | Member
    recv   Ty
    name   String
    args   (Vec Ty)
    result Ty
  | Callable
    callee Ty
    args   (Vec Ty)
    result Ty
  | Payload
    recv   Ty
    shape  Ty
    field  Ty
    result Ty
  | Arithmetic
    lhs    Ty
    rhs    Ty
    result Ty
  | Element
    collection Ty
    element    Ty
  | Measured
    lhs     Ty
    rhs     Ty
    result  Ty
    product bool
    units   (Vec voltaic_ast::Dimension)

  pub is_written : bool
  is_written =
    | it is Obligation::Unify { .. } or Obligation::Arithmetic { .. } = true
    | _                                                                 = false
```

A `Constraint` is an obligation with its provenance. `types` lists every type the
obligation mentions, in order, and `holes` collects the distinct variables inside them,
so the driver can tell which constraints a new binding might wake.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Constraint
  pub obligation Obligation
  pub provenance Provenance

  pub holes : &Self -> Vec Variable
  holes =
    mut found = Vec::new ()
    mut each = it.types ().into_iter ()
    loop
      Some t = each.next () else break
      mut it1 = t.holes ().into_iter ()
      loop
        Some v = it1.next () else break
        | !found.contains (&v) = found.push v
    found

  pub types : Vec (&Ty)
  types =
    | &obligation is Obligation::Unify { left, right, .. }                  = vec! \-> left \-> right
    | &obligation is Obligation::Member { recv, result, .. }                = vec! \-> recv \-> result
    | &obligation is Obligation::Callable { callee, args, result, .. }      =
      mut all = vec! \-> callee
      mut each = args.iter ()
      loop
        Some a = each.next () else break
        all.push a
      all.push result
      all
    | &obligation is Obligation::Payload { recv, shape, field, result, .. } = vec! \-> recv \-> shape \-> field \-> result
    | &obligation is Obligation::Arithmetic { lhs, rhs, result, .. }        = vec! \-> lhs \-> rhs \-> result
    | &obligation is Obligation::Element { collection, element, .. }        = vec! \-> collection \-> element
    | &obligation is Obligation::Measured { lhs, rhs, result, .. }          = vec! \-> lhs \-> rhs \-> result

pub Constraint::new : Obligation -> Provenance -> Self
Constraint::new obligation provenance = Constraint {
  obligation,
  provenance,
}

test "a constraint always carries its provenance"
  c = Constraint::new (Obligation::Unify {
    left = Ty::named "u64",
    right = Ty::named "u64",
  }) (Provenance::at (0, 3) crate::reason::Reason::LiteralKind)
  assert_eq! \-> c.provenance.span \-> (0, 3)
  assert_eq! \-> c.provenance.reason \-> crate::reason::Reason::LiteralKind

test "a unify constraint reports the holes on both sides"
  c = Constraint::new (Obligation::Unify {
    left = Ty::hole $ Variable::new 0,
    right = Ty::hole $ Variable::new 1,
  }) (Provenance::at (0, 1) crate::reason::Reason::EquationBody)
  assert_eq! \-> c.holes () \-> vec! \-> Variable::new 0 \-> Variable::new 1

test "a callable constraint reports holes from the callee, the arguments and the result"
  c = Constraint::new (Obligation::Callable {
    callee = Ty::hole $ Variable::new 0,
    args = vec! \-> Ty::hole $ Variable::new 1,
    result = Ty::hole $ Variable::new 2,
  }) (Provenance::at (0, 1) crate::reason::Reason::CallCallee)
  assert_eq! \-> c.holes () \-> vec! \-> Variable::new 0 \-> Variable::new 1 \-> Variable::new 2

test "a member constraint reports the receiver's and the result's holes"
  c = Constraint::new (Obligation::Member {
    recv = Ty::hole $ Variable::new 4,
    name = "pos".to_string (),
    args = Vec::new (),
    result = Ty::hole $ Variable::new 5,
  }) (Provenance::at (2, 6) crate::reason::Reason::FieldAccess)
  assert_eq! \-> c.holes () \-> vec! \-> Variable::new 4 \-> Variable::new 5

test "a resolved constraint reports no holes"
  c = Constraint::new (Obligation::Unify {
    left = Ty::named "u64",
    right = Ty::named "u64",
  }) (Provenance::at (0, 3) crate::reason::Reason::LiteralKind)
  assert! \-> c.holes ().is_empty ()
```


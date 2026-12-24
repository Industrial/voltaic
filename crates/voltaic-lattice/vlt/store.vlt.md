# The constraint store

The `Store` is where constraint generation writes and the solver reads. It holds the
constraints in the order they were made, hands out fresh variables, and keeps the side
records that queries, the emitter and the diagnostics read once solving is done
([doc 92 Leaf 1](<../../../docs/92 - 94 - The Lattice Crate.md#leaf-1--the-constraint-store>)).

```voltaic
import voltaic_ast::{Binding, Pattern, Span}

import crate::ty::Ty
```

Beside the constraints and the next variable's index, a store keeps the instantiation
sites of constructors, every local binding with where it is visible, broadcast sites, the
units of measure in reach, uses of generic definitions, literal holes, record patterns'
shapes and the type of each expression it typed.

`push` appends a constraint and answers its index; `require` builds the provenance from a
span and a reason, and `require_from` marks the new constraint as derived from an earlier
one. `chain_indices` follows `derived_from` links from a constraint back to its root, and
`chain` answers the provenances along that walk, which is the explanation a diagnostic
prints ([doc 92 §1.3](<../../../docs/92 - 94 - The Lattice Crate.md#13-provenance-is-a-correctness-requirement-not-a-debug-feature>)).
`bind` records a local, and `let_bound` marks the most recent binding of a `let`'s name
as a `let` and notes whether its type was written. `fresh` and `fresh_hole` hand out the
next variable, `literal_hole` does the same for a literal and remembers where it was, and
the remaining methods append to or read back each side record.

```voltaic
@derive Debug Clone Default
pub data Store
  constraints      (Vec Constraint)
  next             u32
  sites            (Vec crate::instantiation::Instantiation)
  locals           (Vec crate::query::Local)
  broadcasts       (Vec crate::broadcast::Broadcast)
  pub(crate) units (Vec voltaic_ast::Dimension)
  uses             (Vec crate::instantiation::Use)
  literals         (Vec (Span, Ty))
  records          (Vec (Span, Ty))
  expressions      (Vec (Span, Ty))

  pub push : &mut Self -> Obligation -> Provenance -> usize
  push obligation provenance =
    at = constraints.len ()
    constraints.push (Constraint::new obligation provenance)
    at

  pub require : &mut Self -> Obligation -> Span -> Reason -> usize
  require obligation span reason = it.push obligation (Provenance::at span reason)

  pub require_from : &mut Self -> usize -> Obligation -> Span -> Reason -> usize
  require_from parent obligation span reason = it.push obligation (Provenance::from parent span reason)

  pub at : usize -> Option (&Constraint)
  at index = ~constraints.get index

  pub site : &mut Self -> Span -> Ty -> ()
  site span constructor = sites.push (crate::instantiation::Instantiation::at span constructor)

  pub bind : &mut Self -> &str -> Span -> Ty -> crate::query::Site -> Span -> ()
  bind name span held site visible = locals.push (crate::query::Local {
    name = name.to_string (),
    span,
    ty = held,
    site,
    written = false,
    visible,
  })

  pub let_bound : &mut Self -> &Binding -> ()
  let_bound binding =
    | &binding.pattern is Pattern::Binding name && binds (&name.text) && locals.iter_mut ().rev ().find (\l -> l.span == name.span) is Some found =
      found.site := crate::query::Site::Let
      found.written := binding.ty.is_some ()
    ()

  pub chain : &Self -> usize -> Vec Provenance
  chain index =
    mut walked = Vec::new ()
    mut each = (it.chain_indices index).into_iter ()
    loop
      Some i = each.next () else break
      | constraints.get i is Some c = walked.push c.provenance
    walked

  pub chain_indices : usize -> Vec usize
  chain_indices index =
    mut walked = Vec::new ()
    mut cursor = Some index
    loop
      Some i = cursor else break
      | constraints.get i is Some c =
        walked.push i
        cursor := c.provenance.derived_from
      | _                                =
        cursor := None
    walked

  pub fresh : Variable
  fresh =
    v = Variable::new next
    next += 1
    v

  pub fresh_hole : Ty
  fresh_hole = Ty::hole $ it.fresh ()

  pub len : usize
  len = constraints.len ()

  pub is_empty : bool
  is_empty = constraints.is_empty ()

  pub variables : u32
  variables = next

  pub all : &[Constraint]
  all = constraints.as_slice ()

  pub sites : &[crate::instantiation::Instantiation]
  sites = it.sites.as_slice ()

  pub locals : &[crate::query::Local]
  locals = it.locals.as_slice ()

  pub broadcast : &mut Self -> crate::broadcast::Broadcast -> ()
  broadcast found = broadcasts.push found

  pub broadcasts : &[crate::broadcast::Broadcast]
  broadcasts = it.broadcasts.as_slice ()

  pub literal_hole : &mut Self -> Span -> Ty
  literal_hole span =
    hole = it.fresh_hole ()
    literals.push (span, hole.clone ())
    hole

  pub literals : &[(Span, Ty)]
  literals = it.literals.as_slice ()

  pub record : &mut Self -> Span -> Ty -> ()
  record span shape = records.push (span, shape)

  pub records : &[(Span, Ty)]
  records = it.records.as_slice ()

  pub typed : &mut Self -> Span -> Ty -> ()
  typed span seen = expressions.push (span, seen)

  pub expressions : &[(Span, Ty)]
  expressions = it.expressions.as_slice ()

  pub used : &mut Self -> &str -> Span -> Vec (String, Ty) -> ()
  used function span variables = uses.push (crate::instantiation::Use {
    function = function.to_string (),
    span,
    variables,
  })

  pub uses : &[crate::instantiation::Use]
  uses = it.uses.as_slice ()
```

`new` is an empty store, and `measuring` one that starts with the units of measure in
reach.

```voltaic
pub Store::new : Self
Store::new = Store {
  constraints = Vec::new (),
  next = 0,
  sites = Vec::new (),
  locals = Vec::new (),
  broadcasts = Vec::new (),
  units = Vec::new (),
  uses = Vec::new (),
  literals = Vec::new (),
  records = Vec::new (),
  expressions = Vec::new (),
}

pub(crate) Store::measuring : &[voltaic_ast::Dimension] -> Self
Store::measuring units = Store {
  units = units.to_vec (),
  ...Store::new ()
}
```

`binds` says whether a spelling introduces a binder: a name starting with a lowercase
letter or an underscore. A capitalised name in a pattern is a constructor.

```voltaic
pub(crate) binds : &str -> bool
binds name = name.chars ().next ().is_some_and (\c -> c.is_lowercase () || c == '_')

test "the index walk and the provenance walk are the same length"
  mut s = Store::new ()
  root = s.require (crate::constraint::Obligation::Unify {
    left = crate::ty::Ty::named "u64",
    right = crate::ty::Ty::named "u64",
  }) (0, 3) crate::reason::Reason::LiteralKind
  leaf = s.require_from root (crate::constraint::Obligation::Unify {
    left = crate::ty::Ty::named "u64",
    right = crate::ty::Ty::named "u64",
  }) (9, 12) crate::reason::Reason::ReturnPosition
  assert_eq! \-> (s.chain_indices leaf).len () \-> (s.chain leaf).len ()
  assert_eq! \-> s.chain_indices leaf \-> vec! \-> leaf \-> root

test "the index walk of an unknown index is empty"
  s = Store::new ()
  assert! \-> (s.chain_indices 7).is_empty ()

test "a fresh store is empty and hands out variables from zero"
  mut s = Store::new ()
  assert! \-> s.is_empty ()
  assert_eq! \-> s.fresh () \-> Variable::new 0
  assert_eq! \-> s.fresh () \-> Variable::new 1
  assert_eq! \-> s.variables () \-> 2

test "pushing returns the index the constraint landed at"
  mut s = Store::new ()
  first = s.require (Obligation::Unify {
    left = Ty::named "u64",
    right = Ty::named "u64",
  }) (0, 3) Reason::LiteralKind
  second = s.require (Obligation::Unify {
    left = Ty::named "bool",
    right = Ty::named "bool",
  }) (4, 8) Reason::GuardCondition
  assert_eq! \-> first \-> 0
  assert_eq! \-> second \-> 1
  assert_eq! \-> s.len () \-> 2

test "every constraint in the store carries a span and a reason"
  mut s = Store::new ()
  s.require (Obligation::Unify {
    left = Ty::named "u64",
    right = Ty::named "u64",
  }) (0, 3) Reason::LiteralKind
  s.require (Obligation::Member {
    recv = Ty::named "Cursor",
    name = "pos".to_string (),
    args = Vec::new (),
    result = Ty::named "usize",
  }) (7, 10) Reason::FieldAccess
  mut it = s.all ().into_iter ()
  loop
    Some c = it.next () else break
    assert! \-> c.provenance.span.1 >= c.provenance.span.0 \-> "{c | ?} has no span"
    assert! \-> !c.provenance.reason.label ().is_empty () \-> "{c | ?} has no reason"

test "a derived constraint's chain walks back to the root"
  mut s = Store::new ()
  root = s.require (Obligation::Unify {
    left = Ty::named "u64",
    right = Ty::named "u64",
  }) (0, 3) Reason::LiteralKind
  middle = s.require_from root (Obligation::Unify {
    left = Ty::named "u64",
    right = Ty::named "u64",
  }) (4, 7) Reason::EquationBody
  leaf = s.require_from middle (Obligation::Unify {
    left = Ty::named "u64",
    right = Ty::named "u64",
  }) (8, 11) Reason::ReturnPosition
  walked = s.chain leaf
  assert_eq! \-> walked.len () \-> 3
  assert_eq! \-> walked[0].reason \-> Reason::ReturnPosition
  assert_eq! \-> walked[2].reason \-> Reason::LiteralKind

test "a root constraint's chain is one long"
  mut s = Store::new ()
  root = s.require (Obligation::Unify {
    left = Ty::named "u64",
    right = Ty::named "u64",
  }) (0, 3) Reason::LiteralKind
  assert_eq! \-> (s.chain root).len () \-> 1

test "a bound name is recorded with the type it was given and where it is visible"
  mut s = Store::new ()
  s.bind "n" (4, 5) (Ty::named "u64") crate::query::Site::Matched (4, 20)
  assert_eq! \-> s.locals ().len () \-> 1
  assert_eq! \-> s.locals ()[0].ty \-> Ty::named "u64"
  assert_eq! \-> s.locals ()[0].visible \-> (4, 20)
  assert! \-> !s.locals ()[0].written

test "a fresh hole uses the next variable"
  mut s = Store::new ()
  assert_eq! \-> s.fresh_hole () \-> Ty::hole $ Variable::new 0
  assert_eq! \-> s.variables () \-> 1
```


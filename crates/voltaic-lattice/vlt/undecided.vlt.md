# Undecided positions

When the solve ends, some type variables in a definition's type were never settled, either
because nothing constrained them or because two constraints disagreed about them. This page
collects those variables and prints each as `_` in the judged type, so `voltaic sig` shows
a hole where Lattice has no answer instead of a guess
([doc 136 §3](<../../../docs/136 - What Sig Claims.md#3-a-position-lattice-did-not-settle-628>)).

```voltaic
@!voltaic::propagate

import crate::constraint::{Constraint, Obligation}
import crate::driver::Outcome
import crate::generate::Inferred
import crate::reason::Reason
import crate::store::Store
import crate::ty::Ty
import crate::variable::Variable
```

`UNDECIDED` is the name an unsettled position prints as.

```voltaic
pub const UNDECIDED : &str = "_"
```

An `Undecided` holds two lists of variables: `open`, which nothing settled or whose
ascription failed, and `disputed`, which an inferred constraint failed on. `judgement` is
the type `sig` reports for a definition: its type with the open variables marked, and the
disputed ones marked too when the definition has no written signature. A method's type gets
its owner put back by `annotation::with_owner`.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Undecided
  pub open     (Vec Variable)
  pub disputed (Vec Variable)

  pub judgement : &Self -> &Inferred -> &Outcome -> Ty
  judgement definition outcome =
    mut every = open.clone ()
    | definition.written.is_none () = gather (disputed.clone ()) $ &mut every
    typed = marked (&definition.ty) outcome $ every.as_slice ()
    | definition.owner.as_deref () is Some target =
      return crate::annotation::with_owner (&typed) target
    typed
```

`of` builds the lists from an `Outcome`. Each failed constraint contributes the holes it
contested, to `open` for an ascription and to `disputed` otherwise, and the holes its types
still hold after resolution. Each deferred constraint and each element constraint whose
collection never settled adds its residual holes to `open`.

```voltaic
pub Undecided::of : &Store -> &Outcome -> Self
Undecided::of store outcome =
  mut open     = Vec::new ()
  mut disputed = Vec::new ()
  mut it = outcome.failures.iter ()
  loop
    Some failure = it.next () else break
    Some held = store.at failure.at else continue
    | held.provenance.reason == Reason::Ascribed = gather (contested $ &held.obligation) $ &mut open

    | held.provenance.reason != Reason::Ascribed = gather (contested $ &held.obligation) $ &mut disputed
    residual held outcome $ &mut open
  mut it = outcome.deferred.iter ()
  loop
    Some at = it.next () else break
    Some held = store.at (*at) else continue
    residual held outcome $ &mut open
  mut it = store.all ().iter ()
  loop
    Some held = it.next () else break
    | &held.obligation is Obligation::Element { collection, .. } && (outcome.resolved collection).drawn ().is_none () = residual held outcome $ &mut open
  Undecided {
    open,
    disputed,
  }
```

`contested` lists the holes on either side of a failed unification or in an arithmetic
result. `residual` adds the holes of a constraint's resolved types, and `gather` appends
variables it has not seen.

```voltaic
contested : &Obligation -> Vec Variable
contested obligation =
  | obligation is Obligation::Unify { left, right, .. } =
    mut found = left.holes ()
    gather (right.holes ()) $ &mut found
    found
  | obligation is Obligation::Arithmetic { result, .. } = result.holes ()
  | _                                                   = Vec::new ()

residual : &Constraint -> &Outcome -> &mut Vec Variable -> ()
residual held outcome found =
  mut it = held.types ().into_iter ()
  loop
    Some t = it.next () else break
    gather ((outcome.resolved t).holes ()) found
  ()

gather : Vec Variable -> &mut Vec Variable -> ()
gather holes found =
  mut it = holes.into_iter ()
  loop
    Some v = it.next () else break
    | !found.contains (&v) = found.push v
  ()
```

`marked` rewrites a type, replacing each open variable with `_` and following the
substitution through every other hole and applied head. `blanks` counts the `_` positions
in a type.

```voltaic
pub marked : &Ty -> &Outcome -> &[Variable] -> Ty
marked t outcome open =
  | t is Ty::Hole v                 =
    | open.contains v =
      return Ty::named UNDECIDED

    | outcome.substitution.get v is Some bound && bound != t =
      return marked bound outcome open
    t.clone ()
  | t is Ty::Con { name, args, .. } = Ty::Con {
    name = name.clone (),
    args = (args.iter ().map (\a -> marked a outcome open)).collect (),
  }
  | t is Ty::Nil                    = Ty::Nil
  | t is Ty::Apply { head, .. }     =
    | open.contains head =
      return Ty::named UNDECIDED
    resolved = outcome.resolved t
    | &resolved is Ty::Apply { head = root, args = rest, .. } =
      return Ty::apply (*root) ((rest.iter ().map (\a -> marked a outcome open)).collect ())
    marked (&resolved) outcome open

pub blanks : &Ty -> usize
blanks t =
  | t is Ty::Con { name, args, .. } && args.is_empty () && name == UNDECIDED = 1
  | t is Ty::Con { args, .. }                                                = (args.iter ().map blanks).sum ()
  | t is Ty::Apply { args, .. }                                              = (args.iter ().map blanks).sum ()
  | _                                                                        = 0
```

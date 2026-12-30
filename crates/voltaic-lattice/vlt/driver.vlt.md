# The solve loop

`solve_with` discharges the store's constraints against a growing substitution, round
after round, until a round binds nothing new or the round bound is reached. A constraint
that cannot be discharged yet, such as a field of a receiver whose type is still a hole, is
deferred to the next round rather than guessed at
([doc 92 Leaf 2](<../../../docs/92 - 94 - The Lattice Crate.md#leaf-2--the-fixed-point-driver>)).

```voltaic
import voltaic_ast.Span

import crate.ty.Ty
import crate.unify.unify
```

`MAX_ROUNDS` bounds the loop; reaching it is asserted against rather than reported
([doc 92 §10.12](<../../../docs/92 - 94 - The Lattice Crate.md#1012-the-round-bound-is-asserted-not-reported>)).

```voltaic
pub MAX_ROUNDS : u32 = 16
```

A `Failure` is a constraint's index with the mismatch it produced. An `Outcome` is what a
solve answers: the substitution, the failures of the last round, the rounds taken, the
constraints still deferred and the constructor instantiations that became ground.
`resolved` reads a type through the substitution, `contradictions` keeps the failures that
are certainly a user's error, and `is_solved` says nothing failed.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Failure
  pub at       usize
  pub mismatch Mismatch

@derive Debug Clone
pub data Outcome
  pub substitution   Substitution
  pub failures       (Vec Failure)
  pub rounds         u32
  pub deferred       (Vec usize)
  pub instantiations (Vec crate.instantiation.Instantiation)

  pub resolved : &Ty -> Ty
  resolved t = substitution.resolve t

  pub contradictions : &Store -> Vec (&Failure)
  contradictions store = (failures.iter!.filter (f -> is_contradiction store f)).collect!

  pub is_solved : bool
  is_solved = failures.is_empty!
```

`solve` uses no declarations; `solve_with` reads field types, aliases and foreign methods
from the ones it is given. Each round reapplies every constraint, so the failures and
deferrals are those of the last round. When a round binds nothing but some arithmetic is
still deferred, the loop runs once more in settle mode, in which an arithmetic or element
constraint stops waiting for its operands and decides with what it has. Before that, a
round that binds nothing while a call is still waiting on an argument (`lent_arguments`,
below) releases the calls: from then on a waiting argument is unified as it is written,
and the loop runs on to its fixed point before settling. `grounded` then collects the
instantiation sites whose constructor resolved to a ground type, and `is_call` and
`is_arithmetic` tell those checks which deferrals are calls and which are arithmetic.

```voltaic
pub solve : &Store -> Outcome
solve store = solve_with store $ &crate.declarations.Declarations.empty!

pub solve_with : &Store -> &crate.declarations.Declarations -> Outcome
solve_with store known =
  mut subst = Substitution.new!
  failures  = Vec.new!
  deferred  = Vec.new!
  rounds    = 0
  changed   = true
  settle    = false
  release   = false
  loop
    | not (changed and rounds < MAX_ROUNDS) =
      break
    changed = false
    rounds += 1
    settle   = settle or rounds == MAX_ROUNDS
    before   = subst.len!
    failures = Vec.new!
    deferred = Vec.new!
    it = store.all!.iter!.enumerate!
    loop
      Some pair = it.next! else break
      apply pair.0 pair.1 known (release or settle, settle) subst failures $ deferred
    | subst.len! != before                                                =
      changed = true
    | not release and deferred.iter!.any (at -> is_call store $ *at)      =
      release = true
      changed = true
    | not settle and deferred.iter!.any (at -> is_arithmetic store $ *at) =
      settle  = true
      changed = true
  instantiations = grounded store $ subst
  Outcome
    substitution: subst
    failures: failures
    rounds: rounds
    deferred: deferred
    instantiations: instantiations

grounded : &Store -> &Substitution -> Vec crate.instantiation.Instantiation
grounded store subst =
  found = Vec.new!
  it = store.sites!.into_iter!
  loop
    Some site = it.next! else break
    resolved = crate.instantiation.Instantiation.at site.span (subst.resolve (&site.constructor))
    | resolved.is_ground! = found.push resolved
  found

is_call : &Store -> usize -> bool
is_call store at =
  | store.at at is Some held = &held.obligation is Obligation.Callable { .. }
  | _                        = false

is_arithmetic : &Store -> usize -> bool
is_arithmetic store at =
  | store.at at is Some held =
    | &held.obligation is Obligation.Arithmetic { .. } or Obligation.Measured { .. } = true
    | _                                                                              = false
  | _                        = false
```

`apply` discharges one constraint, each through `unify` after expanding aliases. Its phase is
whether the calls are released and whether the round settles:

- `Unify` unifies its two sides.
- `Callable` unifies the callee with the arrow its arguments and result imply; when that
  fails on two declared types, `keep_spine` still unifies argument by argument, so one
  conflict does not leave the rest of the call untyped.
- `Member` for a dependency's method reads the method's declared result off the
  receiver's owner, and is deferred until the owner is known. A method with a member
  scheme is read by `scheme`'s `member_call`, whose bindings `merged` adds; it is deferred
  while an iterator's projection is still unknown, and a call the scheme does not fit gets
  nothing from it.
- Any other `Member` reads a tuple element or a declared field, and is deferred while the
  receiver is unknown.
- `Payload` unifies a constructor pattern's receiver with the constructor's shape, seeing
  through a shared reference, and binds the field by reference when the receiver was one.
- `Element` unifies an element with what the collection yields when drawn from.
- `Measured` hands both operands to the units-of-measure rules.
- `Arithmetic` unifies both operands and the result, seeing through a reference to a
  number.

The last three are deferred while an operand is still a hole, outside settle mode.

```voltaic
apply : usize -> &crate.constraint.Constraint -> &crate.declarations.Declarations -> (bool, bool) -> &mut Substitution -> &mut Vec Failure -> &mut Vec usize -> ()
apply at c known phase subst failures deferred =
  release = phase.0
  settle  = phase.1
  | &c.obligation is Obligation.Unify { left, right, .. }                                                            =
    | unify (&known.expand left) (&known.expand right) subst is Err m = failures.push (Failure at: at mismatch: m)
  | &c.obligation is Obligation.Callable { callee, args, result, .. }                                                =
    shape  = known.expand callee
    lent   = lent_arguments (&shape) args.as_slice! known release subst
    passed = lent.0
    | lent.1 = deferred.push at
    expected = known.expand (&arrow_of passed.as_slice! result)
    | unify (&shape) (&expected) subst is Err m =
      | declared_conflict known $ &m = keep_spine (&shape) passed.as_slice! result subst
      failures.push (Failure at: at mismatch: m)
  | &c.obligation is Obligation.Member { recv, name, args, result, .. } and c.provenance.reason == Reason.MethodCall =
    resolved = subst.resolve recv
    | owner_of (&resolved) is Some owner and known.foreign_scheme (&owner) name is Some scheme                                             =
      | crate.scheme.member_call at scheme (&resolved) args.as_slice! known subst 0 is Some found =
        merged found.0 subst
        | &found.1 is Some answer =
          _kept = unify result answer subst
        | _                       = deferred.push at
        ()
      | _                                                                                         = ()
    | owner_of (&resolved) is Some owner and known.foreign_method_at (&owner) name (type_arguments $ &resolved).as_slice! is Some declared =
      | unify result (&declared) subst is Err m = failures.push (Failure at: at mismatch: m)
    | _                                                                                                                                    = deferred.push at
  | &c.obligation is Obligation.Member { recv, name, result, .. }                                                    =
    resolved = subst.resolve recv
    bound    = c.provenance.reason == Reason.ElementOf
    | tuple_element (&resolved) name bound is Some element                                                                        =
      | unify result (&element) subst is Err m = failures.push (Failure at: at mismatch: m)
    | owner_of (&resolved) is Some owner and known.field_at (&owner) name (type_arguments $ &resolved).as_slice! is Some declared =
      | unify result (&declared) subst is Err m = failures.push (Failure at: at mismatch: m)
    | not bound                                                                                                                   = deferred.push at
  | &c.obligation is Obligation.Payload { recv, shape, field, result, .. }                                           =
    resolved = known.expand (&subst.resolve recv)
    under    = beneath $ &resolved
    target   = under.clone!.unwrap_or resolved
    | holds_shape (&target) shape =
      | unify (&target) shape subst is Err m = failures.push (Failure at: at mismatch: m)
      | _                                    =
        bound =
          | under.is_some! = Ty.applied "&" (vec $ field.clone!)
          | _              = field.clone!
        | unify result (&bound) subst is Err m = failures.push (Failure at: at mismatch: m)
  | &c.obligation is Obligation.Element { collection, element, .. }                                                  =
    resolved = known.expand (&subst.resolve collection)
    | resolved.drawn! is Some drawn =
      | unify element (&drawn) subst is Err m = failures.push (Failure at: at mismatch: m)
      ()
    | _                             =
      | not settle and pending (&resolved) = deferred.push at
      ()
  | &c.obligation is Obligation.Measured { lhs, rhs, result, product, units }                                        =
    l = known.expand (&subst.resolve lhs)
    r = known.expand (&subst.resolve rhs)
    | not settle and (pending (&l) or pending (&r)) =
      deferred.push at
      ()
    | _                                             =
      it = (crate.measure.settled (&l) (&r) result (*product) units).into_iter!
      loop
        Some pair = it.next! else break
        | unify (&pair.0) (&pair.1) subst is Err m = failures.push (Failure at: at mismatch: m)
      ()
  | &c.obligation is Obligation.Arithmetic { lhs, rhs, result, .. }                                                  =
    l       = known.expand (&subst.resolve lhs)
    r       = known.expand (&subst.resolve rhs)
    numeric = borrowed_numeric (&l) or borrowed_numeric (&r)
    | not numeric and not settle and (pending (&l) or pending (&r)) =
      deferred.push at
      ()
    | _                                                             =
      operand =
        | numeric = (beneath $ &l).unwrap_or l
        | _       = l
      other =
        | numeric = (beneath $ &r).unwrap_or r
        | _       = r
      | unify (&operand) (&other) subst is Err m = failures.push (Failure at: at mismatch: m)
      | unify result (&operand) subst is Err m   = failures.push (Failure at: at mismatch: m)
      ()
```

The helpers `apply` reads types with. `merged` adds a member scheme's bindings of the
program's own holes to the solve's substitution, keeping what is already bound where they
disagree and leaving out any that still names one of the scheme's variables. `type_arguments` lists a constructor's arguments
seen through references; `beneath` unwraps a shared reference; `borrowed_numeric` is a
reference to a number; and `pending` is a hole, or a reference to one. `NUMERIC` lists
Rust's numeric types. `holds_shape` checks that a receiver has a constructor pattern's
name and arity, `tuple_element` reads a positional field of a tuple, through a reference
when the pattern binds by reference, and `is_tuple` tests for one.

```voltaic
merged : Substitution -> &mut Substitution -> ()
merged local subst =
  it = local.bound_variables!.into_iter!
  loop
    Some v = it.next! else break
    bound = local.resolve (&Ty.hole v)
    | v.index! < crate.scheme.SCHEME_BASE and crate.scheme.unquantified (&bound) =
      _kept = unify (&Ty.hole v) (&bound) subst

type_arguments : &Ty -> Vec Ty
type_arguments t =
  | t is Ty.Con { name, args, .. } and (name == "&" or name == "&mut") and args.len! == 1 = type_arguments $ &args[0]
  | _                                                                                     =
    | t is Ty.Con { args, .. } = args.clone!
    | _                        = Vec.new!

beneath : &Ty -> Option Ty
beneath t =
  | t is Ty.Con { name, args, .. } =
    | name == "&" and args.len! == 1 = Some $ args[0].clone!
    | _                              = None
  | _                              = None

pub(crate) borrowed_numeric : &Ty -> bool
borrowed_numeric t =
  | beneath t is Some (Ty.Con { name, args, .. }) and args.is_empty! and NUMERIC.contains (&name.as_str!) = true
  | _                                                                                                     = false

pending t =
  | t is Ty.Hole _ = true
  | _              =
    | beneath t is Some (Ty.Hole _) = true
    | _                             = false

pub(crate) const NUMERIC : [&str; 14] = ["i8", "i16", "i32", "i64", "i128", "isize", "u8", "u16", "u32", "u64", "u128", "usize", "f32", "f64"]

holds_shape : &Ty -> &Ty -> bool
holds_shape resolved shape =
  | resolved is Ty.Con { name, args, .. } =
    | shape is Ty.Con { name = expected, args = wanted, .. } = name == expected and args.len! == wanted.len!
    | _                                                      = false
  | _                                     = false

tuple_element : &Ty -> &str -> bool -> Option Ty
tuple_element resolved field bound =
  | resolved is Ty.Con { name, args, .. } =
    | (name == "&" or name == "&mut") and args.len! == 1 =
      | bound and not is_tuple (&args[0]) = None
      | _                                 =
        element = tuple_element (&args[0]) field false
        | bound = Some $ Ty.applied name (vec element)
        | _     = Some element
    | name != crate.ty.TUPLE                             = None
    | _                                                  =
      index : usize = field.parse!.ok!
      (args.get index).cloned!
  | _                                     = None

is_tuple : &Ty -> bool
is_tuple (Ty.Con { name, .. }) = name == crate.ty.TUPLE
is_tuple _ = false
```

`receiver_owner` names the type whose member is accessed at a span, which is how the
emitter finds a method's owner, and `owner_of` reads that name through references.
`receivers` lists every method call whose receiver's type is solved, with that type's name,
so termination can tell a method of the receiver's own type from a same-named method of
another type ([#737](https://github.com/Industrial/voltaic/issues/737)).
`declared_conflict` is a ground conflict between two types the program declares, which is
when `apply` keeps the call's spine.

```voltaic
pub receiver_owner : &Store -> &Outcome -> Span -> Option String
receiver_owner store outcome at = 'done
  it = store.all!.into_iter!
  loop
    Some c = it.next! else break
    | &c.obligation is Obligation.Member { recv, .. } and c.provenance.span == at =
      break 'done ~owner_of $ &outcome.resolved recv
  None

pub receivers : &Store -> &Outcome -> Vec (Span, String)
receivers store outcome =
  found = Vec.new!
  it = store.all!.into_iter!
  loop
    Some c = it.next! else break
    | &c.obligation is Obligation.Member { recv, .. } and c.provenance.reason == Reason.MethodCall and owner_of (&outcome.resolved recv) is Some owner = found.push (c.provenance.span, owner)
  found

pub owner_of : &Ty -> Option String
owner_of resolved =
  | resolved is Ty.Con { name, args, .. } =
    | name == "&" and args.len! == 1 or name == "&mut" and args.len! == 1 = ~owner_of $ &args[0]
    | name == crate.ty.TUPLE                                              = None
    | _                                                                   = Some $ name.clone!
  | _                                     = None

declared_conflict : &crate.declarations.Declarations -> &Mismatch -> bool
declared_conflict known m =
  | not m.is_ground_conflict! = false
  | _                         =
    | &m.left is Ty.Con { name = left, .. } and &m.right is Ty.Con { name = right, .. } = known.types.contains left and known.types.contains right
    | _                                                                                 = false

keep_spine : &Ty -> &[Ty] -> &Ty -> &mut Substitution -> ()
keep_spine callee args result subst =
  cursor = subst.resolve callee
  'done
    it = args.iter!
    loop
      Some passed = it.next! else break
      Ty.Con {
        args = parts,
        ..
      } = cursor.clone! else break 'done ()
      | not cursor.is_arrow! =
        break 'done ()
      _kept  = (unify (&parts[0]) passed subst).is_ok!
      cursor = subst.resolve (&parts[1])
    _kept = (unify (&cursor) result subst).is_ok!
```

`lent_arguments` is what lets an argument written bare reach a parameter typed `&T` or
`&mut T` ([doc 141 §6](<../../../docs/140 - 141 - What Is Implicit.md#6-514--borrows-inferred-at-call-sites>)):
where the parameter, read through the substitution, is a reference to a constructor and the
argument is already a value of that same constructor, the argument stands in the call's
arrow behind the parameter's reference, so the referent is unified with the argument's own
type rather than the argument with the reference. An argument that is still a hole there
could be either, so until the calls are released it waits: the parameter stands in its
place, which binds nothing, and the call is deferred, answered by the `true` beside the
arrow. Once released, or for any other argument, it stands as it is written: a reference,
a function, or a value of another type, such as the `String` a `&str` parameter receives
by deref coercion. A call that unified before unifies the same way, so only a call that
failed or waited changes, and the argument's own type stays visible to the driver, which
decides the `&a` from it.

```voltaic
lent_arguments : &Ty -> &[Ty] -> &crate.declarations.Declarations -> bool -> &Substitution -> (Vec Ty, bool)
lent_arguments callee args known release subst =
  found   = Vec.new!
  waiting = false
  cursor  = subst.resolve callee
  it = args.iter!
  loop
    Some passed = it.next! else break
    | not cursor.is_arrow! =
      found.push passed.clone!
      ()
    | _                    =
      Ty.Con {
        args = parts,
        ..
      } = cursor.clone! else break
      wanted = known.expand (&subst.resolve (&parts[0]))
      seen   = known.expand (&subst.resolve passed)
      | lent_by (&wanted) (&seen) is Some reference                       = found.push (Ty.applied reference.as_str! (vec $ passed.clone!))
      | not release and seen is Ty.Hole _ and (refers $ &wanted).is_some! =
        waiting = true
        found.push wanted.clone!
      | _                                                                 = found.push passed.clone!
      cursor = subst.resolve (&parts[1])
  (found, waiting)

lent_by : &Ty -> &Ty -> Option String
lent_by wanted seen =
  held = refers wanted
  | seen is Ty.Con { name = offered, .. } =
    | offered == "&" or offered == "&mut" or offered == crate.ty.ARROW or *offered != held.1 = None
    | _                                                                                      = Some held.0
  | _                                     = None

refers : &Ty -> Option (String, String)
refers wanted =
  | wanted is Ty.Con { name = reference, args = referent } =
    | reference != "&" and reference != "&mut" or referent.len! != 1 = None
    | _                                                              =
      | &referent[0] is Ty.Con { name = held, .. } = Some (reference.clone!, held.clone!)
      | _                                          = None
  | _                                                      = None
```

`is_contradiction` decides which failures are reported: a scalar conflict always, and a
ground conflict only when its constraint unifies written types directly. Anything else may
be a gap in Lattice's model of Rust, and rustc is left to judge it
([doc 86 §3](<../../../docs/86 - Voltaic 2.md#3-the-judgement>)). One such gap is a deref
coercion: `derefs` says the two names are an owned type and the type it derefs to (`DEREFS`,
such as `String` and `str`), which unification cannot reconcile but rustc does where a
`&String` meets a written `&str` ([#773](https://github.com/Industrial/voltaic/issues/773)).
`arrow_of` builds the curried arrow of an argument list and a result.

```voltaic
pub is_contradiction : &Store -> &Failure -> bool
is_contradiction store failure =
  | failure.mismatch.is_scalar_conflict!                                                                  = true
  | not failure.mismatch.is_ground_conflict! or derefs (&failure.mismatch.left) (&failure.mismatch.right) = false
  | _                                                                                                     =
    | store.at failure.at is Some held = held.obligation.is_written!
    | _                                = false

derefs : &Ty -> &Ty -> bool
derefs left right =
  | left is Ty.Con { name = one, .. } and right is Ty.Con { name = other, .. } = DEREFS.iter!.any (pair -> pair.0 == one.as_str! and pair.1 == other.as_str! or pair.0 == other.as_str! and pair.1 == one.as_str!)
  | _                                                                          = false

const DEREFS : [(&str, &str); 4] = [("String", "str"), ("PathBuf", "Path"), ("OsString", "OsStr"), ("CString", "CStr")]

pub arrow_of : &[Ty] -> &Ty -> Ty
arrow_of args result =
  built = result.clone!
  it = args.iter!.rev!
  loop
    Some a = it.next! else break
    built = Ty.arrow a.clone! built
  built

test "an empty store solves in one round with nothing bound"
  s       = Store.new!
  outcome = solve $ &s
  assert $ outcome.is_solved!
  assert $ outcome.substitution.is_empty!
  assert_eq outcome.rounds 1

test "a single unify constraint is solved"
  mut s = Store.new!
  hole  = s.fresh_hole!
  s.require (Obligation.Unify left: hole.clone! right: (Ty.named "u64")) (0, 3) crate.reason.Reason.LiteralKind
  outcome = solve $ &s
  assert $ outcome.is_solved!
  assert_eq (outcome.resolved (&hole)) (Ty.named "u64")

test "a contradiction is reported against the constraint that caused it"
  mut s = Store.new!
  hole  = s.fresh_hole!
  s.require (Obligation.Unify left: hole.clone! right: (Ty.named "u64")) (0, 3) crate.reason.Reason.LiteralKind
  bad     = s.require (Obligation.Unify left: hole.clone! right: (Ty.named "bool")) (9, 13) crate.reason.Reason.ReturnPosition
  outcome = solve $ &s
  assert $ not outcome.is_solved!
  assert_eq outcome.failures.len! 1
  assert_eq outcome.failures[0].at bad

test "an arrow is built right-associated from the argument list"
  args  = vec (Ty.named "u64") (Ty.named "bool")
  built = arrow_of args.as_slice! $ &Ty.named "char"
  assert_eq built.to_string! "u64 -> bool -> char"

test "a nullary call's expected type is just its result"
  args = Vec.new! : Vec Ty
  assert_eq (arrow_of args.as_slice! $ &Ty.named "u64") (Ty.named "u64")

test "a callable constraint unifies the callee against the arrow its use implies"
  mut s  = Store.new!
  callee = s.fresh_hole!
  s.require (Obligation.Callable callee: callee.clone! args: (vec $ Ty.named "u64") result: (Ty.named "bool")) (0, 8) crate.reason.Reason.CallCallee
  outcome = solve $ &s
  assert $ outcome.is_solved!
  assert_eq (outcome.resolved (&callee)).to_string! "u64 -> bool"

test "a member constraint with no declarations is deferred rather than guessed at"
  mut s = Store.new!
  at = s.require (Obligation.Member
    recv: Ty.named "Cursor"
    name: "pos".to_string!
    args: Vec.new!
    result: Ty.named "usize") (0, 7) crate.reason.Reason.FieldAccess
  outcome = solve $ &s
  assert $ outcome.is_solved!
  assert_eq outcome.deferred (vec at)

test "a member constraint is discharged once the declarations are known"
  mut s = Store.new!
  slot  = s.fresh_hole!
  s.require (Obligation.Member recv: (Ty.named "Point") name: "x".to_string! args: Vec.new! result: slot.clone!) (0, 7) crate.reason.Reason.FieldAccess
  program = (voltaic_parser.parse_source "data Point = Point {{ x : f64, y : f64 }}\n").expect "should parse"
  known   = crate.declarations.collect $ &program
  outcome = solve_with (&s) $ &known
  assert $ outcome.is_solved!
  assert outcome.deferred.is_empty! "a known field must not be deferred"
  assert_eq (outcome.resolved (&slot)) (Ty.named "f64")

test "a member a type does not have is a reported mismatch, not a silence"
  mut s = Store.new!
  s.require (Obligation.Member
    recv: Ty.named "Point"
    name: "x".to_string!
    args: Vec.new!
    result: Ty.named "String") (0, 7) crate.reason.Reason.FieldAccess
  program = (voltaic_parser.parse_source "data Point = Point {{ x : f64, y : f64 }}\n").expect "should parse"
  known   = crate.declarations.collect $ &program
  outcome = solve_with (&s) $ &known
  assert (not outcome.is_solved!) "f64 is not String"

test "the receiver's owner is readable at the access's span"
  mut s = Store.new!
  at = s.require (Obligation.Member
    recv: Ty.named "Cursor"
    name: "pos".to_string!
    args: Vec.new!
    result: Ty.named "usize") (4, 11) crate.reason.Reason.FieldAccess
  _       = at
  outcome = solve $ &s
  assert_eq (receiver_owner (&s) (&outcome) (4, 11)) (Some $ "Cursor".to_string!)

test "a span with no member obligation has no owner"
  mut s = Store.new!
  _ = s.require (Obligation.Member
    recv: Ty.named "Cursor"
    name: "pos".to_string!
    args: Vec.new!
    result: Ty.named "usize") (4, 11) crate.reason.Reason.FieldAccess
  outcome = solve $ &s
  assert_eq (receiver_owner (&s) (&outcome) (99, 100)) None

test "a receiver that never resolved has no owner, rather than a guess"
  mut s = Store.new!
  hole  = s.fresh_hole!
  _ = s.require (Obligation.Member
    recv: hole.clone!
    name: "pos".to_string!
    args: Vec.new!
    result: Ty.named "usize") (4, 11) crate.reason.Reason.FieldAccess
  outcome = solve $ &s
  assert_eq (receiver_owner (&s) (&outcome) (4, 11)) None

test "the owner is seen through a reference, which is what owner_of is for"
  mut s = Store.new!
  borrowed = Ty.Con
    name: "&".to_string!
    args: vec $ Ty.named "Cursor"
  _       = s.require (Obligation.Member recv: borrowed name: "pos".to_string! args: Vec.new! result: (Ty.named "usize")) (4, 11) crate.reason.Reason.FieldAccess
  outcome = solve $ &s
  assert_eq (receiver_owner (&s) (&outcome) (4, 11)) (Some $ "Cursor".to_string!)

test "a field read through a reference resolves to the owner's field"
  mut s = Store.new!
  slot  = s.fresh_hole!
  recv  = Ty.applied "&" (vec $ Ty.named "Point")
  s.require (Obligation.Member recv: recv name: "y".to_string! args: Vec.new! result: slot.clone!) (0, 7) crate.reason.Reason.FieldAccess
  program = (voltaic_parser.parse_source "data Point = Point {{ x : f64, y : f64 }}\n").expect "should parse"
  known   = crate.declarations.collect $ &program
  outcome = solve_with (&s) $ &known
  assert_eq (outcome.resolved (&slot)) (Ty.named "f64")

test "a callable obligation on a type Lattice cannot model reports nothing"
  mut s  = Store.new!
  callee = s.fresh_hole!
  s.require (Obligation.Unify left: callee.clone! right: (Ty.applied "&" (vec $ Ty.named "dyn Fn(i32) -> i32"))) (0, 5) crate.reason.Reason.Ascribed
  s.require (Obligation.Callable callee: callee.clone! args: (vec $ Ty.named "i32") result: (Ty.named "i32")) (6, 9) crate.reason.Reason.CallCallee
  outcome = solve $ &s
  assert (not outcome.is_solved!) "the callable obligation cannot discharge"
  assert (outcome.contradictions (&s)).is_empty! "a modelling gap is not a contradiction"

test "a callable obligation whose nested comparison is ground still reports nothing"
  mut s   = Store.new!
  callee  = s.fresh_hole!
  written = Ty.arrow (Ty.named "impl Fn(u64)") (Ty.named "Tally")
  s.require (Obligation.Unify left: callee.clone! right: written) (0, 5) crate.reason.Reason.Ascribed
  s.require (Obligation.Callable callee: callee.clone! args: (vec $ Ty.named "u64") result: (Ty.named "Tally")) (6, 9) crate.reason.Reason.CallCallee
  outcome = solve $ &s
  assert (not outcome.is_solved!) "impl Fn(u64) is not u64 to this model"
  assert (outcome.contradictions (&s)).is_empty! "the ground pair is inside Lattice's own derivation"

test "two names that are the same type through an alias do not conflict"
  mut s = Store.new!
  s.require (Obligation.Unify left: (Ty.named "Depth") right: (Ty.named "f64")) (0, 5) crate.reason.Reason.Ascribed
  program = (voltaic_parser.parse_source "type Depth = f64\n").expect "should parse"
  known   = crate.declarations.collect $ &program
  outcome = solve_with (&s) $ &known
  assert outcome.is_solved! "an alias is transparent, as it is to rustc"

test "a written &str over a body's &String is a deref coercion, not a contradiction"
  mut s = Store.new!
  s.require (Obligation.Unify
    left: Ty.applied "&" (vec $ Ty.named "String")
    right: Ty.applied "&" (vec $ Ty.named "str")) (0, 5) crate.reason.Reason.Ascribed
  outcome = solve $ &s
  assert (not outcome.is_solved!) "Lattice does not model the coercion"
  assert (outcome.contradictions (&s)).is_empty! "rustc accepts &String where &str is written"

test "a genuine ground conflict is reported as a contradiction"
  mut s = Store.new!
  hole  = s.fresh_hole!
  s.require (Obligation.Unify left: hole.clone! right: (Ty.named "u64")) (0, 3) crate.reason.Reason.Ascribed
  s.require (Obligation.Unify left: hole.clone! right: (Ty.named "bool")) (9, 13) crate.reason.Reason.EquationBody
  outcome = solve $ &s
  assert_eq (outcome.contradictions (&s)).len! 1

test "the driver never exceeds its round bound"
  mut s        = Store.new!
  mut previous = s.fresh_hole!
  it = (0..64).into_iter!
  loop
    Some _step = it.next! else break
    next = s.fresh_hole!
    s.require (Obligation.Unify left: previous.clone! right: next.clone!) (0, 1) crate.reason.Reason.EquationBody
    previous = next
  outcome = solve $ &s
  assert (outcome.rounds <= MAX_ROUNDS) "{outcome.rounds} rounds"

test "a chain of holes collapses to the concrete type at its end"
  mut s  = Store.new!
  first  = s.fresh_hole!
  middle = s.fresh_hole!
  s.require (Obligation.Unify left: first.clone! right: middle.clone!) (0, 1) crate.reason.Reason.EquationBody
  s.require (Obligation.Unify left: middle.clone! right: (Ty.named "u64")) (2, 3) crate.reason.Reason.LiteralKind
  outcome = solve $ &s
  assert $ outcome.is_solved!
  assert_eq (outcome.resolved (&first)) (Ty.named "u64")
```

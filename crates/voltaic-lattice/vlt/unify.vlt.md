# Unification

`unify` makes two types equal by extending a substitution, and answers a `Mismatch` when
they cannot be. It is first-order unification with an occurs check, extended for
applications of a type variable and for tuples that may be a type alias
([doc 92 Leaf 3](<../../../docs/92 - 94 - The Lattice Crate.md#leaf-3--unification-generalisation-instantiation>),
[§10.7](<../../../docs/92 - 94 - The Lattice Crate.md#107-the-occurs-check-is-not-enough-on-its-own>)).

```voltaic
import crate.ty.{ARROW, TUPLE, Ty}
```

A `Mismatch` holds the two types that would not unify and whether the failure was the
occurs check. The driver uses its predicates to decide whether to report it:
`is_ground_conflict` is two distinct nullary constructors, and `is_scalar_conflict` is two
different scalars, seen through any references. Anything less certain may be a gap in
Lattice's model of Rust, which rustc settles instead
([doc 86 §3](<../../../docs/86 - Voltaic 2.md#3-the-judgement>)).

```voltaic
@derive Debug Clone PartialEq Eq
pub data Mismatch
  pub left   Ty
  pub right  Ty
  pub occurs bool

  pub is_cycle : bool
  is_cycle = occurs

  pub is_ground_conflict : bool
  is_ground_conflict =
    | occurs = false
    | _           =
      | &left is Ty.Con { name = left_name, args = left_args, .. } and &right is Ty.Con { name = right_name, args = right_args, .. } = left_args.is_empty! and right_args.is_empty! and left_name != right_name
      | _                                                                                                                                      = false

  pub is_scalar_conflict : bool
  is_scalar_conflict =
    | occurs = false
    | _           =
      | (scalar_under $ &left) is Some one =
        | (scalar_under $ &right) is Some other = one != other
        | _                                          = false
      | _                                       = false
```

`scalar_under` strips references and answers the name of a numeric type, `bool`, `char`
or `str`, if that is what is underneath.

```voltaic
SCALARS : [&str; 3] = ["bool", "char", "str"]

scalar_under : &Ty -> Option (&str)
scalar_under t =
  | t is Ty.Con { name, args, .. } and (name == "&" or name == "&mut") and args.len! == 1 = ~scalar_under $ &args[0]
  | _                                                                                     =
    | t is Ty.Con { name, args, .. } and args.is_empty! and (crate.driver.NUMERIC.contains (&name.as_str!) or SCALARS.contains (&name.as_str!)) = Some $ name.as_str!
    | _                                                                                                                                         = None
```

`between` builds an ordinary mismatch and `cycle` one from the occurs check.

```voltaic
pub Mismatch.between : &Ty -> &Ty -> Self
Mismatch.between left right = Mismatch left: left.clone! right: right.clone! occurs: false

pub Mismatch.cycle : Variable -> &Ty -> Self
Mismatch.cycle v right = Mismatch
  left: Ty.hole v
  right: right.clone!
  occurs: true
```

`unify` resolves both sides first, so it always compares what is known. Equal types
succeed; a hole on either side is bound to the other; a tuple meeting a name it may be an
alias of binds the tuple's root variable to the name, so the name is what is kept; an
application of a variable goes to `unify_applied`; and two constructors go to
`unify_constructors`.

```voltaic
pub unify : &Ty -> &Ty -> &mut Substitution -> Result () Mismatch
unify left right subst =
  l = subst.resolve left
  r = subst.resolve right
  | l == r = Ok ()
  | _      =
    | l is Ty.Hole v = ~bind v (&r) subst
    | _              =
      | r is Ty.Hole v = ~bind v (&l) subst
      | _              =
        | may_alias (&l) $ &r = ~rename left (&r) subst
        | may_alias (&r) $ &l = ~rename right (&l) subst
        | _                   =
          | &l is Ty.Apply { head, args, .. } = ~unify_applied (*head) args.as_slice! (&r) subst
          | _                                 =
            | &r is Ty.Apply { head, args, .. } = ~unify_applied (*head) args.as_slice! (&l) subst
            | _                                 = ~unify_constructors (&l) (&r) subst
```

`may_alias` says whether a resolved type, a tuple or a constructor with tuples inside,
could be the expansion of a named type. `rename` binds the variable at the root of the
original side to the name, unless the name mentions it, and `root` follows a chain of
hole-to-hole bindings to its end. `bind` is where the occurs check lives: a variable is
never bound to a type that contains it.

```voltaic
may_alias : &Ty -> &Ty -> bool
may_alias seen named = 'done
  | seen is Ty.Con { name, args, .. } and named is Ty.Con { name = other, args = rest, .. } =
    | name == TUPLE =
      break 'done ~other != TUPLE and other != ARROW and other != "&" and other != "&mut"

    | name == other and args.len! == rest.len! =
      break 'done ~(args.iter!.zip rest.iter!).all (p -> p.0 == p.1 or may_alias p.0 p.1)
  false

rename : &Ty -> &Ty -> &mut Substitution -> Result () Mismatch
rename side named subst =
  | root side subst is Some v and not named.holes!.contains (&v) = subst.bind v named.clone!
  Ok ()

root : &Ty -> &Substitution -> Option Variable
root t subst =
  | t is Ty.Hole v =
    | subst.get v is Some next and next is Ty.Hole _ and next != t = ~root next subst
    | _                                                            = Some $ *v
  | _              = None

bind : Variable -> &Ty -> &mut Substitution -> Result () Mismatch
bind v t subst =
  | t.holes!.contains (&v) = Err $ Mismatch.cycle v t
  | _                      =
    subst.bind v t.clone!
    Ok ()
```

`unify_applied` unifies `f a1 … an` with another type. Against a constructor with at least
`n` arguments, the head takes the constructor with its first `n` arguments removed and the
arguments unify with those; against another application of the same arity, the heads are
made equal and the arguments unify pairwise
([doc 115 §2](<../../../docs/115 - 117 - Kinds Beyond One Argument.md#2-kinds-are-still-arity-and-they-are-read-from-use>)).

```voltaic
unify_applied : Variable -> &[Ty] -> &Ty -> &mut Substitution -> Result () Mismatch
unify_applied head args other subst =
  arity = args.len!
  | other is Ty.Con { name, args = rest, .. }                      =
    | rest.len! < arity = Err $ Mismatch.between (&Ty.apply head args.to_vec!) other
    | _                 =
      (bind head (&Ty.applied name rest[arity..rest.len!].to_vec!) subst)?
      ~unify_all args (&rest[0..arity]) subst
  | other is Ty.Apply { head = other_head, args = other_args, .. } =
    | other_args.len! != arity = Err $ Mismatch.between (&Ty.apply head args.to_vec!) other
    | _                        =
      | *other_head != head = bind head (&Ty.hole (*other_head)) subst
      ~unify_all args other_args.as_slice! subst
  | _                                                              = Err $ Mismatch.between (&Ty.apply head args.to_vec!) other
```

`unify_constructors` requires the same name and arity and unifies the arguments in order,
stopping at the first that fails: the module propagates errors implicitly, so each call
returns its mismatch. `unify_all` does the same for two lists, which must have equal
length.

```voltaic
unify_constructors : &Ty -> &Ty -> &mut Substitution -> Result () Mismatch
unify_constructors l r subst =
  | l is Ty.Con { name = left_name, args = left_args, .. } and r is Ty.Con { name = right_name, args = right_args, .. } =
    | left_name != right_name or left_args.len! != right_args.len! = Err $ Mismatch.between l r
    | _                                                            =
      it = left_args.iter!.zip right_args.iter!
      loop
        Some pair = it.next! else break
        unify pair.0 pair.1 subst
      Ok ()
  | _                                                                                                                   = Err $ Mismatch.between l r

pub unify_all : &[Ty] -> &[Ty] -> &mut Substitution -> Result () Mismatch
unify_all left right subst =
  | left.len! != right.len! = Err $ Mismatch.between (&Ty.applied "..." left.to_vec!) (&Ty.applied "..." right.to_vec!)
  | _                       =
    it = left.iter!.zip right.iter!
    loop
      Some pair = it.next! else break
      unify pair.0 pair.1 subst
    Ok ()

test "a tuple meets a name it may be an alias of, and the name is kept"
  mut s = Substitution.new!
  h     = Ty.hole $ Variable.new 0
  pair  = Ty.tuple $ vec (Ty.hole $ Variable.new 1) (Ty.hole $ Variable.new 2)
  assert $ (unify (&h) (&pair) $ &mut s).is_ok!
  assert $ (unify (&h) (&Ty.named "Span") $ &mut s).is_ok!
  assert_eq (s.resolve (&h)) (Ty.named "Span")
  assert $ (unify (&h) (&pair) $ &mut s).is_ok!
  assert_eq (s.resolve (&h)) (Ty.named "Span")

test "a tuple inside a constructor meets the alias the same way"
  mut s   = Substitution.new!
  h       = Ty.hole $ Variable.new 0
  wrapped = Ty.applied "Option" (vec $ Ty.tuple $ vec (Ty.named "usize") (Ty.named "usize"))
  named   = Ty.applied "Option" (vec $ Ty.named "Span")
  assert $ (unify (&h) (&wrapped) $ &mut s).is_ok!
  assert $ (unify (&h) (&named) $ &mut s).is_ok!
  assert_eq (s.resolve (&h)) named

test "a tuple against an arrow, a reference or another tuple is still a mismatch"
  pair = Ty.tuple $ vec (Ty.named "u8") (Ty.named "u8")
  assert $ (unify (&pair) (&Ty.arrow (Ty.named "u8") (Ty.named "u8")) $ &mut Substitution.new!).is_err!
  assert $ (unify (&pair) (&Ty.applied "&" (vec $ Ty.named "u8")) $ &mut Substitution.new!).is_err!
  assert $ (unify (&pair) (&Ty.tuple (vec (Ty.named "u8") (Ty.named "bool"))) $ &mut Substitution.new!).is_err!

test "two distinct ground names are a ground conflict"
  m = Mismatch.between (&Ty.named "bool") (&Ty.named "u64")
  assert $ m.is_ground_conflict!

test "a conflict involving an applied type is not ground"
  m = Mismatch.between (&Ty.applied "&" (vec $ Ty.named "u64")) (&Ty.named "u64")
  assert (not m.is_ground_conflict!) "a wrapper may be Lattice's own modelling gap"

test "an arrow against a trait object is not a ground conflict"
  arrow = Ty.arrow (Ty.named "i32") (Ty.named "i32")
  m     = Mismatch.between (&arrow) (&Ty.applied "&" (vec $ Ty.named "dyn Fn(i32) -> i32"))
  assert (not m.is_ground_conflict!) "Rust's callable types are not arrows in this model"

test "a cycle is never a ground conflict"
  m = Mismatch.cycle (Variable.new 0) (&Ty.named "u64")
  assert $ not m.is_ground_conflict!

test "two scalars are in conflict behind any reference"
  m = Mismatch.between (&Ty.applied "&" (vec $ Ty.named "str")) (&Ty.named "i32")
  assert $ not m.is_ground_conflict!
  assert $ m.is_scalar_conflict!

test "a reference to a scalar is not in conflict with the scalar"
  m = Mismatch.between (&Ty.applied "&" (vec $ Ty.named "u64")) (&Ty.named "u64")
  assert $ not m.is_scalar_conflict!

test "a name that is not a scalar is never a scalar conflict"
  assert (not (Mismatch.between (&Ty.named "String") (&Ty.named "str")).is_scalar_conflict!) "deref coercion"
  assert (not (Mismatch.between (&Ty.named "T") (&Ty.named "i32")).is_scalar_conflict!) "an uninstantiated parameter is Lattice's own"

test "two identical concrete types unify with no binding"
  mut s = Substitution.new!
  assert $ (unify (&Ty.named "u64") (&Ty.named "u64") $ &mut s).is_ok!
  assert $ s.is_empty!

test "a hole unifies with a concrete type by binding"
  mut s = Substitution.new!
  assert $ (unify (&Ty.hole (Variable.new 0)) (&Ty.named "u64") $ &mut s).is_ok!
  assert_eq (s.get (&Variable.new 0)) (Some $ &Ty.named "u64")

test "a hole on the right binds just as well"
  mut s = Substitution.new!
  assert $ (unify (&Ty.named "bool") (&Ty.hole (Variable.new 3)) $ &mut s).is_ok!
  assert_eq (s.get (&Variable.new 3)) (Some $ &Ty.named "bool")

test "two different concrete types do not unify"
  mut s   = Substitution.new!
  outcome = unify (&Ty.named "u64") (&Ty.named "bool") $ &mut s
  assert $ outcome.is_err!
  assert $ not outcome.unwrap_err!.is_cycle!

test "constructors unify argument by argument"
  mut s = Substitution.new!
  left  = Ty.applied "Option" (vec $ Ty.hole $ Variable.new 0)
  right = Ty.applied "Option" (vec $ Ty.named "char")
  assert $ (unify (&left) (&right) $ &mut s).is_ok!
  assert_eq (s.get (&Variable.new 0)) (Some $ &Ty.named "char")

test "constructors of different arity do not unify"
  mut s = Substitution.new!
  left  = Ty.applied "Result" (vec (Ty.named "u64") (Ty.named "String"))
  right = Ty.applied "Result" (vec $ Ty.named "u64")
  assert $ (unify (&left) (&right) $ &mut s).is_err!

test "an arrow unifies with an arrow, both sides"
  mut s = Substitution.new!
  left  = Ty.arrow (Ty.hole $ Variable.new 0) (Ty.hole $ Variable.new 1)
  right = Ty.arrow (Ty.named "u64") (Ty.named "bool")
  assert $ (unify (&left) (&right) $ &mut s).is_ok!
  assert_eq (s.get (&Variable.new 0)) (Some $ &Ty.named "u64")
  assert_eq (s.get (&Variable.new 1)) (Some $ &Ty.named "bool")

test "an application against a constructor binds the head to the rest and the argument to the first"
  mut s    = Substitution.new!
  applied  = Ty.apply (Variable.new 0) (vec $ Ty.hole $ Variable.new 1)
  concrete = Ty.applied "Result" (vec (Ty.named "u8") (Ty.named "E"))
  assert $ (unify (&applied) (&concrete) $ &mut s).is_ok!
  assert_eq (s.get (&Variable.new 0)) (Some $ &Ty.applied "Result" (vec $ Ty.named "E"))
  assert_eq (s.get (&Variable.new 1)) (Some $ &Ty.named "u8")
  assert_eq (s.resolve (&applied)) concrete

test "a constructor against an application unifies the same way round"
  mut s    = Substitution.new!
  applied  = Ty.apply (Variable.new 0) (vec $ Ty.named "char")
  concrete = Ty.applied "Option" (vec $ Ty.named "char")
  assert $ (unify (&concrete) (&applied) $ &mut s).is_ok!
  assert_eq (s.get (&Variable.new 0)) (Some $ &Ty.named "Option")

test "an application against a nullary constructor does not unify"
  mut s   = Substitution.new!
  applied = Ty.apply (Variable.new 0) (vec $ Ty.named "u8")
  assert $ (unify (&applied) (&Ty.named "u8") $ &mut s).is_err!

test "two applications unify head to head and argument to argument"
  mut s = Substitution.new!
  left  = Ty.apply (Variable.new 0) (vec $ Ty.hole $ Variable.new 2)
  right = Ty.apply (Variable.new 1) (vec $ Ty.named "u8")
  assert $ (unify (&left) (&right) $ &mut s).is_ok!
  assert $ (unify (&right) (&Ty.applied "Vec" (vec $ Ty.named "u8")) $ &mut s).is_ok!
  assert_eq (s.resolve (&left)) (Ty.applied "Vec" (vec $ Ty.named "u8"))

test "one variable applied twice must agree with itself"
  mut s = Substitution.new!
  left  = Ty.apply (Variable.new 0) (vec $ Ty.hole $ Variable.new 1)
  right = Ty.apply (Variable.new 0) (vec $ Ty.named "u8")
  assert $ (unify (&left) (&right) $ &mut s).is_ok!
  assert_eq (s.get (&Variable.new 1)) (Some $ &Ty.named "u8")
  assert_eq (s.get (&Variable.new 0)) None

test "the occurs check refuses an infinite type"
  mut s   = Substitution.new!
  cyclic  = Ty.applied "Vec" (vec $ Ty.hole $ Variable.new 0)
  outcome = unify (&Ty.hole (Variable.new 0)) (&cyclic) $ &mut s
  assert $ outcome.is_err!
  assert $ outcome.unwrap_err!.is_cycle!

test "unification is transitive through two holes"
  mut s = Substitution.new!
  assert $ (unify (&Ty.hole (Variable.new 0)) (&Ty.hole (Variable.new 1)) $ &mut s).is_ok!
  assert $ (unify (&Ty.hole (Variable.new 1)) (&Ty.named "u64") $ &mut s).is_ok!
  assert_eq (s.resolve (&Ty.hole (Variable.new 0))) (Ty.named "u64")

test "unifying two lists pairs them up"
  mut s = Substitution.new!
  left  = vec (Ty.hole $ Variable.new 0) (Ty.named "bool")
  right = vec (Ty.named "u64") (Ty.named "bool")
  assert $ (unify_all left.as_slice! right.as_slice! $ &mut s).is_ok!
  assert_eq (s.get (&Variable.new 0)) (Some $ &Ty.named "u64")

test "unifying lists of different length fails"
  mut s = Substitution.new!
  left  = vec $ Ty.named "u64"
  right = vec (Ty.named "u64") (Ty.named "bool")
  assert (unify_all left.as_slice! right.as_slice! $ &mut s).is_err!
```

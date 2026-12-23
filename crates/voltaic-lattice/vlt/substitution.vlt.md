# The substitution

A `Substitution` is what unification produces: a map from each variable it has decided to
the type it decided. Resolving a type through it replaces every bound hole, following
chains of bindings, until only constructors and unbound holes remain
([doc 92 §1.1](<../../../docs/92 - 94 - The Lattice Crate.md#11-one-crate-four-engines-one-solve-loop>)).

```voltaic
import crate::ty::Ty
```

The bindings live in a `BTreeMap`, so iteration and `bound_variables` come back in index
order. `bind` records one decision and `get` reads one back. `resolve` rebuilds a type
with every hole replaced: a bound hole resolves to whatever its binding resolves to (a
hole bound to itself stops there), a constructor resolves its arguments, and an
application of a variable resolves its arguments and hands the result to `flatten`.

```voltaic
@derive Debug Clone Default PartialEq Eq
pub data Substitution
  bound (BTreeMap Variable Ty)

  pub get : &Variable -> Option (&Ty)
  get v = ~bound.get v

  pub bind : &mut Self -> Variable -> Ty -> ()
  bind v t =
    bound.insert v t
    ()

  pub resolve : &Self -> &Ty -> Ty
  resolve t =
    | t is Ty::Hole v                   =
      | it.get v is Some found =
        | found == t = t.clone ()
        | _          = it.resolve found
      | _                        = t.clone ()
    | t is Ty::Con { name, args, .. }   = Ty::Con {
      name = name.clone (),
      args = (args.iter ().map (\a -> it.resolve a)).collect (),
    }
    | t is Ty::Nil                      = Ty::Nil
    | t is Ty::Apply { head, args, .. } = flatten (*head) ((args.iter ().map (\a -> it.resolve a)).collect ()) it

  pub len : usize
  len = bound.len ()

  pub is_empty : bool
  is_empty = bound.is_empty ()

  pub bound_variables : Vec Variable
  bound_variables = bound.keys ().copied ().collect ()

pub Substitution::new : Self
Substitution::new = Substitution {
  bound = BTreeMap::new (),
}
```

`flatten` settles an application `f a` once its head is known. A head bound to a
constructor absorbs the arguments in front of its own, so `Result E` applied to `u8`
becomes `Result u8 E`; a head bound to another variable renames the application; an
unbound head leaves it as an application
([doc 115 §2](<../../../docs/115 - 117 - Kinds Beyond One Argument.md#2-kinds-are-still-arity-and-they-are-read-from-use>)).

```voltaic
flatten : Variable -> Vec Ty -> &Substitution -> Ty
flatten head applied subst =
  | subst.resolve (&Ty::hole head) is Ty::Con { name, args, .. } =
    mut whole = applied
    whole.extend args
    Ty::Con {
      name,
      args = whole,
    }
  | subst.resolve (&Ty::hole head) is Ty::Hole v                 = Ty::apply v applied
  | _                                                            = Ty::apply head applied

test "a fresh substitution binds nothing"
  s = Substitution::new ()
  assert! \-> s.is_empty ()
  assert_eq! \-> s.get (&Variable::new 0) \-> None

test "a bound variable resolves to its type"
  mut s = Substitution::new ()
  s.bind (Variable::new 0) (Ty::named "u64")
  assert_eq! \-> s.resolve (&Ty::hole (Variable::new 0)) \-> Ty::named "u64"

test "resolution follows a chain of bindings"
  mut s = Substitution::new ()
  s.bind (Variable::new 0) (Ty::hole $ Variable::new 1)
  s.bind (Variable::new 1) (Ty::named "bool")
  assert_eq! \-> s.resolve (&Ty::hole (Variable::new 0)) \-> Ty::named "bool"

test "resolution reaches inside a constructor's arguments"
  mut s = Substitution::new ()
  s.bind (Variable::new 0) (Ty::named "char")
  wrapped = Ty::applied "Option" (vec! \-> Ty::hole $ Variable::new 0)
  assert_eq! \-> s.resolve (&wrapped) \-> Ty::applied "Option" (vec! \-> Ty::named "char")

test "an application whose head is bound flattens, its argument first"
  mut s = Substitution::new ()
  s.bind (Variable::new 0) (Ty::applied "Result" (vec! \-> Ty::named "E"))
  s.bind (Variable::new 1) (Ty::named "u8")
  applied = Ty::apply (Variable::new 0) (vec! \-> Ty::hole $ Variable::new 1)
  assert_eq! \-> s.resolve (&applied) \-> Ty::applied "Result" (vec! \-> Ty::named "u8" \-> Ty::named "E")

test "an application whose head is another variable is renamed, not flattened"
  mut s = Substitution::new ()
  s.bind (Variable::new 0) (Ty::hole $ Variable::new 3)
  applied = Ty::apply (Variable::new 0) (vec! \-> Ty::named "u8")
  assert_eq! \-> s.resolve (&applied) \-> Ty::apply (Variable::new 3) (vec! \-> Ty::named "u8")

test "an application whose head is unbound stays an application"
  s       = Substitution::new ()
  applied = Ty::apply (Variable::new 0) (vec! \-> Ty::named "u8")
  assert_eq! \-> s.resolve (&applied) \-> applied

test "an unbound hole resolves to itself"
  s = Substitution::new ()
  assert_eq! \-> s.resolve (&Ty::hole (Variable::new 7)) \-> Ty::hole $ Variable::new 7

test "bound variables come back in index order"
  mut s = Substitution::new ()
  s.bind (Variable::new 2) (Ty::named "u8")
  s.bind (Variable::new 0) (Ty::named "u8")
  assert_eq! \-> s.bound_variables () \-> vec! \-> Variable::new 0 \-> Variable::new 2
```


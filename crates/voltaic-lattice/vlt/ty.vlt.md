# Types

The type representation every engine in Lattice shares. A type is a hole (a variable the
solve has not settled), a named constructor applied to arguments, the unit type, or a
variable constructor applied to arguments, which is how a type of kind `* -> *` is written
before it is known. The type system is rank-1
([doc 92 §1.2](<../../../docs/92 - 94 - The Lattice Crate.md#12-the-type-system-is-rank-1-on-purpose>)),
and a function type is a constructor named `->` rather than a variant of its own
([§10.3](<../../../docs/92 - 94 - The Lattice Crate.md#103-fun-as-a-separate-variant-was-wrong>)).

```voltaic
@!voltaic::propagate

import std::fmt::{Display, Formatter, Result}

import crate::variable::Variable
```

`ARROW` and `TUPLE` are the constructor names of a function type and a tuple.

```voltaic
pub const ARROW : &str = "->"
pub const TUPLE : &str = "(,)"
```

`Ty` is the type. `drawn` is the element type a comprehension draws from a collection,
through a reference when the collection is behind one. `is_arrow` and `is_resolved` test the
shape, and a type is resolved when it holds no hole and no application. `spelled` writes the
type in Voltaic's own surface, with juxtaposed arguments and arrows, which is how `voltaic
sig` shows it; `argument` parenthesises a compound argument. `holes` lists the variables a
type holds, each once and in order, including an application's head.

```voltaic
@derive Debug Clone PartialEq Eq PartialOrd Ord
pub data Ty
  = Hole Variable
  | Con
    name String
    args (Vec Ty)
  | Nil
  | Apply
    head Variable
    args (Vec Ty)

  pub drawn : Option Ty
  drawn =
    | it is Ty::Con { name, args, .. } && args.len () == 1 && DRAWN.contains (&name.as_str ()) = Some $ args[0].clone ()
    | it is Ty::Con { name, args, .. } && args.len () == 1 && (name == "&" || name == "&mut")  =
      inner = args[0].drawn ()
      Some $ Ty::applied name (vec! \-> inner)
    | _                                                                                          = None

  pub is_arrow : bool
  is_arrow =
    | it is Ty::Con { name, args, .. } = name == ARROW && args.len () == 2
    | _                                  = false

  pub is_resolved : bool
  is_resolved =
    | it is Ty::Hole _           = false
    | it is Ty::Con { args, .. } = args.iter ().all (\a -> a.is_resolved ())
    | it is Ty::Nil              = true
    | it is Ty::Apply { .. }     = false

  pub spelled : String
  spelled =
    | it is Ty::Con { name, args, .. } && name != ARROW && name != TUPLE && name != "&" && name != "&mut" && !args.is_empty () && crate::annotation::impl_bound name is None =
      shown = (args.iter ().map (\a -> a.argument ())).collect () : Vec String
      format! \-> "{name} {(.join " " (.as_slice shown))}"
    | it is Ty::Con { name, args, .. } && name == ARROW && args.len () == 2                                                                                                  =
      | args[0].is_arrow () = format! \-> "({args[0].spelled ()}) -> {args[1].spelled ()}"
      | _                   = format! \-> "{args[0].spelled ()} -> {args[1].spelled ()}"
    | it is Ty::Con { name, args, .. } && name == TUPLE                                                                                                                      =
      shown = (args.iter ().map (\a -> a.spelled ())).collect () : Vec String
      | args.len () == 1 = format! \-> "({shown[0]},)"
      | _                = format! \-> "({(.join ", " (.as_slice shown))})"
    | it is Ty::Con { name, args, .. } && (name == "&" || name == "&mut") && args.len () == 1                                                                                =
      separator =
        | name == "&mut" = " "
        | _              = ""
      format! \-> "{name}{separator}{args[0].spelled ()}"
    | it is Ty::Con { name, args, .. }                                                                                                                                       =
      shown = (args.iter ().map (\a -> a.spelled ())).collect () : Vec String
      | args.is_empty () = name.clone ()
      | _                = format! \-> "{name}<{(.join ", " (.as_slice shown))}>"
    | it is Ty::Apply { head, args, .. }                                                                                                                                     =
      shown = (args.iter ().map (\a -> a.argument ())).collect () : Vec String
      format! \-> "{head} {(.join " " (.as_slice shown))}"
    | _                                                                                                                                                                        = it.to_string ()

  argument : String
  argument =
    shown = it.spelled ()
    | it is Ty::Con { name, args, .. } && !args.is_empty () && name != TUPLE = format! \-> "({shown})"
    | it is Ty::Apply { .. }                                                 = format! \-> "({shown})"
    | _                                                                        = shown

  pub holes : Vec Variable
  holes =
    mut found = Vec::new ()
    it.collect_holes (&mut found)
    found

  collect_holes : &Self -> &mut Vec Variable -> ()
  collect_holes out =
    | it is Ty::Hole v                   =
      | !out.contains v = out.push (*v)
    | it is Ty::Con { args, .. }         =
      mut each = args.iter ()
      loop
        Some a = each.next () else break
        a.collect_holes out
    | it is Ty::Nil                      = ()
    | it is Ty::Apply { head, args, .. } =
      | !out.contains head = out.push (*head)
      mut each = args.iter ()
      loop
        Some a = each.next () else break
        a.collect_holes out
    ()
```

The constructors: a hole, a named type, a named type applied to arguments, a variable head
applied to arguments, an arrow, a tuple and the unit.

```voltaic
pub Ty::hole : Variable -> Self
Ty::hole v = Ty::Hole v

pub Ty::named : &str -> Self
Ty::named name = Ty::Con {
  name = name.to_string (),
  args = Vec::new (),
}

pub Ty::applied : &str -> Vec Ty -> Self
Ty::applied name args = Ty::Con {
  name = name.to_string (),
  args,
}

pub Ty::apply : Variable -> Vec Ty -> Self
Ty::apply head args = Ty::Apply {
  head,
  args,
}

pub Ty::arrow : Ty -> Ty -> Self
Ty::arrow from to = Ty::Con {
  name = ARROW.to_string (),
  args = vec! \-> from \-> to,
}

pub Ty::tuple : Vec Ty -> Self
Ty::tuple items = Ty::Con {
  name = TUPLE.to_string (),
  args = items,
}

pub Ty::unit : Self
Ty::unit = Ty::Nil
```

`congruent` compares two types allowing a qualified name to match its own final segment,
so `voltaic_diag::Diagnostic` and `Diagnostic` agree; `same_name` is that rule for names,
with `::` as the only boundary.

```voltaic
pub congruent : &Ty -> &Ty -> bool
congruent left right =
  | left == right =
    return true

  | left is Ty::Con { name = left_name, args = left_args, .. } && right is Ty::Con { name = right_name, args = right_args, .. } =
    | !same_name left_name right_name || left_args.len () != right_args.len () =
      return false
    mut it = right_args.iter ().zip (left_args.iter ())
    loop
      Some pair = it.next () else break
      | !congruent pair.0 pair.1 =
        return false
    return true
  false

same_name : &str -> &str -> bool
same_name left right =
  | left == right =
    return true

  | left.ends_with (&format! \-> "::{right}") =
    return true
  right.ends_with (&format! \-> "::{left}")
```

A type displays the way Rust writes it, with angle brackets, `&` and `&mut`, and an
`impl` bound written as its trait with an associated type.

```voltaic
instance Display Ty
  fmt : &Self -> &mut Formatter<'_> -> Result
  fmt it f =
    | it is Ty::Hole v                   = write! \-> f \-> "{v}"
    | it is Ty::Nil                      = write! \-> f \-> "()"
    | it is Ty::Con { name, args, .. }   =
      | name == ARROW && args.len () == 2 =
        | args[0].is_arrow () =
          return write! \-> f \-> "({args[0]}) -> {args[1]}"
        return write! \-> f \-> "{args[0]} -> {args[1]}"

      | (name == "&" || name == "&mut") && args.len () == 1 =
        separator =
          | name == "&mut" = " "
          | _              = ""
        return write! \-> f \-> "{name}{separator}{args[0]}"

      | name == TUPLE && args.len () == 1 =
        return write! \-> f \-> "({args[0]},)"
      shown = (args.iter ().map (\a -> a.to_string ())).collect () : Vec String
      | name == TUPLE =
        return write! \-> f \-> "({(.join ", " (.as_slice shown))})"

      | args.is_empty () =
        return write! \-> f \-> "{name}"

      | args.len () == 1 && crate::annotation::impl_bound name is Some bound =
        return write! \-> f \-> "{bound.0}<{bound.1} = {shown[0]}>"
      write! \-> f \-> "{name}<{(.join ", " (.as_slice shown))}>"
    | it is Ty::Apply { head, args, .. } =
      shown = (args.iter ().map (\a -> a.to_string ())).collect () : Vec String
      write! \-> f \-> "{head}<{(.join ", " (.as_slice shown))}>"
```

`DRAWN` names the collections a comprehension can draw from. The tests pin how each shape
prints, what congruence admits, and how holes are collected.

```voltaic
pub const DRAWN : &[&str] = &["Vec", "VecDeque", "HashSet", "BTreeSet", "Option"]

test "a comprehension draws the element of a written collection, and a reference to it through a reference"
  xs = Ty::applied "Vec" (vec! \-> Ty::named "u8")
  assert_eq! \-> xs.drawn () \-> Some $ Ty::named "u8"
  assert_eq! \-> (Ty::applied "&" (vec! \-> xs)).drawn () \-> Some $ Ty::applied "&" (vec! \-> Ty::named "u8")
  assert_eq! \-> (Ty::named "u8").drawn () \-> None

test "a shared reference prints the way Rust writes it"
  assert_eq! \-> (Ty::applied "&" (vec! \-> Ty::named "Point")).to_string () \-> "&Point"
  assert_eq! \-> (Ty::applied "&" (vec! \-> Ty::named "str")).to_string () \-> "&str"

test "a unique reference prints the way Rust writes it"
  assert_eq! \-> (Ty::applied "&mut" (vec! \-> Ty::named "Cursor")).to_string () \-> "&mut Cursor"

test "a reference to an applied type keeps the inner angle brackets"
  inner = Ty::applied "Vec" (vec! \-> Ty::named "u8")
  assert_eq! \-> (Ty::applied "&" (vec! \-> inner)).to_string () \-> "&Vec<u8>"

test "a constructor merely named `&` with the wrong arity falls back to the generic form"
  assert_eq! \-> (Ty::applied "&" (vec! \-> Ty::named "a" \-> Ty::named "b")).to_string () \-> "&<a, b>"

test "a qualified name is congruent with its own final segment"
  assert! \-> congruent (&Ty::named "voltaic_diag::Diagnostic") $ &Ty::named "Diagnostic"
  assert! \-> congruent (&Ty::named "Diagnostic") $ &Ty::named "voltaic_diag::Diagnostic" \-> "congruence is symmetric"

test "two differently qualified names are not congruent"
  assert! \-> !congruent (&Ty::named "a::T") (&Ty::named "b::T") \-> "only a name and its own suffix, never two paths"

test "a partial segment match is not a suffix match"
  assert! \-> !congruent (&Ty::named "voltaic_diag::Diagnostic") (&Ty::named "agnostic") \-> "the boundary is `::`, not any substring"

test "congruence descends into arguments"
  left  = Ty::applied "Vec" (vec! \-> Ty::named "voltaic_diag::Diagnostic")
  right = Ty::applied "Vec" (vec! \-> Ty::named "Diagnostic")
  assert! \-> congruent (&left) $ &right

test "congruence still separates genuinely different types"
  assert! \-> !congruent (&Ty::named "u64") (&Ty::named "bool")
  assert! \-> !congruent (&Ty::applied "Vec" (vec! \-> Ty::named "u8")) (&Ty::applied "Vec" (vec! \-> Ty::named "u16"))

test "congruence is reflexive on a hole"
  held = Ty::hole $ Variable::new 2
  assert! \-> congruent (&held) $ &held
  assert! \-> !congruent (&held) (&Ty::hole (Variable::new 3))

test "a nullary constructor prints as its name"
  assert_eq! \-> (Ty::named "u64").to_string () \-> "u64"

test "an applied constructor prints its arguments"
  shown = (Ty::applied "Option" (vec! \-> Ty::named "char")).to_string ()
  assert_eq! \-> shown \-> "Option<char>"

test "a function type is a constructor and prints with an arrow"
  t = Ty::arrow (Ty::named "u64") (Ty::named "bool")
  assert! \-> t.is_arrow ()
  assert_eq! \-> t.to_string () \-> "u64 -> bool"

test "a function type in argument position prints in parentheses"
  t = Ty::arrow (Ty::arrow (Ty::named "char") (Ty::named "bool")) (Ty::named "Span")
  assert_eq! \-> t.to_string () \-> "(char -> bool) -> Span"

test "a constructor named something else is not an arrow"
  assert! \-> !(Ty::applied "Vec" (vec! \-> Ty::named "u8")).is_arrow ()

test "a type with no holes is resolved"
  assert! \-> (Ty::named "u64").is_resolved ()
  assert! \-> (Ty::unit ()).is_resolved ()
  assert! \-> !(Ty::hole $ Variable::new 0).is_resolved ()

test "an application prints its constructor variable and its arguments"
  assert_eq! \-> (Ty::apply (Variable::new 4) (vec! \-> Ty::named "u8")).to_string () \-> "?4<u8>"

test "an application is never resolved, and its head is one of its holes"
  t = Ty::apply (Variable::new 2) (vec! \-> Ty::hole $ Variable::new 5)
  assert! \-> !t.is_resolved ()
  assert_eq! \-> t.holes () \-> vec! \-> Variable::new 2 \-> Variable::new 5

test "holes are collected once each, in order"
  t = Ty::arrow (Ty::hole $ Variable::new 1) (Ty::applied "Vec" (vec! \-> Ty::hole $ Variable::new 1 \-> Ty::hole $ Variable::new 0))
  assert_eq! \-> t.holes () \-> vec! \-> Variable::new 1 \-> Variable::new 0
```

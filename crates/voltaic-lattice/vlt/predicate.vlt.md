# Predicates

A refinement is a predicate over linear integer terms, and this module is its
representation. A `Term` is a sum of weighted names, weighted applications of
uninterpreted functions and a constant; a `Predicate` compares two terms, compares two
bit-vector expressions, or combines predicates with `and` and `or`. Because the type can
only hold what the decidable fragment admits, building one is already the fragment check
([doc 95 §10.1](<../../../docs/95 - 97 - Refinements.md#101-the-representation-is-the-fragment-which-is-stronger-than-checking-it>)).

```voltaic
import std::fmt::{Display, Formatter, Result}
```

A sequence's length is a name under the reserved prefix `LEN`, so `len xs` is an unknown
of its own, distinct from `xs`.

```voltaic
pub const LEN : &str = "len "
```

An `Application` is a call of an uninterpreted function: its name and argument terms
([doc 95 §10.15](<../../../docs/95 - 97 - Refinements.md#1015-uninterpreted-functions-the-first-theory-beyond-qf_lia-134>)).
`collect_functions` lists each function with its arity, arguments included, and
`orphaned` recovers the integer side conditions of the arguments when an application
cancels out of a sum, so they are not lost with it.

```voltaic
@derive Debug Clone PartialEq Eq PartialOrd Ord
pub data Application
  pub function String
  pub args     (Vec Term)

  collect_functions : &Self -> &mut Vec (String, usize) -> ()
  collect_functions out =
    entry = (function.clone (), args.len ())
    | !out.contains (&entry) = out.push entry
    mut each = args.iter ()
    loop
      Some arg = each.next () else break
      arg.collect_functions out
    ()

  orphaned : Vec Fit
  orphaned =
    mut found = Vec::new ()
    mut each = args.iter ()
    loop
      Some arg = each.next () else break
      mut lost = arg.all_fits ().into_iter ()
      loop
        Some fit = lost.next () else break
        | fit.kind.is_empty () = found.push (Fit {
          term = fit.term,
          kind = UNRESOLVED.to_string (),
        })
        | _                    = found.push fit
    found
```

An application prints as its function and its arguments, parenthesising any argument with
a space in it.

```voltaic
instance Display Application
  fmt : &Self -> &mut Formatter<'_> -> Result
  fmt it f =
    mut parts = vec! \-> it.function.clone ()
    mut each = it.args.iter ()
    loop
      Some arg = each.next () else break
      shown = arg.to_string ()
      | shown.contains ' ' = parts.push (format! \-> "({shown})")
      | _                  = parts.push shown
    write! \-> f \-> "{(.join " " (.as_slice parts))}"
```

`UNRESOLVED` stands for an integer type Lattice could not read, and `integer_kind` tests a
spelling for one of Rust's integer types.

```voltaic
pub const UNRESOLVED : &str = "?"

pub integer_kind : &str -> bool
integer_kind text = ["i8", "i16", "i32", "i64", "i128", "isize", "u8", "u16", "u32", "u64", "u128", "usize"].contains (&text.trim ())
```

A `Fit` is a side condition: that a term's value fits in an integer type. Arithmetic in
Rust overflows where integers in the solver do not, so each operation that could
overflow records one, and the solver proves it alongside the predicate
([doc 134 §7.1](<../../../docs/134 - The Invisible Solver.md#71-side-conditions-not-bit-vectors>)).
`described` phrases it for a diagnostic.

```voltaic
@derive Debug Clone PartialEq Eq PartialOrd Ord
pub data Fit
  pub term Term
  pub kind String

  pub described : String
  described =
    | integer_kind $ &kind =
      return format! \-> "`{term}` in `{kind}`"
    format! \-> "`{term}`, whose integer type is not written"
```

A `Term` keeps its names and applications in ordered maps from each to its weight, so two
equal terms are equal values and print the same way, plus a constant and the fits it
carries. `plus` adds weights, dropping any that reach zero; `scaled` multiplies through,
and scaling by zero keeps only the fits. `minus` is `plus` of the negation.

`fitting` records that the term must fit a kind, unless it is a small non-negative
constant. `trusted` strips the fits, for a term whose fit is already known. `kind_in`
reads a term's integer type from the first name whose type the environment gives, a length
being `usize`, and `typed` uses that, or a fallback, to give each fit with no kind a kind.
`all_fits` collects the fits of a term and its arguments, `is_constant` says it names
nothing, and `mentions`, `functions` and `collect_applications` list the names, functions
and applications it contains. `substituted` replaces names by terms, moving each fit
through the same substitution.

```voltaic
@derive Debug Clone Default PartialEq Eq PartialOrd Ord
pub data Term
  pub weights  (BTreeMap String i64)
  pub applied  (BTreeMap Application i64)
  pub constant i64
  pub fits     (BTreeSet Fit)

  pub plus : &Self -> &Term -> Self
  plus other =
    mut fits_local = it.fits.clone ()
    fits_local.extend (other.fits.iter ().cloned ())
    mut weights_local = it.weights.clone ()
    mut each = other.weights.iter ()
    loop
      Some pair = each.next () else break
      running = (weights_local.get pair.0).copied ().unwrap_or 0
      total   = running + *pair.1
      | total == 0 = weights_local.remove pair.0
      | _          = weights_local.insert (pair.0.clone ()) total
      ()
    mut applied_local = it.applied.clone ()
    mut each = other.applied.iter ()
    loop
      Some pair = each.next () else break
      running = (applied_local.get pair.0).copied ().unwrap_or 0
      total   = running + *pair.1
      | total == 0 =
        fits_local.extend (pair.0.orphaned ())
        applied_local.remove pair.0
      | _          = applied_local.insert (pair.0.clone ()) total
      ()
    Term {
      weights = weights_local,
      applied = applied_local,
      constant = it.constant + other.constant,
      fits = fits_local,
    }

  pub scaled : &Self -> i64 -> Self
  scaled factor =
    | factor == 0 =
      mut kept = it.fits.clone ()
      mut each = it.applied.keys ()
      loop
        Some call = each.next () else break
        kept.extend (call.orphaned ())
      return (Term::literal 0).with_fits (&kept)
    mut weights_local = BTreeMap::new ()
    mut each = it.weights.iter ()
    loop
      Some pair = each.next () else break
      weights_local.insert (pair.0.clone ()) (*pair.1 * factor)
      ()
    mut applied_local = BTreeMap::new ()
    mut each = it.applied.iter ()
    loop
      Some pair = each.next () else break
      applied_local.insert (pair.0.clone ()) (*pair.1 * factor)
      ()
    Term {
      weights = weights_local,
      applied = applied_local,
      constant = it.constant * factor,
      fits = it.fits.clone (),
    }

  with_fits : &Self -> &BTreeSet Fit -> Self
  with_fits more =
    mut out = it.clone ()
    out.fits.extend (more.iter ().cloned ())
    out

  pub fitting : &Self -> &str -> Self
  fitting kind =
    | it.is_constant () && constant >= 0 && constant <= 127 =
      return it.clone ()
    mut out = it.clone ()
    out.fits.insert (Fit {
      term = it.trusted (),
      kind = kind.to_string (),
    })
    out

  pub trusted : Self
  trusted =
    mut out = Term {
      weights = it.weights.clone (),
      applied = BTreeMap::new (),
      constant = it.constant,
      fits = BTreeSet::new (),
    }
    mut each = it.applied.iter ()
    loop
      Some pair = each.next () else break
      args = (pair.0.args.iter ().map (\a -> a.trusted ())).collect () : Vec Term
      out.applied.insert (Application {
        function = pair.0.function.clone (),
        args,
      }) (*pair.1)
    out

  pub kind_in : &Self -> &[(String, String)] -> Option String
  kind_in env =
    mut each = weights.keys ()
    loop
      Some name = each.next () else break
      | name.starts_with LEN =
        return Some $ "usize".to_string ()

      | env.iter ().find (\e -> e.0 == *name) is Some entry =
        return Some $ entry.1.clone ()
    None

  pub typed : &Self -> &[(String, String)] -> &str -> Self
  typed env fallback =
    own = (it.kind_in env).unwrap_or_else (\-> fallback.to_string ())
    mut out = Term {
      weights = it.weights.clone (),
      applied = BTreeMap::new (),
      constant = it.constant,
      fits = BTreeSet::new (),
    }
    mut each = it.applied.iter ()
    loop
      Some pair = each.next () else break
      args = (pair.0.args.iter ().map (\a -> a.typed env "")).collect () : Vec Term
      out.applied.insert (Application {
        function = pair.0.function.clone (),
        args,
      }) (*pair.1)
    mut each = it.fits.iter ()
    loop
      Some fit = each.next () else break
      | !fit.kind.is_empty () = out.fits.insert (fit.clone ())
      | _                     = out.fits.insert (Fit {
        term = fit.term.clone (),
        kind = (fit.term.kind_in env).unwrap_or_else (\-> own.clone ()),
      })
    out

  pub all_fits : Vec Fit
  all_fits =
    mut found : Vec Fit = fits.iter ().cloned ().collect ()
    mut each = applied.keys ()
    loop
      Some call = each.next () else break
      mut args = call.args.iter ()
      loop
        Some arg = args.next () else break
        found.extend (arg.all_fits ())
    found

  pub minus : &Self -> &Term -> Self
  minus other = it.plus (&other.scaled (-1))

  pub is_constant : bool
  is_constant = weights.is_empty () && applied.is_empty ()

  pub mentions : Vec (&String)
  mentions =
    mut found : Vec (&String) = weights.keys ().collect ()
    mut each = applied.keys ()
    loop
      Some call = each.next () else break
      mut args = call.args.iter ()
      loop
        Some arg = args.next () else break
        found.extend (arg.mentions ())
    mut held = fits.iter ()
    loop
      Some fit = held.next () else break
      found.extend (fit.term.mentions ())
    found

  pub functions : Vec (String, usize)
  functions =
    mut found = Vec::new ()
    it.collect_functions (&mut found)
    found

  collect_functions : &Self -> &mut Vec (String, usize) -> ()
  collect_functions out =
    mut each = applied.keys ()
    loop
      Some call = each.next () else break
      call.collect_functions out
    mut held = fits.iter ()
    loop
      Some fit = held.next () else break
      fit.term.collect_functions out
    ()

  pub collect_applications : &Self -> &mut Vec Application -> ()
  collect_applications out =
    mut each = applied.keys ()
    loop
      Some call = each.next () else break
      | !out.contains call = out.push (call.clone ())
      mut args = call.args.iter ()
      loop
        Some arg = args.next () else break
        arg.collect_applications out
    mut held = fits.iter ()
    loop
      Some fit = held.next () else break
      fit.term.collect_applications out
    ()

  pub substituted : &Self -> &BTreeMap String Term -> Term
  substituted map =
    mut out = Term::literal constant
    mut each = weights.iter ()
    loop
      Some pair = each.next () else break
      replacement = (map.get pair.0).cloned ().unwrap_or_else (\-> Term::variable pair.0)
      out := out.plus (&replacement.scaled (*pair.1))
    mut each = applied.iter ()
    loop
      Some pair = each.next () else break
      args = (pair.0.args.iter ().map (\a -> a.substituted map)).collect () : Vec Term
      call = Term::application (&pair.0.function) args
      out := out.plus (&call.scaled (*pair.1))
    mut each = fits.iter ()
    loop
      Some fit = each.next () else break
      moved = fit.term.substituted map
      out.fits.extend (moved.all_fits ())
      out.fits.insert (Fit {
        term = moved.trusted (),
        kind = fit.kind.clone (),
      })
    out
```

`literal`, `variable`, `length_of` and `application` build the four kinds of atomic term.

```voltaic
pub Term::literal : i64 -> Self
Term::literal constant = Term {
  weights = BTreeMap::new (),
  applied = BTreeMap::new (),
  constant,
  fits = BTreeSet::new (),
}

pub Term::variable : &str -> Self
Term::variable name =
  mut weights = BTreeMap::new ()
  weights.insert (name.to_string ()) 1
  Term {
    weights,
    applied = BTreeMap::new (),
    constant = 0,
    fits = BTreeSet::new (),
  }

pub Term::length_of : &str -> Self
Term::length_of name = Term::variable $ &format! \-> "{LEN}{name}"

pub Term::application : &str -> Vec Term -> Self
Term::application function args =
  mut applied = BTreeMap::new ()
  applied.insert (Application {
    function = function.to_string (),
    args,
  }) 1
  Term {
    weights = BTreeMap::new (),
    applied,
    constant = 0,
    fits = BTreeSet::new (),
  }
```

A term prints as its parts joined with ` + `, a weight other than one written in front.

```voltaic
instance Display Term
  fmt : &Self -> &mut Formatter<'_> -> Result
  fmt it f =
    | it.is_constant () =
      return write! \-> f \-> "{it.constant}"
    mut parts = Vec::new ()
    mut each = it.weights.iter ()
    loop
      Some pair = each.next () else break
      | *pair.1 == 1 = parts.push (pair.0.clone ())
      | _            = parts.push (format! \-> "{pair.1}*{pair.0}")
    mut each = it.applied.iter ()
    loop
      Some pair = each.next () else break
      | *pair.1 == 1 = parts.push (pair.0.to_string ())
      | _            = parts.push (format! \-> "{pair.1}*({pair.0})")
    | it.constant != 0 = parts.push (format! \-> "{it.constant}")
    write! \-> f \-> "{(.join " + " (.as_slice parts))}"
```

A `Comparison` is one of the six relations. `label` is its operator and `negated` its
complement, so negating a comparison never needs a `not`.

```voltaic
@derive Debug Clone Copy PartialEq Eq
pub data Comparison
  = Below
  | AtMost
  | Same
  | Different
  | AtLeast
  | Above

  pub label : Self -> &'static str
  label =
    | it is Comparison::Below     = "<"
    | it is Comparison::AtMost    = "<="
    | it is Comparison::Same      = "=="
    | it is Comparison::Different = "!="
    | it is Comparison::AtLeast   = ">="
    | it is Comparison::Above     = ">"

  pub negated : Self -> Self
  negated =
    | it is Comparison::Below     = Comparison::AtLeast
    | it is Comparison::AtMost    = Comparison::Above
    | it is Comparison::Same      = Comparison::Different
    | it is Comparison::Different = Comparison::Same
    | it is Comparison::AtLeast   = Comparison::Below
    | it is Comparison::Above     = Comparison::AtMost
```

`Bits` is a bit-vector expression: a word, a constant, or an operation on two of them
([doc 95 §10.17](<../../../docs/95 - 97 - Refinements.md#1017-bit-vectors-a-second-logic-one-per-query-134>)).
`collect_words` lists its words, and `substituted` replaces words by terms. `of_term`
reads a constant or a single name as bits, and anything else as an opaque word.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Bits
  = Word String
  | Constant i128
  | Operation
    op    String
    left  (Box Bits)
    right (Box Bits)

  pub collect_words : &Self -> &mut Vec String -> ()
  collect_words out =
    | it is Bits::Word name && !out.contains name = out.push (name.clone ())
    | it is Bits::Operation { left, right, .. }   =
      left.collect_words out
      right.collect_words out
    | _                                             = ()
    ()

  pub substituted : &Self -> &BTreeMap String Term -> Self
  substituted map =
    | it is Bits::Word name && map.get name is Some term = Bits::of_term term
    | it is Bits::Operation { op, left, right }          = Bits::Operation {
      op = op.clone (),
      left = Box::new $ left.substituted map,
      right = Box::new $ right.substituted map,
    }
    | _                                                    = it.clone ()

pub Bits::of_term : &Term -> Self
Bits::of_term term =
  | term.applied.is_empty () && term.weights.is_empty () =
    return Bits::Constant $ i128::from term.constant

  | term.applied.is_empty () && term.constant == 0 && term.weights.len () == 1 && term.weights.values ().all (\w -> *w == 1) =
    return Bits::Word $ term.weights.keys ().next ().cloned ().unwrap_or_default ()
  Bits::Word $ term.to_string ()
```

Bits print in Rust's spelling, a wrapping operation as a method call.

```voltaic
instance Display Bits
  fmt : &Self -> &mut Formatter<'_> -> Result
  fmt it f =
    | it is Bits::Word name                                           = write! \-> f \-> "{name}"
    | it is Bits::Constant value                                      = write! \-> f \-> "{value}"
    | it is Bits::Operation { op, left, right } && op.starts_with 'w' = write! \-> f \-> "({left}.{op} {right})"
    | it is Bits::Operation { op, left, right }                       = write! \-> f \-> "({left} {op} {right})"
```

A `Predicate` is a comparison of terms, a comparison of bits, or a conjunction or
disjunction of predicates. `negated` pushes negation down to the comparisons by De Morgan,
`typed` gives both sides of each comparison the integer type either side reveals, and
`trusted` strips the fits. `fits` collects every fit inside; `is_bitwise` and
`is_arithmetic` say which logic a predicate needs; `mentions`, `functions` and
`applications` list what it names; and `substituted` rewrites names by terms throughout.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Predicate
  = Compare
    left  Term
    op    Comparison
    right Term
  | Bitwise
    left  Bits
    op    Comparison
    right Bits
  | All (Vec Predicate)
  | Any (Vec Predicate)

  pub negated : &Self -> Self
  negated =
    | it is Predicate::Compare { left, op, right } = Predicate::compare (left.clone ()) ((*op).negated ()) (right.clone ())
    | it is Predicate::Bitwise { left, op, right } = Predicate::Bitwise {
      left = left.clone (),
      op = (*op).negated (),
      right = right.clone (),
    }
    | it is Predicate::All every                   = Predicate::Any $ (every.iter ().map (\p -> p.negated ())).collect ()
    | it is Predicate::Any every                   = Predicate::All $ (every.iter ().map (\p -> p.negated ())).collect ()

  pub typed : &Self -> &[(String, String)] -> Self
  typed env =
    | it is Predicate::Compare { left, op, right } =
      shared = ((left.kind_in env).or_else (\-> right.kind_in env)).unwrap_or_default ()
      Predicate::compare (left.typed env (&shared)) (*op) (right.typed env (&shared))
    | it is Predicate::All every                   = Predicate::All $ (every.iter ().map (\p -> p.typed env)).collect ()
    | it is Predicate::Any every                   = Predicate::Any $ (every.iter ().map (\p -> p.typed env)).collect ()
    | _                                              = it.clone ()

  pub trusted : &Self -> Self
  trusted =
    | it is Predicate::Compare { left, op, right } = Predicate::compare (left.trusted ()) (*op) (right.trusted ())
    | it is Predicate::All every                   = Predicate::All $ (every.iter ().map (\p -> p.trusted ())).collect ()
    | it is Predicate::Any every                   = Predicate::Any $ (every.iter ().map (\p -> p.trusted ())).collect ()
    | _                                              = it.clone ()

  pub fits : Vec Fit
  fits =
    mut found = Vec::new ()
    it.collect_fits (&mut found)
    found

  collect_fits : &Self -> &mut Vec Fit -> ()
  collect_fits out =
    | it is Predicate::Compare { left, right, .. }       =
      mut each = left.all_fits ().into_iter ().chain (right.all_fits ())
      loop
        Some fit = each.next () else break
        | !out.contains (&fit) = out.push fit
    | it is Predicate::All every or Predicate::Any every =
      mut each = every.iter ()
      loop
        Some p = each.next () else break
        p.collect_fits out
    | _                                                    = ()
    ()

  pub is_bitwise : bool
  is_bitwise =
    | it is Predicate::Bitwise { .. }                    = true
    | it is Predicate::All every or Predicate::Any every = every.iter ().any (\p -> p.is_bitwise ())
    | _                                                    = false

  pub is_arithmetic : bool
  is_arithmetic =
    | it is Predicate::Compare { .. }                    = true
    | it is Predicate::All every or Predicate::Any every = every.iter ().any (\p -> p.is_arithmetic ())
    | _                                                    = false

  pub mentions : Vec String
  mentions =
    mut found = Vec::new ()
    it.collect_mentions (&mut found)
    found

  pub functions : Vec (String, usize)
  functions =
    mut found = Vec::new ()
    it.collect_functions (&mut found)
    found

  collect_functions : &Self -> &mut Vec (String, usize) -> ()
  collect_functions out =
    | it is Predicate::Compare { left, right, .. }       =
      mut each = left.functions ().into_iter ().chain (right.functions ())
      loop
        Some entry = each.next () else break
        | !out.contains (&entry) = out.push entry
    | it is Predicate::All every or Predicate::Any every =
      mut each = every.iter ()
      loop
        Some p = each.next () else break
        p.collect_functions out
    | _                                                    = ()
    ()

  pub applications : Vec Application
  applications =
    mut found = Vec::new ()
    it.collect_applications (&mut found)
    found

  collect_applications : &Self -> &mut Vec Application -> ()
  collect_applications out =
    | it is Predicate::Compare { left, right, .. }       =
      left.collect_applications out
      right.collect_applications out
    | it is Predicate::All every or Predicate::Any every =
      mut each = every.iter ()
      loop
        Some p = each.next () else break
        p.collect_applications out
    | _                                                    = ()
    ()

  pub substituted : &Self -> &BTreeMap String Term -> Self
  substituted map =
    | it is Predicate::Compare { left, op, right } = Predicate::compare (left.substituted map) (*op) (right.substituted map)
    | it is Predicate::Bitwise { left, op, right } = Predicate::Bitwise {
      left = left.substituted map,
      op = *op,
      right = right.substituted map,
    }
    | it is Predicate::All every                   = Predicate::All $ (every.iter ().map (\p -> p.substituted map)).collect ()
    | it is Predicate::Any every                   = Predicate::Any $ (every.iter ().map (\p -> p.substituted map)).collect ()

  collect_mentions : &Self -> &mut Vec String -> ()
  collect_mentions out =
    | it is Predicate::Compare { left, right, .. } =
      mut each = left.mentions ().into_iter ()
      loop
        Some name = each.next () else break
        | !out.contains name = out.push (name.clone ())
      mut each = right.mentions ().into_iter ()
      loop
        Some name = each.next () else break
        | !out.contains name = out.push (name.clone ())
    | it is Predicate::Bitwise { left, right, .. } =
      left.collect_words out
      right.collect_words out
    | it is Predicate::All every                   =
      mut each = every.iter ()
      loop
        Some p = each.next () else break
        p.collect_mentions out
    | it is Predicate::Any every                   =
      mut each = every.iter ()
      loop
        Some p = each.next () else break
        p.collect_mentions out
    ()
```

`always` is the empty conjunction, true, and `never` the empty disjunction, false.
`compare` builds a comparison.

```voltaic
pub Predicate::always : Self
Predicate::always = Predicate::All $ Vec::new ()

pub Predicate::never : Self
Predicate::never = Predicate::Any $ Vec::new ()

pub Predicate::compare : Term -> Comparison -> Term -> Self
Predicate::compare left op right = Predicate::Compare {
  left,
  op,
  right,
}
```

A predicate prints with `and` and `or`, and `conjunct` parenthesises a disjunction inside
a conjunction.

```voltaic
instance Display Predicate
  fmt : &Self -> &mut Formatter<'_> -> Result
  fmt it f =
    | it is Predicate::Compare { left, op, right } = write! \-> f \-> "{left} {(.label (*op))} {right}"
    | it is Predicate::Bitwise { left, op, right } = write! \-> f \-> "{left} {(.label (*op))} {right}"
    | it is Predicate::All every                   =
      | every.is_empty () =
        return write! \-> f \-> "true"
      shown = (every.iter ().map conjunct).collect () : Vec String
      write! \-> f \-> "{(.join " and " (.as_slice shown))}"
    | it is Predicate::Any every                   =
      | every.is_empty () =
        return write! \-> f \-> "false"
      shown = (every.iter ().map (\p -> p.to_string ())).collect () : Vec String
      write! \-> f \-> "{(.join " or " (.as_slice shown))}"

conjunct : &Predicate -> String
conjunct p =
  | p is Predicate::Any every && every.len () > 1 =
    return format! \-> "({p})"
  p.to_string ()

test "a disjunction inside a conjunction keeps its parentheses"
  either = Predicate::Any $ vec! \-> Predicate::compare (Term::variable "i") Comparison::Same (Term::literal 0) \-> Predicate::compare (Term::variable "i") Comparison::AtLeast (Term::literal 5)
  p      = Predicate::All $ vec! \-> Predicate::compare (Term::variable "i") Comparison::AtMost (Term::literal 100) \-> either
  assert_eq! \-> p.to_string () \-> "i <= 100 and (i == 0 or i >= 5)"

test "a literal term is constant and prints as itself"
  t = Term::literal 7
  assert! \-> t.is_constant ()
  assert_eq! \-> t.to_string () \-> "7"

test "a variable term mentions exactly its name"
  t = Term::variable "i"
  assert! \-> !t.is_constant ()
  assert_eq! \-> t.mentions ().len () \-> 1
  assert_eq! \-> t.to_string () \-> "i"

test "a length term is a variable under a reserved prefix"
  t = Term::length_of "xs"
  assert_eq! \-> t.to_string () \-> "len xs"
  assert! \-> t != Term::variable "xs" \-> "a sequence and its length are different unknowns"

test "addition combines weights and constants"
  t = (Term::variable "i").plus (&Term::literal 3)
  assert_eq! \-> t.to_string () \-> "i + 3"

test "adding a variable to itself doubles its weight"
  t = (Term::variable "i").plus (&Term::variable "i")
  assert_eq! \-> t.to_string () \-> "2*i"

test "subtracting a variable from itself cancels it out"
  t = (Term::variable "i").minus (&Term::variable "i")
  assert! \-> t.is_constant ()
  assert_eq! \-> t.constant \-> 0

test "scaling by zero collapses to zero"
  t = (Term::variable "i").scaled 0
  assert_eq! \-> t \-> Term::literal 0

test "scaling distributes over a sum"
  sum = (Term::variable "i").plus (&Term::literal 1)
  assert_eq! \-> sum.scaled 2 \-> ((Term::variable "i").scaled 2).plus (&Term::literal 2)

test "every comparison has a label and a negation that is its own inverse"
  every = [Comparison::Below, Comparison::AtMost, Comparison::Same, Comparison::Different, Comparison::AtLeast, Comparison::Above]
  mut it = every.into_iter ()
  loop
    Some op = it.next () else break
    assert! \-> !op.label ().is_empty ()
    assert_eq! \-> op.negated ().negated () \-> op

test "a comparison prints as its operands and its operator"
  p = Predicate::compare (Term::variable "i") Comparison::Below (Term::length_of "xs")
  assert_eq! \-> p.to_string () \-> "i < len xs"

test "an empty conjunction is true and an empty disjunction is false"
  assert_eq! \-> (Predicate::always ()).to_string () \-> "true"
  assert_eq! \-> (Predicate::never ()).to_string () \-> "false"

test "a predicate reports every name it mentions, once each"
  p     = Predicate::All $ vec! \-> Predicate::compare (Term::variable "i") Comparison::Below (Term::length_of "xs") \-> Predicate::compare (Term::variable "i") Comparison::AtLeast (Term::literal 0)
  named = p.mentions ()
  assert_eq! \-> named.len () \-> 2
  assert! \-> named.contains (&"i".to_string ())
  assert! \-> named.contains (&"len xs".to_string ())

test "there is no negation constructor, because comparisons are closed under it"
  p       = Predicate::compare (Term::variable "i") Comparison::Below (Term::literal 3)
  flipped = Predicate::compare (Term::variable "i") Comparison::AtLeast (Term::literal 3)
  assert_eq! \-> flipped.to_string () \-> "i >= 3"
  assert! \-> p != flipped
```

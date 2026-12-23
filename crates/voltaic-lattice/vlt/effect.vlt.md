# Effects

The alphabet of effects a row can hold. It is closed at seven
([doc 86 §5.1](<../../../docs/86 - Voltaic 2.md#51-the-alphabet-is-closed>)), which is what
keeps a row finite and the effect solve bounded.

```voltaic
import std::fmt::{Display, Formatter, Result}

import crate::ty::Ty
```

`ALPHABET` is the number of effects, which a test checks against the enum.

```voltaic
pub const ALPHABET : usize = 7
```

`Effect` is one effect: failure with an error type, absence (`none`, an `Option`'s failure),
suspension (`async`), IO, mutation of a named region, panic and divergence. `label` is the
keyword each prints as. `is_fallible` is true for the two that a fallback can discharge,
`error_type` gives a failure's error type, and `region` gives the region a mutation names.

```voltaic
@derive Debug Clone PartialEq Eq PartialOrd Ord
pub data Effect
  = Fails Ty
  | Absent
  | Suspends
  | Performs
  | Mutates String
  | Panics
  | Diverges

  pub label : &Self -> &'static str
  label =
    | it is Effect::Fails _   = "fail"
    | it is Effect::Absent    = "none"
    | it is Effect::Suspends  = "async"
    | it is Effect::Performs  = "io"
    | it is Effect::Mutates _ = "mut"
    | it is Effect::Panics    = "panic"
    | it is Effect::Diverges  = "diverge"

  pub is_fallible : bool
  is_fallible =
    | it is Effect::Fails _ = true
    | it is Effect::Absent  = true
    | _                       = false

  pub error_type : Option (&Ty)
  error_type =
    | it is Effect::Fails t = Some t
    | _                       = None

  pub region : Option (&str)
  region =
    | it is Effect::Mutates r = Some r
    | _                         = None
```

An effect prints as its label, with the error type after `fail` and the region after `mut`;
the receiver's region prints as `it`. The tests pin the alphabet's size, the labels, which
effects are fallible and how each prints.

```voltaic
instance Display Effect
  fmt : &Self -> &mut Formatter<'_> -> Result
  fmt it f =
    | it is Effect::Fails t                  = write! \-> f \-> "fail {t}"
    | it is Effect::Mutates r && r == "self" = write! \-> f \-> "mut it"
    | it is Effect::Mutates r                = write! \-> f \-> "mut {r}"
    | it is other                            = write! \-> f \-> "{(.label other)}"

test "every effect in the alphabet has a label"
  every = [Effect::Fails (Ty::named "String"), Effect::Absent, Effect::Suspends, Effect::Performs, Effect::Mutates $ "self".to_string (), Effect::Panics, Effect::Diverges]
  assert_eq! \-> every.len () \-> ALPHABET \-> "the alphabet is closed at {ALPHABET} by doc 86 §5.1"
  mut it = every.iter ()
  loop
    Some e = it.next () else break
    assert! \-> !e.label ().is_empty () \-> "{e | ?} has no label"

test "only fail and none are fallible"
  assert! \-> (Effect::Fails $ Ty::named "String").is_fallible ()
  assert! \-> Effect::Absent.is_fallible ()
  assert! \-> !Effect::Suspends.is_fallible ()
  assert! \-> !Effect::Performs.is_fallible ()

test "fail carries its error type and nothing else does"
  assert_eq! \-> (Effect::Fails $ Ty::named "String").error_type () \-> Some $ &Ty::named "String"
  assert_eq! \-> Effect::Absent.error_type () \-> None

test "mut names the region it mutates"
  assert_eq! \-> (Effect::Mutates $ "self".to_string ()).region () \-> Some "self"
  assert_eq! \-> Effect::Panics.region () \-> None

test "fail prints with its error type"
  assert_eq! \-> (Effect::Fails $ Ty::named "String").to_string () \-> "fail String"
  assert_eq! \-> Effect::Suspends.to_string () \-> "async"
  assert_eq! \-> (Effect::Mutates $ "self".to_string ()).to_string () \-> "mut it"

test "two fails with different error types are different effects"
  assert! \-> Effect::Fails (Ty::named "String") != Effect::Fails (Ty::named "ParseIntError")
```

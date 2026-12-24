# Effect rows

A `Row` is the set of effects a definition may perform, plus the effect variables it
inherits from function parameters. Rows join by union, the pure row is the bottom, and
since the alphabet is closed a row can never hold more than every effect
([doc 86 §5.2](<../../../docs/86 - Voltaic 2.md#52-the-lattice>),
[doc 93 §1.2](<../../../docs/93 - 95 - Effect Rows.md#12-the-alphabet-is-closed-and-that-is-the-design>)).

```voltaic
import std::fmt::{Display, Formatter, Result}
```

Both sets are ordered, so a row prints the same way however it was built. `join` is the
union of two rows. `without` removes one effect, and `discharge_fallible` removes every
effect that can fail, which is what a handler does to the row of the expression it
covers. `is_subrow_of` is set inclusion on both parts. `labels` lists the effects and
then the variables as they print. `instantiated` replaces the variables an owner
declared with the rows of the arguments passed at a call, keeping any other owner's
variables, and `fallible` lists the effects that can fail.

```voltaic
@derive Debug Clone Default PartialEq Eq PartialOrd Ord
pub data Row
  effects   (BTreeSet Effect)
  variables (BTreeSet EffectVariable)

  pub join : &Self -> &Row -> Row
  join other =
    mut effects_local = it.effects.clone ()
    mut each = other.effects.iter ()
    loop
      Some e = each.next () else break
      effects_local.insert (e.clone ())
    mut variables_local = it.variables.clone ()
    mut each = other.variables.iter ()
    loop
      Some v = each.next () else break
      variables_local.insert (v.clone ())
    Row {
      effects = effects_local,
      variables = variables_local,
    }

  pub without : &Effect -> Row
  without effect =
    mut effects_local = it.effects.clone ()
    effects_local.remove effect
    Row {
      effects = effects_local,
      variables = it.variables.clone (),
    }

  pub discharge_fallible : &Self -> Row
  discharge_fallible =
    mut effects_local = BTreeSet::new ()
    mut each = it.effects.iter ()
    loop
      Some e = each.next () else break
      | !e.is_fallible () = effects_local.insert (e.clone ())
    Row {
      effects = effects_local,
      variables = it.variables.clone (),
    }

  pub is_empty : bool
  is_empty = effects.is_empty () && variables.is_empty ()

  pub len : usize
  len = effects.len ()

  pub holds : &Effect -> bool
  holds effect = effects.contains effect

  pub effects : Vec (&Effect)
  effects = it.effects.iter ().collect ()

  pub variables : Vec (&EffectVariable)
  variables = it.variables.iter ().collect ()

  pub labels : Vec String
  labels =
    mut shown = (effects.iter ().map (\e -> e.to_string ())).collect () : Vec String
    mut each = variables.iter ()
    loop
      Some v = each.next () else break
      shown.push (v.to_string ())
    shown

  pub is_subrow_of : &Row -> bool
  is_subrow_of other = effects.is_subset (&other.effects) && variables.is_subset (&other.variables)

  pub instantiated : &Self -> &str -> &[Row] -> Row
  instantiated owner arguments =
    mut found = Row {
      effects = it.effects.clone (),
      variables = BTreeSet::new (),
    }
    mut each = it.variables.iter ()
    loop
      Some v = each.next () else break
      | v.owner != owner =
        found.variables.insert (v.clone ())
        continue

      | arguments.get v.index is Some argument =
        found := found.join argument
    found

  pub fallible : Vec (&Effect)
  fallible = (effects.iter ().filter (\e -> e.is_fallible ())).collect ()
```

`empty` is the pure row, `single` holds one effect, `variable` one variable, and
`from_effects` collects a list, dropping duplicates.

```voltaic
pub Row::empty : Self
Row::empty = Row {
  effects = BTreeSet::new (),
  variables = BTreeSet::new (),
}

pub Row::single : Effect -> Self
Row::single effect =
  mut effects = BTreeSet::new ()
  effects.insert effect
  Row {
    effects,
    variables = BTreeSet::new (),
  }

pub Row::variable : EffectVariable -> Self
Row::variable held =
  mut variables = BTreeSet::new ()
  variables.insert held
  Row {
    effects = BTreeSet::new (),
    variables,
  }

pub Row::from_effects : Vec Effect -> Self
Row::from_effects every =
  mut effects = BTreeSet::new ()
  mut it = every.into_iter ()
  loop
    Some e = it.next () else break
    effects.insert e
  Row {
    effects,
    variables = BTreeSet::new (),
  }
```

A row prints as its labels joined with ` + `, and the empty row as `pure`.

```voltaic
instance Display Row
  fmt : &Self -> &mut Formatter<'_> -> Result
  fmt it f =
    | it.is_empty () =
      return write! \-> f \-> "pure"
    shown = it.labels ()
    write! \-> f \-> "{(.join " + " (.as_slice shown))}"

test "an effect variable prints after the effects and keeps the row from being pure"
  v = Row::variable $ EffectVariable::of_parameter "map" 0 0
  assert! \-> !v.is_empty ()
  assert_eq! \-> v.to_string () \-> "e"
  assert_eq! \-> (v.join (&Row::single Effect::Performs)).to_string () \-> "io + e"

test "instantiating a variable replaces it with its argument's row"
  v        = (Row::variable $ EffectVariable::of_parameter "map" 0 0).join (&Row::single Effect::Panics)
  argument = Row::single Effect::Performs
  assert_eq! \-> (v.instantiated "map" (&[argument])).to_string () \-> "io + panic"
  assert_eq! \-> (v.instantiated "map" (&[])).to_string () \-> "panic"
  assert_eq! \-> (v.instantiated "other" (&[])).to_string () \-> "panic + e"

test "discharging keeps the variables"
  v = (Row::variable $ EffectVariable::of_parameter "map" 0 0).join (&Row::single Effect::Absent)
  assert_eq! \-> v.discharge_fallible ().to_string () \-> "e"

test "the pure row holds nothing"
  r = Row::empty ()
  assert! \-> r.is_empty ()
  assert_eq! \-> r.len () \-> 0
  assert_eq! \-> r.to_string () \-> "pure"

test "a single-effect row holds exactly that effect"
  r = Row::single Effect::Performs
  assert! \-> r.holds (&Effect::Performs)
  assert! \-> !r.holds (&Effect::Suspends)
  assert_eq! \-> r.to_string () \-> "io"

test "join is union and is idempotent"
  a      = Row::single Effect::Performs
  b      = Row::single Effect::Suspends
  joined = a.join (&b)
  assert_eq! \-> joined.len () \-> 2
  assert_eq! \-> joined.join (&joined) \-> joined

test "join is commutative"
  a = Row::single Effect::Performs
  b = Row::single Effect::Suspends
  assert_eq! \-> a.join (&b) \-> b.join (&a)

test "the pure row is the identity for join"
  a = Row::single Effect::Panics
  assert_eq! \-> a.join (&Row::empty ()) \-> a
  assert_eq! \-> (Row::empty ()).join (&a) \-> a

test "a row is a subrow of its join with anything"
  a      = Row::single Effect::Performs
  joined = a.join (&Row::single Effect::Suspends)
  assert! \-> a.is_subrow_of (&joined)
  assert! \-> !joined.is_subrow_of (&a)

test "the pure row is a subrow of every row"
  assert! \-> (Row::empty ()).is_subrow_of (&Row::single Effect::Panics)
  assert! \-> (Row::empty ()).is_subrow_of (&Row::empty ())

test "a duplicate effect does not grow the row"
  r = Row::from_effects $ vec! \-> Effect::Performs \-> Effect::Performs \-> Effect::Suspends
  assert_eq! \-> r.len () \-> 2

test "discharging the fallible effects leaves the rest"
  r    = Row::from_effects $ vec! \-> Effect::Fails $ crate::ty::Ty::named "String" \-> Effect::Absent \-> Effect::Performs
  left = r.discharge_fallible ()
  assert_eq! \-> left.len () \-> 1
  assert! \-> left.holds (&Effect::Performs)

test "removing an effect it does not hold changes nothing"
  r = Row::single Effect::Performs
  assert_eq! \-> r.without (&Effect::Suspends) \-> r

test "the fallible effects are reported separately"
  r = Row::from_effects $ vec! \-> Effect::Fails $ crate::ty::Ty::named "String" \-> Effect::Performs
  assert_eq! \-> r.fallible ().len () \-> 1

test "a row cannot exceed the alphabet, which is the clause-5 bound"
  every = Row::from_effects $ vec! \-> Effect::Fails $ crate::ty::Ty::named "String" \-> Effect::Absent \-> Effect::Suspends \-> Effect::Performs \-> Effect::Mutates $ "self".to_string () \-> Effect::Panics \-> Effect::Diverges
  assert_eq! \-> every.len () \-> crate::effect::ALPHABET
  assert! \-> (Row::single Effect::Performs).is_subrow_of (&every) \-> "every row is a subrow of the full one"
  assert_eq! \-> every.join (&every) \-> every \-> "the full row is the top of the lattice"

test "a row prints its effects in a stable order"
  r = Row::from_effects $ vec! \-> Effect::Performs \-> Effect::Suspends
  assert_eq! \-> r.to_string () \-> (Row::from_effects $ vec! \-> Effect::Suspends \-> Effect::Performs).to_string ()
```


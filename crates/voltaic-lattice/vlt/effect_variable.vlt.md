# Effect variables

An `EffectVariable` stands for the row of a function a definition takes as a parameter:
`map f xs` performs whatever `f` performs, and the variable is how the row says so
([doc 93 §1.6](<../../../docs/93 - 95 - Effect Rows.md#16-effect-polymorphism-in-one-form>)).

```voltaic
import std::fmt::{Display, Formatter, Result}
```

A variable records the definition that owns it, the index of the parameter it belongs
to, and the name it prints as. `of_parameter` builds one from the owner's name, the
parameter's position and its rank among the owner's function-typed parameters.

```voltaic
@derive Debug Clone PartialEq Eq PartialOrd Ord
pub data EffectVariable
  pub owner String
  pub index usize
  pub name  String

pub EffectVariable::of_parameter : &str -> usize -> usize -> Self
EffectVariable::of_parameter owner index rank = EffectVariable {
  owner = owner.to_string (),
  index,
  name = spelled rank,
}
```

`spelled` names a variable by rank: the first is `e`, and the rest are `e2`, `e3` and on,
so a signature with one variable reads as plainly as possible.

```voltaic
pub spelled : usize -> String
spelled rank =
  | rank == 0 =
    return "e".to_string ()
  format! \-> "e{rank + 1}"
```

A variable prints as its name alone.

```voltaic
instance Display EffectVariable
  fmt : &Self -> &mut Formatter<'_> -> Result
  fmt it f = write! \-> f \-> "{it.name}"

test "the first variable is e and the next are numbered from two"
  assert_eq! \-> spelled 0 \-> "e"
  assert_eq! \-> spelled 1 \-> "e2"
  assert_eq! \-> spelled 2 \-> "e3"

test "a variable prints as its name alone"
  v = EffectVariable::of_parameter "map" 0 0
  assert_eq! \-> v.to_string () \-> "e"
  assert_eq! \-> v.index \-> 0
```


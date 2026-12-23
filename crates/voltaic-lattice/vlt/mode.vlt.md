# Modes

A mode is how a value is passed: shared (`&`), unique (`&mut`) or owned (by value). The
three form a chain ordered by cost, and mode inference raises each binder to the least
mode its uses demand ([doc 86 §6.1](<../../../docs/86 - Voltaic 2.md#61-the-chain>),
[doc 94 §1.1](<../../../docs/94 - 96 - Mode Inference.md#11-the-chain>)).

```voltaic
import std::fmt::{Display, Formatter, Result}

import crate::ty::Ty
```

`Mode` takes its order from declaration order, so `Shared < Unique < Owned`. `join` is
the greater of two modes, which is how the demands of several uses combine. `permits`
says whether a mode satisfies a demand at or below it. `label` is the word a diagnostic
prints, and `emits` is the Rust the emitter writes in front of a type.

```voltaic
@derive Debug Clone Copy PartialEq Eq PartialOrd Ord Default
pub data Mode
  @default
  = Shared
  | Unique
  | Owned

  pub join : Self -> Mode -> Self
  join other =
    | other > it =
      return other
    it

  pub permits : Self -> Mode -> bool
  permits needed = it >= needed

  pub label : Self -> &'static str
  label =
    | it is Mode::Shared = "shared"
    | it is Mode::Unique = "unique"
    | it is Mode::Owned  = "owned"

  pub emits : Self -> &'static str
  emits =
    | it is Mode::Shared = "&"
    | it is Mode::Unique = "&mut "
    | it is Mode::Owned  = ""
```

`least` and `greatest` are the ends of the chain. `of_receiver` reads a method's written
receiver, `&self`, `&mut self` or `self`, and answers `None` for anything else.
`of_written` reads the mode a written type already states: a reference is shared, a
mutable reference unique, and every other type owned.

```voltaic
pub Mode::least : Self
Mode::least = Mode::Shared

pub Mode::greatest : Self
Mode::greatest = Mode::Owned

pub Mode::of_receiver : &str -> Option Self
Mode::of_receiver name =
  trimmed = name.trim ()
  | trimmed == "&mut self" =
    return Some Mode::Unique

  | trimmed == "&self" =
    return Some Mode::Shared

  | trimmed == "self" =
    return Some Mode::Owned
  None

pub Mode::of_written : &Ty -> Self
Mode::of_written written =
  | written is Ty::Con { name, args, .. } =
    | name == "&" && args.len () == 1 =
      return Mode::Shared

    | name == "&mut" && args.len () == 1 =
      return Mode::Unique
    Mode::Owned
  | _                                     = Mode::Owned
```

A mode prints as its label.

```voltaic
instance Display Mode
  fmt : &Self -> &mut Formatter<'_> -> Result
  fmt it f = write! \-> f \-> "{(.label (*it))}"

test "the chain has three elements in cost order"
  assert! \-> Mode::Shared < Mode::Unique
  assert! \-> Mode::Unique < Mode::Owned
  assert_eq! \-> Mode::least () \-> Mode::Shared
  assert_eq! \-> Mode::greatest () \-> Mode::Owned

test "join is the greater of the two"
  assert_eq! \-> Mode::Shared.join Mode::Unique \-> Mode::Unique
  assert_eq! \-> Mode::Unique.join Mode::Shared \-> Mode::Unique
  assert_eq! \-> Mode::Unique.join Mode::Owned \-> Mode::Owned

test "join is commutative, idempotent and has shared as its identity"
  every = [Mode::Shared, Mode::Unique, Mode::Owned]
  mut it = every.into_iter ()
  loop
    Some a = it.next () else break
    assert_eq! \-> a.join a \-> a
    assert_eq! \-> a.join Mode::Shared \-> a
    mut it1 = every.into_iter ()
    loop
      Some b = it1.next () else break
      assert_eq! \-> a.join b \-> b.join a

test "a mode permits everything at or below it"
  assert! \-> Mode::Owned.permits Mode::Shared
  assert! \-> Mode::Owned.permits Mode::Unique
  assert! \-> Mode::Unique.permits Mode::Shared
  assert! \-> !Mode::Shared.permits Mode::Unique
  assert! \-> !Mode::Unique.permits Mode::Owned

test "each mode lowers to the Rust form doc 86 §6.1 names"
  assert_eq! \-> Mode::Shared.emits () \-> "&"
  assert_eq! \-> Mode::Unique.emits () \-> "&mut "
  assert_eq! \-> Mode::Owned.emits () \-> ""

test "a written reference reads back as the mode it is"
  assert_eq! \-> Mode::of_written $ &Ty::applied "&" (vec! \-> Ty::named "str") \-> Mode::Shared
  assert_eq! \-> Mode::of_written $ &Ty::applied "&mut" (vec! \-> Ty::named "Cursor") \-> Mode::Unique
  assert_eq! \-> Mode::of_written $ &Ty::named "u64" \-> Mode::Owned
  assert_eq! \-> Mode::of_written $ &Ty::unit () \-> Mode::Owned

test "a reference to an applied type is still a reference"
  assert_eq! \-> Mode::of_written $ &Ty::applied "&" (vec! \-> Ty::applied "Vec" (vec! \-> Ty::named "u8")) \-> Mode::Shared

test "the default mode is the cheapest one"
  assert_eq! \-> Mode::default () \-> Mode::Shared

test "a receiver's written mode is read off its spelling"
  assert_eq! \-> Mode::of_receiver "&self" \-> Some Mode::Shared
  assert_eq! \-> Mode::of_receiver "&mut self" \-> Some Mode::Unique
  assert_eq! \-> Mode::of_receiver "self" \-> Some Mode::Owned

test "an ordinary parameter is not a receiver"
  assert_eq! \-> Mode::of_receiver "spend" \-> None
  assert_eq! \-> Mode::of_receiver "myself" \-> None
```


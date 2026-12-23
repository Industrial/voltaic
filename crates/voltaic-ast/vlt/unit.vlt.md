# Units of measure

A `unit` declaration names a base unit or defines one from others, and every unit has a
dimension. `UnitDecl` is the declaration, with `rust_name` the type it becomes; `UnitExpr`
is a definition such as `m / s²`, a product of `UnitFactor`s with exponents.
[Doc 104](<../../../docs/104 - 106 - Units of Measure.md>) is the design.

```voltaic
import crate::{Ident, Visibility}

@derive Debug Clone PartialEq Eq
pub data UnitDecl
  pub name       Ident
  pub definition (Option UnitExpr)
  pub dimension  Dimension
  pub visibility Visibility
  pub span       Span
  pub leading    (Vec Trivia)

  pub rust_name : String
  rust_name = capital $ &name.text

@derive Debug Clone PartialEq Eq
pub data UnitExpr
  pub text      String
  pub factors   (Vec UnitFactor)
  pub dimension Dimension
  pub span      Span

@derive Debug Clone PartialEq Eq
pub data UnitFactor
  pub name     Ident
  pub exponent i32
```

`Dimension` is a product of base units raised to powers, kept sorted, positive powers
first, in declaration order, with zero powers dropped, so two spellings of one dimension
compare equal. `times`, `over` and `raised` combine dimensions, and `rust_name` names the
type for one, such as `MPerS2`.

```voltaic
@derive Debug Clone PartialEq Eq PartialOrd Ord Default
pub data Dimension
  pub powers (Vec Power)

  pub is_dimensionless : bool
  is_dimensionless = powers.is_empty ()

  pub times : &Self -> &Dimension -> Dimension
  times other = Dimension::combined (&powers) (&other.powers) 1

  pub over : &Self -> &Dimension -> Dimension
  over other = Dimension::combined (&powers) (&other.powers) (-1)

  pub raised : &Self -> i32 -> Dimension
  raised by = Dimension::combined (&[]) (&powers) by

  pub rust_name : String
  rust_name =
    above : String = ((powers.iter ().filter (\p -> p.exponent > 0)).map (\p -> p.spelled p.exponent)).collect ()
    below : String = ((powers.iter ().filter (\p -> p.exponent < 0)).map (\p -> p.spelled (-p.exponent))).collect ()
    | below.is_empty () = above
    | _                 = format! \-> "{above}Per{below}"
```

`Dimension::base` is a base unit's dimension and `Dimension::combined` the arithmetic the
operations share.

```voltaic
pub Dimension::base : usize -> &str -> Dimension
Dimension::base index name = Dimension {
  powers = vec! \-> Power {
    base = index,
    name = name.to_string (),
    exponent = 1,
  },
}

pub Dimension::combined : &[Power] -> &[Power] -> i32 -> Dimension
Dimension::combined left right sign =
  mut powers : Vec Power = left.to_vec ()
  mut it = right.iter ()
  loop
    Some p = it.next () else break
    found = powers.iter ().position (\q -> q.base == p.base)
    | found is Some at = powers[at].exponent += sign * p.exponent
    | found is None    = powers.push (Power {
      base = p.base,
      name = p.name.clone (),
      exponent = sign * p.exponent,
    })
  mut kept : Vec Power = (powers.into_iter ().filter (\p -> p.exponent != 0)).collect ()
  kept.sort_by_key (\p -> (p.exponent < 0, p.base))
  Dimension {
    powers = kept,
  }
```

`Power` is one base unit and its exponent, and `capital` upper-cases a name's first letter.

```voltaic
@derive Debug Clone PartialEq Eq PartialOrd Ord
pub data Power
  pub base     usize
  pub name     String
  pub exponent i32

  pub spelled : &Self -> i32 -> String
  spelled count =
    head = capital $ &name
    | count == 1 = head
    | _          = format! \-> "{head}{count}"

pub capital : &str -> String
capital name =
  mut out = name.to_string ()
  | out.get_mut (0..1) is Some first = first.make_ascii_uppercase ()
  out

test "a quotient is the numerator then the denominator"
  m       = Dimension::base 0 "m"
  squared = (Dimension::base 1 "s").raised 2
  assert_eq! \-> (m.over (&squared)).rust_name () \-> "MPerS2"

test "equivalent spellings are one dimension"
  m       = Dimension::base 0 "m"
  s       = Dimension::base 1 "s"
  squared = s.raised 2
  inverse = s.raised (-2)
  assert_eq! \-> m.over (&squared) \-> inverse.times (&m)

test "the order is the declaration order, not the writing order"
  kg      = Dimension::base 0 "kg"
  m       = Dimension::base 1 "m"
  squared = (Dimension::base 2 "s").raised 2
  assert_eq! \-> ((m.times (&kg)).over (&squared)).rust_name () \-> "KgMPerS2"

test "a ratio of one unit is dimensionless"
  m       = Dimension::base 0 "m"
  inverse = (Dimension::base 0 "s").raised (-1)
  assert! \-> (m.over (&m)).is_dimensionless ()
  assert_eq! \-> inverse.rust_name () \-> "PerS"
```

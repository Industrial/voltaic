# Ranged integers

A ranged type is a `data` declaration over an integer with bounds, such as a percentage
from 0 to 100. This module reads those declarations and finds the integer literals that
Lattice resolved to one, so the emitter can check each literal against the bounds and
write the constructor for it ([doc 111 §3](<../../../docs/111 - 113 - Ranged Integers.md#3-lowering>),
[§4](<../../../docs/111 - 113 - Ranged Integers.md#4-literals>)).

```voltaic
import voltaic_ast::{DataDecl, Expr, Item, Program, Span, UnaryOp}

import crate::driver::Outcome
import crate::store::Store
import crate::ty::Ty
```

A `Ranged` is one declared type: its name, its inclusive bounds and the Rust integer it
is stored in. `admits` says whether a value lies within the bounds. A `RangedLiteral` is
a literal's span with the ranged type it resolved to.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Ranged
  pub name  String
  pub low   i128
  pub high  i128
  pub width String

  pub admits : &Self -> i128 -> bool
  admits value = low <= value && value <= high

@derive Debug Clone PartialEq Eq
pub data RangedLiteral
  pub span  Span
  pub owner Ranged
```

`ranged_types` collects every ranged declaration in a program, and `ranged_type` reads
one: it answers `None` for a `data` with no range, or a range whose bounds or width cannot
be read.

```voltaic
pub ranged_types : &Program -> Vec Ranged
ranged_types program =
  mut found = Vec::new ()
  mut it = program.items.iter ()
  loop
    Some item = it.next () else break
    | item is Item::Data d && ranged_type d is Some one = found.push one
  found

pub ranged_type : &DataDecl -> Option Ranged
ranged_type d =
  range  = d.range.as_ref ()?
  bounds = range.bounds ()?
  width  = range.width ()?
  Some (Ranged {
    name = d.name.text.clone (),
    low = bounds.0,
    high = bounds.1,
    width,
  })
```

`negated` gives a negated numeric literal a literal hole, so `-5` is tracked as a literal
whose type may be ranged, just as `5` is; any other operand gets a fresh hole.

```voltaic
pub(crate) negated : &Expr -> &mut Store -> Ty
negated e store =
  | e is Expr::Unary { op, operand, .. } && *op == UnaryOp::Neg && operand.as_ref () is Expr::Num { span, .. } = store.literal_hole $ *span
  | _                                                                                                          = store.fresh_hole ()
```

`ranged_literals` walks the literal sites the store recorded, resolves each against the
solved outcome, and keeps those whose type is a nullary constructor named in the table,
once per span.

```voltaic
pub ranged_literals : &Store -> &Outcome -> &[Ranged] -> Vec RangedLiteral
ranged_literals store outcome table =
  mut found : Vec RangedLiteral = Vec::new ()
  mut it = store.literals ().iter ()
  loop
    Some site = it.next () else break
    resolved = outcome.resolved $ &site.1
    Ty::Con {
      name,
      args,
    } = &resolved else continue
    | !args.is_empty () =
      continue
    Some owner = table.iter ().find (\r -> &r.name == name) else continue
    | !found.iter ().any (\f -> f.span == site.0) = found.push (RangedLiteral {
      span = site.0,
      owner = owner.clone (),
    })
  found
```

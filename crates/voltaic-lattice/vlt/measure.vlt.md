# Units of measure and binary operators

The type of a binary operator's result. Most operators settle at once: a comparison unifies
its operands and is `bool`, `&&` and `||` take `bool`, and arithmetic on two settled
numbers keeps their type. Multiplying or dividing two quantities with units produces a new
unit, which is computed here once both sides are known
([doc 104 §4](<../../../docs/104 - 106 - Units of Measure.md#4-lattice>)).

```voltaic
import voltaic_ast.{BinaryOp, Dimension, Span, UnitExpr}

import crate.constraint.Obligation
import crate.driver.borrowed_numeric
import crate.reason.Reason
import crate.store.Store
import crate.ty.Ty
```

`quantity_type` is the type of a literal with a unit: the unit's dimension applied to a fresh
number.

```voltaic
pub(crate) quantity_type : &UnitExpr -> &mut Store -> Ty
quantity_type unit store =
  number = store.fresh_hole!
  shaped (&unit.dimension) number
```

`arithmetic` types a binary operation. When the file declares units and the operation is a
product or a quotient whose operands are not both plain numbers, it defers the answer with a
`Measured` obligation over a fresh result; otherwise it hands over to `binary_type`.

```voltaic
pub(crate) arithmetic : BinaryOp -> Ty -> Ty -> Span -> &mut Store -> Ty
arithmetic op left right span store =
  scales = op == BinaryOp.Mul or op == BinaryOp.Div
  plain  = left.is_resolved! and right.is_resolved! and (measured left $ &store.units).is_none! and (measured right $ &store.units).is_none!
  | not scales or store.units.is_empty! or plain = binary_type op left right span store
  | _                                            =
    result = store.fresh_hole!
    units  = store.units.clone!
    store.require (Obligation.Measured
      lhs: left
      rhs: right
      result: result.clone!
      product: op == BinaryOp.Mul
      units: units) span Reason.EquationBody
    result
```

`settled` discharges a `Measured` obligation once the operands are known. Two quantities
give the product or quotient of their dimensions over the shared number; a quantity and a
number keep the quantity's unit; two numbers stay a number. It returns the pairs of types
the solver unifies. `measured` reads a type as a declared unit over a number, and `shaped`
builds one, leaving a dimensionless result as the bare number.

```voltaic
pub(crate) settled : &Ty -> &Ty -> &Ty -> bool -> &[Dimension] -> Vec (Ty, Ty)
settled left right result product units =
  lhs = measured left units
  rhs = measured right units
  | lhs is Some (unit, number) =
    | rhs is Some (other, held) =
      combined =
        | product = unit.times (&other)
        | _       = unit.over (&other)
      vec (number.clone!, held) (result.clone!, shaped (&combined) number)
    | _                         = vec (right.clone!, number) (result.clone!, left.clone!)
  | rhs is Some (_, held)      = vec (left.clone!, held) (result.clone!, right.clone!)
  | _                          = vec (left.clone!, right.clone!) (result.clone!, left.clone!)

measured : &Ty -> &[Dimension] -> Option (Dimension, Ty)
measured ty units =
  | ty is Ty.Con { name, args } =
    | args.as_slice! is [number] =
      found = units.iter!.find (u -> u.rust_name! == *name)
      Some (found.clone!, number.clone!)
    | _                          = None
  | _                           = None

shaped : &Dimension -> Ty -> Ty
shaped dimension number =
  | dimension.is_dimensionless! = number
  | _                           = Ty.applied (&dimension.rust_name!) (vec number)
```

`binary_type` is the type of every other binary operation. Arithmetic on two settled values
that are not borrowed numbers unifies the operands; otherwise it leaves an `Arithmetic`
obligation, which the solver settles once the operands are known. The tests compute a quotient's unit
and a unit scaled by a number.

```voltaic
pub(crate) binary_type : BinaryOp -> Ty -> Ty -> voltaic_ast.Span -> &mut Store -> Ty
binary_type op left right span store =
  | is_comparison op                                                                                                           =
    store.require (Obligation.Unify left: left right: right) span Reason.EquationBody
    Ty.named "bool"
  | op == BinaryOp.And or op == BinaryOp.Or                                                                                    =
    store.require (Obligation.Unify left: left right: (Ty.named "bool")) span Reason.GuardCondition
    store.require (Obligation.Unify left: right right: (Ty.named "bool")) span Reason.GuardCondition
    Ty.named "bool"
  | is_arithmetic op and left.is_resolved! and right.is_resolved! and not borrowed_numeric left and not borrowed_numeric right =
    store.require (Obligation.Unify left: left.clone! right: right) span Reason.EquationBody
    left
  | is_arithmetic op                                                                                                           =
    result = store.fresh_hole!
    store.require (Obligation.Arithmetic lhs: left rhs: right result: result.clone!) span Reason.EquationBody
    result
  | _                                                                                                                          = store.fresh_hole!

is_comparison : BinaryOp -> bool
is_comparison (BinaryOp.Eq or BinaryOp.Ne or BinaryOp.Lt or BinaryOp.Gt or BinaryOp.Le or BinaryOp.Ge) = true
is_comparison _ = false

is_arithmetic : BinaryOp -> bool
is_arithmetic (BinaryOp.Add or BinaryOp.Sub or BinaryOp.Mul or BinaryOp.Div or BinaryOp.Rem) = true
is_arithmetic _ = false

test "a quotient of two units is the quotient's unit over the shared number"
  m      = Dimension.base 0 "m"
  s      = Dimension.base 1 "s"
  units  = vec m.clone! s.clone! (m.over (&s))
  left   = Ty.applied "M" (vec $ Ty.named "f64")
  right  = Ty.applied "S" (vec $ Ty.named "f64")
  result = Ty.named "out"
  pairs  = settled (&left) (&right) (&result) false $ &units
  assert_eq pairs[1].1 (Ty.applied "MPerS" (vec $ Ty.named "f64"))

test "a unit scaled by a number keeps its unit"
  m      = Dimension.base 0 "m"
  units  = vec m
  left   = Ty.applied "M" (vec $ Ty.named "f64")
  result = Ty.named "out"
  pairs  = settled (&left) (&Ty.named "f64") (&result) true $ &units
  assert_eq pairs[1].1 left
```

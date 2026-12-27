# Sections and comprehensions

`Container` is the collection a comprehension builds, a sequence, set or map, and a
`Qualifier` is one clause of it, a draw `pattern <- source` or a guard.

```voltaic
@!voltaic::propagate

import crate.{BinaryOp, Expr, Ident}

@derive Debug Clone Copy PartialEq Eq
pub data Container
  = Seq
  | Set
  | Map

@derive Debug Clone PartialEq Eq
pub data Qualifier
  = Draw
    pattern crate.Pattern
    source  Expr
  | Guard Expr
```

`Section` is an operator section: `(+ 1)` with the right operand given, `(1 +)` with the
left, or `(.field)`, a field read.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Section
  = Right
    op      BinaryOp
    operand (Box Expr)
  | Left
    op      BinaryOp
    operand (Box Expr)
  | Field (Vec Ident)
```

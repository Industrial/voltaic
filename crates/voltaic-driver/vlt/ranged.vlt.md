# Literals of a ranged integer type

A ranged integer type admits only the values in its declared range. A literal that
Lattice typed as one is checked here against the range, and rewritten so that rustc
evaluates the construction during compilation. [doc 111, Ranged Integers](<../../../docs/111 - 113 - Ranged Integers.md>) is the design.

`Plan` holds the literals Lattice found, each with the type that owns it, and the
refusals.

```voltaic
import std.cell.RefCell

import voltaic_ast.{Expr, Program, Span, UnaryOp}
import voltaic_diag.Code
import voltaic_lattice.{Outcome, RangedLiteral, Store, ranged_literals, ranged_types}

import crate.annotate.Unresolved
import crate.visit.Pass

@derive Debug PartialEq Eq
pub data Plan
  pub literals (Vec RangedLiteral)
  pub written  (RefCell (Vec (Span, String)))
  pub refused  (RefCell (Vec (Span, Unresolved)))
```

`lower` returns at once when the program declares no ranged type or uses no literal as
one, and otherwise runs the `Ranged` pass of [`visit`](visit.vlt.md).

```voltaic
pub(crate) lower : &mut Program -> &Store -> &Outcome -> Vec Unresolved
lower program store outcome =
  table = ranged_types program
  | table.is_empty! = Vec.new!
  | _               =
    plan = Plan
      literals: ranged_literals store outcome table.as_slice!
      written: RefCell.new $ Vec.new!
      refused: RefCell.new $ Vec.new!
    | plan.literals.is_empty! = Vec.new!
    | _                       =
      crate.visit.rewrite_program program (Pass.Ranged $ &plan)
      open : Vec Unresolved = (plan.refused.into_inner!.into_iter!.map (r -> r.1)).collect!
      open.sort_by_key (u -> u.span)
      open
```

`lower_site` handles one literal. A value outside the range is refused, with the range
in the message. The expression becomes `const { T::new(n).unwrap() }`, so even a
literal this check missed would fail to compile and not at run time.

```voltaic
pub(crate) lower_site : &mut Expr -> &Plan -> ()
lower_site e plan =
  | literal_of e plan is Some site =
    | plan.literals.iter!.find (l -> l.span == site.0) is Some found =
      owner = &found.owner
      written = site.1
      parsed : Option i128 = written.parse!.ok!
      | parsed is Some value =
        plan.written.borrow_mut!.push (site.0, written.clone!)
        mut refused = plan.refused.borrow_mut!
        refused.retain (r -> r.0 != site.0)
        | not owner.admits value = refused.push (site.0, Unresolved
          name: format "a literal becomes a `{owner.name}` only inside its range, which Lattice checks where it is written; a value known only at run time enters through `{owner.name}::new`, which returns `None` outside it"
          shown: format "`{written}` is outside `{owner.name}`, whose values are `{owner.low}..={owner.high}`"
          span: e.span!
          code: Code.RangeLiteral
          related: Vec.new!)
        *e = Expr.RustHatch
          code: format "const {{ {owner.name}::new({written}).unwrap() }}"
          span: e.span!
        ()
      | _                    = ()
      ()
    | _                                                              = ()
    ()
  | _                              = ()
```

`literal_of` reads the literal's span and text, taking a leading minus with it.

```voltaic
literal_of : &Expr -> &Plan -> Option (Span, String)
literal_of e plan = 'done
  | e is Expr.Num { text, span }                               = Some (*span, text.replace "_" "")
  | e is Expr.Unary { op, operand, .. } and *op == UnaryOp.Neg =
    Expr::RustHatch {
      span,
      ..
    } = operand.as_ref! else break 'done None
    known  = (plan.written.borrow!.iter!.find (w -> w.0 == *span)).map (w -> w.1.clone!)
    digits = known?
    | digits.starts_with '-' = None
    | _                      = Some (*span, format "-{digits}")
  | _                                                          = None
```

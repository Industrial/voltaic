# Blocks and statements

A `Block` is an indented body: its statements and span. `HANDLER` is the name prefix the
parser gives the binding that holds an effect handler, so a block whose first statement
binds it is a handled block ([doc 114](<../../../docs/114 - 116 - User-Declared Effects.md>)).

```voltaic
import crate::{Expr, Item, Pattern, TypeExpr}

pub const HANDLER : &str = "__vlt_with"
```

`sole_expression` is the block's only expression when it has one statement that is not a
statement form and carries no comments, which is when the emitter may write the expression
without braces. `handler` finds the handler binding.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Block
  pub stmts (Vec Stmt)
  pub span  Span

  pub sole_expression : Option (&Expr)
  sole_expression =
    | stmts.as_slice () is [stmt] && !stmt.expr.is_statement_form () && stmt.leading.is_empty () && stmt.trailing.is_none () = Some $ &stmt.expr
    | _                                                                                                                           = None

  pub handler : Option (&Binding)
  handler =
    first = stmts.first ()?
    Expr::Binding bound = &first.expr else return None
    | &bound.pattern is Pattern::Binding name && name.text.starts_with HANDLER = Some $ bound.as_ref ()
    | _                                                                        = None
```

`Stmt` is one statement: an expression with its span and the comments above and after it.
`where_entry_name` is the single name a `where` entry defines, a binding of one name or a
local function.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Stmt
  pub expr     Expr
  pub span     Span
  pub leading  (Vec Trivia)
  pub trailing (Option Trivia)

  pub where_entry_name : Option String
  where_entry_name =
    | &expr is Expr::Binding b         =
      | b.pattern.binders ().as_slice () is [one] = Some $ one.clone ()
      | _                                         = None
    | &expr is Expr::Item { item, .. } =
      | item.as_ref () is Item::Fn decl = Some $ decl.name.text.clone ()
      | _                               = None
    | _                                     = None
```

`Binding` is `pattern = value`, with an optional type, whether it is `mut`, and the block
after `else` that runs when a refutable pattern does not match.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Binding
  pub pattern     Pattern
  pub ty          (Option TypeExpr)
  pub value       Expr
  pub is_mut      bool
  pub r#otherwise (Option Block)
  pub span        Span
```

`Condition` is a guard: one or more operands, each an expression or a pattern test
`expr is Pattern`. `sources` lists the expressions the operands read, `has_pattern` says
whether any operand binds, and `Condition::plain` wraps a single expression.

```voltaic
@derive Debug Clone PartialEq Eq
pub data Condition
  pub operands (Vec crate::ConditionOperand)

  pub sources : Vec (&Expr)
  sources =
    mut found = Vec::new ()
    mut each = operands.iter ()
    loop
      Some operand = each.next () else break
      | operand is ConditionOperand::Expr held              = found.push held
      | operand is ConditionOperand::Pattern { source, .. } = found.push source
    found

  pub has_pattern : bool
  has_pattern = operands.iter ().any (\o ->
    | o is ConditionOperand::Pattern { .. } = true
    | _                                     = false)

pub Condition::plain : Expr -> Self
Condition::plain expr = Condition {
  operands = [ConditionOperand::Expr expr] : Vec ConditionOperand,
}

@derive Debug Clone PartialEq Eq
pub data ConditionOperand
  = Expr crate::Expr
  | Pattern
    pattern crate::Pattern
    source  crate::Expr
```

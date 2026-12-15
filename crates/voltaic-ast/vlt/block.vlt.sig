# voltaic 2 signature sidecar — generated, do not edit
sole_expression : Block -> Option<&Expr> ! none @ it shared
handler : Block -> Option<&Binding> ! none @ it shared
where_entry_name : Stmt -> Option<String> ! none @ it shared
sources : Condition -> Vec<&Expr> @ it shared
has_pattern : Condition -> bool @ it shared
plain : Expr -> Condition @ expr owned
HANDLER : &str
Block.stmts field
Block.span field
Block.sole_expression method
Block.handler method
Stmt.expr field
Stmt.span field
Stmt.leading field
Stmt.trailing field
Stmt.where_entry_name method
Binding.pattern field
Binding.ty field
Binding.value field
Binding.is_mut field
Binding.r#otherwise field
Binding.span field
Condition.operands field
Condition.sources method
Condition.has_pattern method
Condition.plain method
ConditionOperand.0 field
ConditionOperand.pattern field
ConditionOperand.source field

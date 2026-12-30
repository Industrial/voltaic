# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
ConditionOperand.Expr variant 1
ConditionOperand.Pattern variant 2
hash vh1:12125df1688d701a8c6130dcd42a56482feec351ecf87a9bd345e3873e202321 HANDLER
hash vh1:839a0ce608565c9bcce0cf4b680f4a316be6e471f60d95fe015e8b56d752075d Block
hash vh1:7740e516c8db0f53e0956829075a30e8e0a55c7526a1c74e582ddca5f6b8a838 Block::sole_expression
hash vh1:62e3b2e4d5612bb7598574d36145c60ec53dcefb17ea63ceb70febae286f16fb Block::handler
hash vh1:9548d420a915f94cfbd556929545ee4fb80cf2c0be5d494ba90ad37ed899d21d Stmt
hash vh1:880d08c8ef633eacefeee532ec8947881d5ae4a18b37f0a2be7ae26803a820f6 Stmt::where_entry_name
hash vh1:ae4cd5bb9d699263a1e60831e1fea80ea94dc766eb92897261a8efd58cdad043 Binding
hash vh1:df49c015351f70cbcb27ff18178d2181e34c33e203da7dff388a325ef80acadf Condition
hash vh1:954cabaa853f0803e38fa90e2fc39090a1def3175ea0fbd141f91cbb7dbc9740 Condition::sources
hash vh1:abe82cc652e1c0f809ac0ca88a3a1bb34eb3cac5f35a25aa91c88ffea32886c9 Condition::has_pattern
hash vh1:196ea111d921611e4eafddbc11a4c2067e82a571a7636d804a06477d16f06964 Condition::plain
hash vh1:e829c8d1bcc6bfffbda322d6a4be63fd45278cd31e1b33447f1917a26f0ef47b ConditionOperand

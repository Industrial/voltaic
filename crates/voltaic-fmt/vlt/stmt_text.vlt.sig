# voltaic 2 signature sidecar — generated, do not edit
stmt_text : &Stmt -> usize -> &str -> String ! mut widest @ stmt owned, indent owned, source owned
stmts_text : &[Stmt] -> usize -> &str -> String ! mut widest @ stmts shared, indent shared, source shared
stmt_parts : &Stmt -> usize -> &str -> (String, Option<String>) ! none + mut widest @ stmt shared, indent owned, source owned
comment_text : &Option<Trivia> -> Option<String> ! none @ trailing shared
aligned_text : &[(String, Option<String>)] -> String ! mut widest @ lines shared
last_width : &str -> usize @ text shared
binding_text : &Binding -> usize -> &str -> String ! mut widest @ binding shared, indent shared, source shared
block_text : &Block -> usize -> &str -> String ! mut widest @ block shared, indent owned, source owned
case_arms_text : &[CaseArm] -> usize -> &str -> String ! mut widest @ arms shared, indent shared, source shared
case_arm_parts : &CaseArm -> usize -> &str -> (String, Option<String>) ! none + mut widest @ arm shared, indent shared, source shared
code_text : &Expr -> usize -> &str -> String ! mut widest @ expr shared, indent owned, source owned
condition_text : &Condition -> usize -> &str -> String @ condition shared, indent shared, source shared
ladder_text : &Expr -> usize -> &str -> String @ expr shared, indent shared, source shared
ladder_rows : &Expr -> usize -> &str -> &mut Vec<String> -> () @ expr shared, indent shared, source shared, rows shared
chained_row : &Block -> Option<&Expr> ! none @ block shared
indent_text : usize -> String @ indent owned
label_text : &Option<String> -> String @ label shared
trivia_text : &Trivia -> usize -> String @ trivium shared, indent shared
with_marker : &str -> &str -> &str -> String @ pad shared, marker shared, text shared

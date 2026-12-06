# voltaic 2 signature sidecar — generated, do not edit
stmt_text : &Stmt -> usize -> &str -> String @ stmt owned, indent owned, source owned
stmts_text : &[Stmt] -> usize -> &str -> String @ stmts shared, indent shared, source shared
stmt_parts : &Stmt -> usize -> &str -> (String, Option<String>) @ stmt shared, indent owned, source owned
comment_text : &Option<Trivia> -> Option<String> ! none @ trailing shared
aligned_text : &[(String, Option<String>)] -> String @ lines shared
last_width : &str -> usize @ text shared
binding_text : &Binding -> usize -> &str -> String @ binding shared, indent shared, source shared
block_text : &Block -> usize -> &str -> String @ block shared, indent owned, source owned
case_arms_text : &[CaseArm] -> usize -> &str -> String @ arms shared, indent shared, source shared
case_arm_parts : &CaseArm -> usize -> &str -> (String, Option<String>) @ arm shared, indent shared, source shared
code_text : &Expr -> usize -> &str -> String @ expr shared, indent owned, source owned
condition_text : &Condition -> usize -> &str -> String @ condition shared, indent shared, source shared
else_text : &Option<Block> -> usize -> &str -> String @ r#otherwise shared, indent shared, source shared
indent_text : usize -> String @ indent owned
label_text : &Option<String> -> String @ label shared
trivia_text : &Trivia -> usize -> String @ trivium shared, indent shared
with_marker : &str -> &str -> &str -> String @ pad shared, marker shared, text shared

# voltaic 2 signature sidecar — generated, do not edit
await_tail : &mut FnDecl -> Option<&str> -> &Rewrites -> () ! mut f + mut first + mut kept @ f unique, head shared, plan shared
awaited_rows : &Block -> Block @ body shared
lifted : &str -> &Block -> &[(Span, Expr)] -> Span -> Expr ! mut last @ path shared, body shared, pures shared, span owned
infer_async : &mut Program -> () ! mut b + mut f + mut grew + diverge @ program shared
consumed : &mut Vec<voltaic_ast::Trivia> -> bool @ leading shared
deferred_blocks : &mut Block -> Vec<String> ! mut b @ block shared
clause_awaits : &Clause -> &[String] -> bool ! diverge @ clause shared, known owned
body_awaits : &ClauseBody -> &[String] -> bool ! diverge @ __vlt_a0 shared, known owned
block_awaits : &Block -> &[String] -> bool ! diverge @ block shared, known shared
awaits : &Expr -> &[String] -> bool ! diverge @ e shared, known owned
awaits_future : &Expr -> &[String] -> bool @ value shared, known owned
output_of : &str -> Option<String> ! none @ text shared
LAST : &str

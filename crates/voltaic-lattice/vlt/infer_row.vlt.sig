# voltaic 2 signature sidecar — generated, do not edit
clause_row : &[voltaic_ast::Clause] -> Row ! mut found @ clauses owned
clause_row_with : &[voltaic_ast::Clause] -> &[(String, Row)] -> Row ! mut found @ clauses shared, known shared
block_row : &Block -> Row ! mut found @ block owned
block_row_with : &Block -> &[(String, Row)] -> Row ! mut found @ block shared, known shared
expr_row : &Expr -> Row ! mut found @ e owned
expr_row_with : &Expr -> &[(String, Row)] -> Row ! mut found @ e shared, known owned
argument_row : &Expr -> &[(String, Row)] -> Row ! mut found @ argument shared, known owned
condition_row_with : &Condition -> &[(String, Row)] -> Row ! mut found @ condition shared, known shared
all_rows_with : &[Expr] -> &[(String, Row)] -> Row ! mut found @ items shared, known shared
do_row_with : &Block -> &[(String, Row)] -> Row ! mut found @ body shared, known shared
tried_row : &[voltaic_ast::Clause] -> &[(String, Row)] -> Row ! mut found @ clauses shared, known shared
tried : &[(String, Row)] -> bool @ known shared
tried_inner : &Expr -> &[(String, Row)] -> Row ! mut found @ inner shared, known shared
consumed : Row -> &[(String, Row)] -> Row @ reached owned, known shared
called : &str -> &[(String, Row)] -> Row @ name shared, known shared
io_path : &str -> bool @ text shared
under : &str -> &str -> bool @ text shared, entry shared
imported_io : &str -> &[(String, Row)] -> bool @ text shared, known shared
io_imports : &Program -> Vec<(String, Row)> ! mut current + mut depth + mut leaves @ program shared
expand : &str -> &str -> &mut Vec<(String, String)> -> () ! mut current + mut depth @ prefix shared, text shared, found shared
top_level_parts : &str -> Vec<String> ! mut current + mut depth @ text shared
leaf : &str -> &str -> Option<(String, String)> ! none @ prefix owned, text shared
joined : &str -> &str -> String @ prefix shared, text shared
last_segment : &str -> String @ path shared
io_aliases : &str -> &str -> Vec<String> @ local shared, full shared
root_of : &Expr -> String @ __vlt_a0 shared
fail_of : &Ty -> Option<Effect> ! none @ declared shared
IO_MACROS : &[&str]
IO_PATHS : &[&str]
PANICKING : &[&str]
TRIED : &str
NO_CALLEES : &[(String, Row)]

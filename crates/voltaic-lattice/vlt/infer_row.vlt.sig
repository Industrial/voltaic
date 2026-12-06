# voltaic 2 signature sidecar — generated, do not edit
clause_row : &[voltaic_ast::Clause] -> Row @ clauses owned
clause_row_with : &[voltaic_ast::Clause] -> &[(String, Row)] -> Row @ clauses shared, known shared
block_row : &Block -> Row @ block owned
block_row_with : &Block -> &[(String, Row)] -> Row @ block shared, known shared
expr_row : &Expr -> Row @ e owned
expr_row_with : &Expr -> &[(String, Row)] -> Row @ e shared, known owned
do_row_with : &Block -> &[(String, Row)] -> Row @ body shared, known shared
called : &str -> &[(String, Row)] -> Row @ name shared, known shared
io_path : &str -> bool @ text shared
under : &str -> &str -> bool @ text shared, entry shared
imported_io : &str -> &[(String, Row)] -> bool @ text shared, known shared
io_imports : &Program -> Vec<(String, Row)> @ program shared
expand : &str -> &str -> &mut Vec<(String, String)> -> () @ prefix shared, text shared, found shared
top_level_parts : &str -> Vec<String> @ text shared
leaf : &str -> &str -> Option<(String, String)> ! none @ prefix owned, text shared
joined : &str -> &str -> String @ prefix shared, text shared
last_segment : &str -> String @ path shared
io_aliases : &str -> &str -> Vec<String> @ local shared, full shared
root_of : &Expr -> String @ target shared
fail_of : &Ty -> Option<Effect> ! none @ declared shared
IO_MACROS : &[&str]
IO_PATHS : &[&str]
PANICKING : &[&str]
NO_CALLEES : &[(String, Row)]

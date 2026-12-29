# voltaic 2 signature sidecar — generated, do not edit
performs_io : &str -> bool @ name shared
clause_row : &[voltaic_ast::Clause] -> Row ! mut found + diverge @ clauses owned
clause_row_with : &[voltaic_ast::Clause] -> &[(String, Row)] -> Row ! mut found + diverge @ clauses shared, known shared
block_row : &Block -> Row ! mut found + diverge @ block owned
block_row_with : &Block -> &[(String, Row)] -> Row ! mut found + diverge @ block shared, known shared
expr_row : &Expr -> Row ! mut found + diverge @ e owned
expr_row_with : &Expr -> &[(String, Row)] -> Row ! mut found + diverge @ e shared, known owned
awaited : Row -> Row @ reached owned
call_row : &str -> &[Expr] -> &[(String, Row)] -> Row @ name owned, args shared, known shared
parallel_body_row : &Expr -> &[Qualifier] -> &[(String, Row)] -> Row ! mut first_seen + mut found + diverge @ element shared, qualifiers shared, known shared
argument_row : &Expr -> &[(String, Row)] -> Row ! mut found + diverge @ argument shared, known owned
condition_row_with : &Condition -> &[(String, Row)] -> Row ! mut found + diverge @ condition shared, known shared
all_rows_with : &[Expr] -> &[(String, Row)] -> Row ! mut found + diverge @ items shared, known shared
do_row_with : &Block -> &[(String, Row)] -> Row ! mut found + diverge @ body shared, known shared
escape_row_with : &Expr -> &[(String, Row)] -> Row ! mut found + diverge @ e shared, known shared
escaping : &[(String, Row)] -> bool @ known shared
escape : &[(String, Row)] -> Row @ known shared
tried_row : &[voltaic_ast::Clause] -> &[(String, Row)] -> Row ! mut found + diverge @ clauses shared, known shared
tried : &[(String, Row)] -> bool @ known shared
tried_inner : &Expr -> &[(String, Row)] -> Row ! mut found + diverge @ inner shared, known shared
consumed : Row -> &[(String, Row)] -> Row @ reached owned, known shared
member_key : &str -> String @ name shared
called_member : &str -> &[(String, Row)] -> Row @ name owned, known owned
called_name : &str -> &[(String, Row)] -> Row @ name owned, known owned
called : &str -> &[(String, Row)] -> Row @ name shared, known shared
io_path : &str -> bool @ text shared
under : &str -> &str -> bool @ text shared, entry shared
imported_io : &str -> &[(String, Row)] -> bool @ text shared, known shared
io_imports : &Program -> Vec<(String, Row)> ! mut current + mut depth + mut leaves + diverge @ program shared
leaves_of : &voltaic_ast::ImportDecl -> Vec<(String, String)> ! mut current + mut depth + mut leaves + diverge @ decl shared
imported_leaves : &Program -> Vec<(String, String)> ! mut current + mut depth + mut leaves + diverge @ program shared
expand : &str -> &str -> &mut Vec<(String, String)> -> () ! mut current + mut depth + diverge @ prefix shared, text shared, found shared
top_level_parts : &str -> Vec<String> ! mut current + mut depth @ text shared
leaf : &str -> &str -> Option<(String, String)> ! none @ prefix owned, text shared
joined : &str -> &str -> String @ prefix shared, text shared
last_segment : &str -> String @ path shared
io_aliases : &str -> &str -> Vec<String> @ local shared, full shared
root_of : &Expr -> String @ __vlt_a0 shared
discards : &Expr -> bool @ __vlt_a0 shared
fail_of : &Ty -> Option<Effect> ! none @ declared shared
IO_PATHS : &[&str]
PANICKING : &[&str]
TRIED : &str
ESCAPES : &str
MEMBERS : &str
NO_CALLEES : &[(String, Row)]

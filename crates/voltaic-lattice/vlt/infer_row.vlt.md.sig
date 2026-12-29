# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:cf6e338da957b28851b431cc9afbe450e7e414ab7281f1f7028eb2aa277c428d performs_io
hash vh1:6312cff1cee7dd3f64d8ad90f4a5b165052cb58d79fcfbd9b6d2c0286d1854d0 IO_PATHS
hash vh1:54a4b94508baf0bc7d9cbbc4cfb00bb33969fca0771d19960cf922ad43c69c9a PANICKING
hash vh1:9d1322b8c4ffdc74ce99944910c9a1e538a8d8e696ba235ddc74179819b1e422 TRIED
hash vh1:f9fc1d878cfce3b9a952ea78d062b7ba6a7b0213c136b75568281735900b20c6 ESCAPES
hash vh1:656f8e1a02e51401b9fa78667d1713763a31fde0a0a4f91285f842daaa0026cd NO_CALLEES
hash vh1:8cf7afaf661e4a8780fdc7352583bac18db0d7e9687f28932d94a887d525c3a7 clause_row
hash vh1:bab1059d599caad02c121f7593969198bd6bb0704a6dbe080d400106e5a329ec clause_row_with
hash vh1:f9b8d4b5de4b9987242c59e5cf8d0fa2aa7ef52298da2c50d8a23d9ee8af3b75 block_row
hash vh1:dcd88d248e647f9409c4aabcd4ce64a473309f0beae17e122406aa013b5e9881 block_row_with
hash vh1:70be9d89c7d1562e84dcfee1555f87f2bdd58439bdb3013ffd253a45ed8943e0 expr_row
hash vh1:1b08154659967a90536e41b55f30b5c25a6679ea990ca2281cae4e846656439a expr_row_with
hash vh1:561f68c01eb3ccac87e87cdf25a619c7cdd24b4a50b011756de19a502eb7a258 awaited
hash vh1:7fd809020b81c81b98002229eb9dbc6a9af46e5801c7e4aeb478e6b9ca9a4888 call_row
hash vh1:81708c89bf15a04c0c4b3bc9625d6fcf061e2cf4fd4d548b535e05c29165d290 parallel_body_row
hash vh1:d14b8592317392814ee5d5cc94c84b0312d47c3260627ff5f002e9a0f613baf8 escape_row_with
hash vh1:2aae9002dd605c0c25b99bfda8192f2e89e2a0e663f9a3922fbc0ba7a8cd9d93 tried_row
hash vh1:f05497c10658f54ffd97c2d7448fb244eaaa9aab434e965c7f609d82f9a0a4ce io_path
hash vh1:415e9b6fd8add769e2cc1264411c358f700667a871b9e36cfa3cf2cf548843f9 io_imports
hash vh1:88e29171158b9013016d035743813542fe37b6ab56985aaa617f74d483bb29ef imported_leaves
hash vh1:f63e2299c0df9da0e964decd51ca525db072ecca26e9d382c9642a45308d3c9d fail_of

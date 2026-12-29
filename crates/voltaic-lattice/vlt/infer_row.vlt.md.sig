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
hash vh1:035f3243326f75d21e7b447aa43228f39de875e18e269cc2d2e121dc5378dfc9 MEMBERS
hash vh1:656f8e1a02e51401b9fa78667d1713763a31fde0a0a4f91285f842daaa0026cd NO_CALLEES
hash vh1:0858b9378741085256cad7358ae25f36ff591e6274243e56979b23e6bb32065b clause_row
hash vh1:92f2dd44fdaa0e2f1b72d6805e09efeb4ff8545210b65e47b7354193cd0a1b5a clause_row_with
hash vh1:15a3b6fbb2dcdcab1e85942d695aaf70173500b64dee89a251a245f5ff4abf18 block_row
hash vh1:4b904d57d66a93814b45860e4c0bd5a95a41d54f2ee8e2299a724b634304843c block_row_with
hash vh1:727c4b0a6f11e9623173ec733eac3c9bd22df1395f11fbde3ab75e85517a3f15 expr_row
hash vh1:b9e83bd4e531475c479f83734c3d53c7f16782c481078192b3e59cdfa28ac6b8 expr_row_with
hash vh1:561f68c01eb3ccac87e87cdf25a619c7cdd24b4a50b011756de19a502eb7a258 awaited
hash vh1:95ee1d42fae746010e284ee0d1d2655d7c87f66364ce12f2b2558c6b250c4150 call_row
hash vh1:8213885d91ebad4585477d8e6a7f4759e4dddd322a4020ff71554262ebd75b39 parallel_body_row
hash vh1:1473c2b05866b0fc77ee0dfeb96c119513553e61ad54db58e7189ca8854c5d54 escape_row_with
hash vh1:7bf57646cf95ea482c44f164947ede2427f89ee21a48d9f550139f5014fddb73 tried_row
hash vh1:ee15b97686956ebd119129969ebf31689da129f5cba4f40bcc8e4a6188f84ef0 member_key
hash vh1:f05497c10658f54ffd97c2d7448fb244eaaa9aab434e965c7f609d82f9a0a4ce io_path
hash vh1:415e9b6fd8add769e2cc1264411c358f700667a871b9e36cfa3cf2cf548843f9 io_imports
hash vh1:88e29171158b9013016d035743813542fe37b6ab56985aaa617f74d483bb29ef imported_leaves
hash vh1:f63e2299c0df9da0e964decd51ca525db072ecca26e9d382c9642a45308d3c9d fail_of

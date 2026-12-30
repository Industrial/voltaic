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
hash vh1:ce92324cea1f37a9a9a980c39c21e25d9acab0a226e7696c05123d75000b002e clause_row
hash vh1:10a6b4497df19efd4cc22c5d48a5ae2d58b1a793e800887fde1ce998417d0635 clause_row_with
hash vh1:878de4998401340dc9b905c645e6f49400c282a7f11dd358f297449d53d450d7 block_row
hash vh1:2f565d850d459d28fab6c09e4ccb97c1a5ff22ad00b7a96540f8fd2c5e56bf8a block_row_with
hash vh1:06beaa68f4899ab5a9a648a596aa648e334ca7b8af109b663069b77d2b00b783 expr_row
hash vh1:c85ffd4053bc9646d425eef3635e89fd79724171b7e8db7bae267cd7253117b2 expr_row_with
hash vh1:65bed6f1a890fb76aa3ffbe907386667103130575ce4e5686d84b38176f865dd awaited
hash vh1:d7b6500bef67729d397048dcf49489175b20b9755721e57cff5adc11ff47f4eb call_row
hash vh1:e229b550e23cf4370afbfed4d69a429d0f7808430ae74777e2054243f2ef98b5 parallel_body_row
hash vh1:3d752eab33cdd16127976eda7f2439e6b95cb12743b945fc8e2caf5e183dd0a2 escape_row_with
hash vh1:ed48e9761fb113305dac6aa5fae96100f53240999ff8c49ba5e08a00dfe56577 tried_row
hash vh1:ee15b97686956ebd119129969ebf31689da129f5cba4f40bcc8e4a6188f84ef0 member_key
hash vh1:fe6fde67810462702feb53a724463041d2d97a3b05de7a648e002d9d40c62db0 io_path
hash vh1:b0127e9b901fb233eb63fff88054f84487e889dd9958846071bcaf96253042e4 io_imports
hash vh1:c02d16bc993b5b9a1d533c9acb0bb84e721cf0e5807c01cdd93c612bd55d9302 imported_leaves
hash vh1:9ff82e776b634a95f94b501660153518e133708970c94eccc61c22bc43e8e715 fail_of

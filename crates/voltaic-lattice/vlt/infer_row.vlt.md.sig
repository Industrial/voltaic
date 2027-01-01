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
hash vh1:9a223f1ed55b07bee18cca066e76b9121893f45941e2e2d5c4c1d8ce967f5019 clause_row
hash vh1:d51f2cdf870b498bf838903ab4eb4b612bf0d2e82abead82838adeac1d8f9a5f clause_row_with
hash vh1:667412073520d47dab8c06674ade778fcc80e62e020323c12e02b451681b851c block_row
hash vh1:8febb50e176bd4fd538776d80e48f57c8dfb0f431ae3b85993b5d10c6126b600 block_row_with
hash vh1:31e3341e6ed9721f52033efbb6550b2683b3a83049d9d4addf4e828b6fbb70d7 expr_row
hash vh1:c71d22b4b1e3f61e13186fcf39ec495938f9d03d393495d0cbda638d25c175cb expr_row_with
hash vh1:65bed6f1a890fb76aa3ffbe907386667103130575ce4e5686d84b38176f865dd awaited
hash vh1:f6ccd54bdbce1143519ce51331a0fdbc55fb6bc48ed9600b0ddd8ea3f0125e21 call_row
hash vh1:a4e014c850c0b452a4c303c4868852d6b8a461b136d37d38a1e625bc2caed16e parallel_body_row
hash vh1:dd0eeadfc1fc5f9bbc64df6ea7a7abcf8c4937bbce8ee868bab560d9326bbb2a escape_row_with
hash vh1:30bdb33887d6874256fc9f82180e9a836bc5316fb4f6ea446c6f365802c7e3ba tried_row
hash vh1:ee15b97686956ebd119129969ebf31689da129f5cba4f40bcc8e4a6188f84ef0 member_key
hash vh1:fe6fde67810462702feb53a724463041d2d97a3b05de7a648e002d9d40c62db0 io_path
hash vh1:b0127e9b901fb233eb63fff88054f84487e889dd9958846071bcaf96253042e4 io_imports
hash vh1:c02d16bc993b5b9a1d533c9acb0bb84e721cf0e5807c01cdd93c612bd55d9302 imported_leaves
hash vh1:9ff82e776b634a95f94b501660153518e133708970c94eccc61c22bc43e8e715 fail_of

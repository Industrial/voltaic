# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:12b7ec697999ab244ba1fc1eeb0be17a714d16a5310a93488721233ff3dfa55b LAST
hash vh1:ef4e87bc3a753fdaeb4b1bd7299d2247a7cf65be9d93d279659887b26d4233c0 await_tail
hash vh1:dd8f8c964708ae7dea0e16bcb49fe436501c47dd3f14b03e015b9994a666aa2e awaited_rows
hash vh1:0c68a882bea9937dd962edaf7049864a7c7de6d214fe647578ed29d8bba7a010 lifted
hash vh1:c0c093bf61b8816046023d0524a93810b0157f8514ced15a9a16734557b10f9b infer_async
hash vh1:1ac23ecb15e6f652350a244141a0f27809215732b2b0face1341d677ff293aac output_of

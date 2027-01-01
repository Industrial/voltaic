# voltaic interface 1.0 — generated, do not edit
edition 4.0
await_tail : &mut FnDecl -> Option<&str> -> &Rewrites -> () ! mut f + mut first + mut kept @ f unique, head shared, plan shared
awaited_rows : &Block -> Block @ body shared
lifted : &str -> &Block -> &[(Span, Expr)] -> Span -> Expr ! mut last @ path shared, body shared, pures shared, span owned
infer_async : &mut Program -> () ! mut b + mut f + mut grew + diverge @ program shared
marked : &mut FnDecl -> &mut Vec<String> -> () ! mut b + mut f @ f unique, known shared
consumed : &mut Vec<voltaic_ast::Trivia> -> bool @ leading shared
deferred_blocks : &mut Block -> Vec<String> ! mut b @ block shared
clause_awaits : &Clause -> &[String] -> bool ! diverge @ clause shared, known owned
body_awaits : &ClauseBody -> &[String] -> bool ! diverge @ __vlt_a0 shared, known owned
block_awaits : &Block -> &[String] -> bool ! diverge @ block shared, known shared
awaits : &Expr -> &[String] -> bool ! diverge @ e shared, known owned
awaits_future : &Expr -> &[String] -> bool @ value shared, known owned
colours : &Program -> Vec<(Span, bool)> @ program shared
coloured : &FnDecl -> bool @ f shared
future_tail : &FnDecl -> bool @ f shared
output_of : &str -> Option<String> ! none @ text shared
LAST : &str
hash vh1:12b7ec697999ab244ba1fc1eeb0be17a714d16a5310a93488721233ff3dfa55b LAST
hash vh1:236a3ced98666a6f9362f7b9f3bc5ac0c8193329e3d3521abd077d534c654ff4 await_tail
hash vh1:e703f70be5bf7cd7379ae7f3008a5c0d0de97faff6e582a030858dd0e9a04753 awaited_rows
hash vh1:853de805de394779bd5fd2b626f4339471f8fb9b4009bbe995b9961f2c017ea2 lifted
hash vh1:3188402e8a6e2a4b2f91c9249610cbab7066818e50f2ce0f3bc7ea9e3860dcd9 infer_async
hash vh1:6f7cec08b4a83ac094292ee2f450cb1e33117f3aef81f63e6987b4439b5e4b6d colours
hash vh1:9b4c24ba7d6a65059b26a4f688b412ff4cd64a5509d51108146b29fe191ccd4e output_of

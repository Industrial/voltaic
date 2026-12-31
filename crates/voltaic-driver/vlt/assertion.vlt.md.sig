# voltaic interface 1.0 — generated, do not edit
edition 4.0
is_empty : Assertions -> bool @ it shared
exits_of : &Clause -> Vec<Expr> ! diverge @ clause shared
walk_returns : &mut Clause -> &Exits -> () @ clause shared, watch shared
tails_of_block : &Block -> &mut Vec<Expr> -> () ! diverge @ block shared, found shared
tails_of : &Expr -> &mut Vec<Expr> -> () ! diverge @ e shared, found shared
exit_site : &mut Expr -> &Exits -> () ! mut ? @ e shared, watch shared
wrap_tails_block : &mut Block -> &[Span] -> &Expr -> () ! mut ? + diverge @ block shared, wrap shared, check shared
wrap_tails : &mut Expr -> &[Span] -> &Expr -> () ! mut ? + diverge @ e shared, wrap shared, check shared
asserted : Expr -> &Expr -> Expr @ value owned, check shared
statement : Expr -> Stmt @ expr owned
assertion : &Expr -> Span -> Expr @ check shared, span owned
runtime : &Expr -> Expr @ e shared
runtime_with : &Expr -> &Expr -> Expr @ e shared, result owned
everything : &Program -> Assertions ! diverge @ program shared
assert_contracts : &mut Program -> &Assertions -> () ! mut ? + mut clause + diverge @ program shared, plan shared
assert_in : &mut FnDecl -> &Assertions -> () ! mut ? + mut clause + diverge @ f shared, plan shared
wrap_clause : &mut Clause -> &[Span] -> &Expr -> () ! mut ? + diverge @ clause shared, wrap shared, check shared
entered : &mut Clause -> () ! mut clause @ clause unique
prove_exits : &FnDecl -> (&[Checked], &[Ensured]) -> &[(String, usize)] -> &mut Session -> &mut usize -> Option<&Path> -> &mut Queries -> Vec<Unresolved> ! mut ? + diverge @ f shared, facts shared, pure shared, session shared, fresh shared, cache shared, queries shared
unproved : &FnDecl -> &str -> Span -> Unresolved @ f shared, shown shared, span owned
promised_in : &Clause -> &FnDecl -> &Predicate -> &[String] -> usize -> &mut usize -> Result<Predicate, String> ! fail String + mut ? @ clause shared, f shared, predicate owned, steady shared, arity shared, fresh shared
with_result : &Predicate -> &Expr -> usize -> usize -> &[(String, usize)] -> &[(String, String)] -> &str -> Predicate @ goal owned, exit shared, arity shared, fresh shared, pure shared, typing shared, returned shared
unsigned_floor : &FnDecl -> &Clause -> &[String] -> Vec<Predicate> @ f shared, clause shared, steady shared
promised : &Program -> Vec<&FnDecl> @ program shared
RESULT_BINDER : &str
DIVERGING : &[&str]
UNSIGNED : &[&str]
Assertions.entries field
Assertions.exits field
Assertions.is_empty method
Exits.found field
Exits.wrap field
Exits.check field
hash vh1:aa1b7626b16ca698c4905fd718bad6a0db6f67d1327e00b30e54b47a272c5e09 RESULT_BINDER
hash vh1:07e6e2f7e1754f225af7fb7429d097d76427971e23a59bb0f56934f0c86b71d4 DIVERGING
hash vh1:09de963ad36a4ce22540ea57da48c23b0fd5981735993d51e22714d52340d8e7 Assertions
hash vh1:e393fde5cc357749cb44f495200ef66bab16d1add7fd6cf3e6d835e854693258 Assertions::is_empty
hash vh1:c0a4e11d46079557f1c99d8dfde71d454cbe787729fe66e0339498c546aba67b Exits
hash vh1:6e0a26e4447f94dbb7c10658b7e7f8ac3a0e0d93f31be7bb553fed7421a11695 exits_of
hash vh1:f70fd42eca2fc142d0c4f1577f7d1b80a42fc16055dcfd1daabddd8f9442fe77 exit_site
hash vh1:7bf833e8cfde7b2d22c9cd52a6094dfa3df466ef72cc21c569eb861be009d564 runtime
hash vh1:ede0927202aec6c353bfd9b85b6e2f49061c1b3616b7bbd43148b3347a0b3ddd runtime_with
hash vh1:0f4e1317110eb8ff2b10c62a7993221077badc6f262469af4a7b29836e5aa456 everything
hash vh1:759bc5d273854388b02f94a56cce7fdd0810417f6e500c5aa3c724da073d150d assert_contracts
hash vh1:9a6413c281c50cc794474deaec90bf9310be7796726198a8e781714f3925bd00 prove_exits
hash vh1:17d46112c29b19473f5f6b1f7be16f3775ea7c639e2ac7bf26778b430bbd7a1d UNSIGNED
hash vh1:6ecfe368055d52a38c7297a72a6c4865732a98ad370be04a23d777d23327817d promised

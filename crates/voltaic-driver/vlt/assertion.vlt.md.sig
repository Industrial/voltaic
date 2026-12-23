# voltaic 2 signature sidecar — generated, do not edit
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

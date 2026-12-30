# voltaic interface 1.0 — generated, do not edit
edition 4.0
unchain_fn : &mut FnDecl -> () ! mut block + mut current + diverge @ f shared
unchain_block : &mut Block -> bool -> () ! mut block + mut current + diverge @ block unique, returns_vec shared
replacement : &Stmt -> bool -> Option<Vec<Stmt>> ! none + mut current + diverge @ stmt shared, at_tail shared
wants_vec : &Binding -> bool @ binding shared
chain_of : &Expr -> Option<Chain> ! none + mut current + diverge @ expr shared
leaves : &Expr -> bool @ body shared
bare : &Expr -> &Expr @ expr shared
real : &[Expr] -> &[Expr] @ args shared
method_call : &Expr -> Option<(&str, &Expr, &[Expr])> ! none @ expr shared
looped : Chain -> Span -> Option<&Binding> -> Vec<Stmt> ! diverge @ chain shared, at owned, binding shared
stage_block : &[Stage] -> usize -> Expr -> Span -> Block ! diverge @ stages shared, index shared, current shared, at owned
bound : &Ident -> Expr -> Span -> Expr @ binder shared, value owned, at owned
block : Vec<Stmt> -> Span -> Block @ stmts owned, at owned
stmt : Expr -> Span -> Stmt @ expr owned, at owned
ident : &str -> Span -> Ident @ text shared, at owned
named : &str -> Span -> Expr @ text owned, at owned
path : &str -> Span -> Expr @ text shared, at owned
call : Expr -> Expr -> Span -> Expr @ callee owned, argument shared, at owned
Stage.binder field
Stage.check field
Stage.value field
Chain.source field
Chain.stages field
hash vh1:64cdac5978e2c23fdc5a14d369ad36a6d8fbd878f8511a7330d61c4ea5f2dec5 unchain_fn

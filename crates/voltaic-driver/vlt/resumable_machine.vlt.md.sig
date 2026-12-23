# voltaic 2 signature sidecar — generated, do not edit
row : Expr -> &Stmt -> Stmt @ expr owned, was shared
unpure : &Stmt -> Stmt ! mut b @ stmt shared
unpure_expr : &Expr -> Expr @ e shared
mentioned : &[Stmt] -> Vec<String> @ stmts shared
rust_type : &str -> String @ text shared
element_of : &str -> Option<String> ! none @ text shared
head_of : &str -> Option<(String, Vec<String>)> ! none @ text shared
carriers : &[Oracle] -> Vec<&Oracle> @ oracles shared
resumable_fn : &FnDecl -> &[&'a Oracle] -> Option<&Oracle> ! none @ f shared, found shared
prepare : &mut Program -> Prepared ! mut spans + mut stmt + diverge @ program shared
checkpoint_of : &Expr -> Option<(Expr, Span)> ! none @ e shared
drawn : &mut [Stmt] -> &mut Prepared -> &[Nested] -> &[crate::suspend::Operation] -> () ! mut stmt + diverge @ stmts shared, spans shared, known shared, operations shared
lower : &mut Program -> &Store -> &Outcome -> &[Oracle] -> &Prepared -> Vec<Unresolved> ! mut at + mut f + mut last + mut offset @ program shared, store shared, outcome shared, oracles shared, prepared shared
machine_of : &mut FnDecl -> &Oracle -> &Machine -> Option<Vec<Item>> ! none + mut f @ f unique, oracle shared, machine shared
is_borrow : &str -> bool @ text shared
shape_of : &[DefinitionHash] -> &FnDecl -> u64 @ hashes shared, f shared
data_of : &str -> &[State] -> &str -> &[String] -> Span -> DataDecl @ owner shared, states shared, element shared, derives shared, at owned
rebound : &State -> Block @ state shared
is_do : &Stmt -> bool @ stmt shared
silenced : &mut FnDecl -> () ! mut last @ f shared
held_in : &[Span] -> &Expr -> bool ! diverge @ marks shared, __vlt_a1 shared
unsolved_collection : &str -> String @ name shared

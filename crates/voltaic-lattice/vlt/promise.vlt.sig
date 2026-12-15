# voltaic 2 signature sidecar — generated, do not edit
promise_of : &FnDecl -> Option<Result<Promise, Problem>> ! none + diverge @ f owned
is_checked : &FnDecl -> bool @ f shared
checks_at_run_time : &FnDecl -> bool @ f shared
mention_root : &str -> String @ mention shared
parameter_at : &FnDecl -> &str -> Option<usize> ! none @ f shared, name shared
mutable_at : &FnDecl -> usize -> bool @ f shared, at shared
refused : String -> Span -> Problem @ message owned, span owned
stated_contracts : &Program -> Vec<Stated> ! diverge @ program shared
stated : &FnDecl -> bool -> &Predicate -> &mut Vec<Stated> -> () ! diverge @ f shared, ensures owned, predicate shared, found shared
conjuncts : &Predicate -> Vec<String> ! diverge @ predicate shared
RESULT : &str
Promise.function field
Promise.predicate field
Promise.span field
Promise.checked field
Stated.function field
Stated.ensures field
Stated.predicate field

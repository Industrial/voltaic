# voltaic 2 signature sidecar — generated, do not edit
at_call : Ensured -> &str -> &[Expr] -> Option<Predicate> ! none @ it shared, binder shared, args shared
ensured_of : &FnDecl -> Option<Ensured> ! none + diverge @ f shared
promise_kinds : &FnDecl -> Vec<(String, String)> @ f shared
plain : &Predicate -> bool @ p shared
ensured_in : &Program -> Vec<Ensured> ! diverge @ program shared
ensured_published : &Sidecar -> Vec<Ensured> ! mut known @ sidecar shared
read_linear : &str -> Option<Predicate> ! none + mut at + mut op + mut total @ text shared
comparison_of : &str -> Option<Comparison> ! none @ __vlt_a0 shared
linear_term : &[&str] -> Option<Term> ! none + mut total @ words shared
linear_part : &[&str] -> Option<Term> ! none @ words shared
plain_name : &str -> bool @ word shared
named : &Term -> Option<String> ! none @ term shared
modelled : &Expr -> Option<Term> ! none @ e shared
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
Ensured.function field
Ensured.arity field
Ensured.names field
Ensured.predicate field
Ensured.at_call method

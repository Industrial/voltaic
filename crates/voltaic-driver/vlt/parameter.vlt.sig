# voltaic 2 signature sidecar — generated, do not edit
arity : &str -> Threads -> Option<usize> ! none @ name shared, self shared
refuse : String -> Span -> &str -> Threads -> () @ shown owned, span owned, name shared, self shared
threaded : &Expr -> Threads -> Expr @ e shared, self shared
callee_arity : &Expr -> Threads -> Option<usize> ! none @ callee shared, self shared
finish : Threads -> Vec<Unresolved> @ self shared
thread : &mut Program -> &[Oracle] -> Vec<Unresolved> @ program shared, oracles shared
carrier : &FnDecl -> &[&'a Oracle] -> Option<&Oracle> ! none @ f shared, carriers shared
head_of : &str -> Option<String> ! none @ text shared
lower : &mut FnDecl -> &Oracle -> &Threads -> () ! mut f @ f unique, oracle shared, threads shared
body_of : &mut Clause -> &Threads -> bool -> Option<String> ! none @ clause shared, threads shared, stacked shared
kept : Expr -> &Stmt -> Stmt @ expr owned, was shared
rows_of : &Block -> &Threads -> bool -> Vec<Stmt> @ written shared, threads shared, stacked owned
taken : Expr -> bool -> Expr @ value owned, stacked shared
state_at : Span -> Expr @ at owned
stray : &str -> Span -> Unresolved @ name shared, at owned
stray_site : &mut Expr -> &Threads -> () @ e shared, threads shared
arguments : &str -> Vec<String> @ text shared
mentions : &str -> &str -> bool @ text shared, head shared
STATE : &str
Threads.stateful field
Threads.named field
Threads.called field
Threads.open field
Threads.arity method
Threads.refuse method
Threads.threaded method
Threads.callee_arity method
Threads.finish method

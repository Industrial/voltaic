# voltaic interface 1.0 — generated, do not edit
edition 4.0
finish : Threads -> Vec<Unresolved> @ it owned
arity : Threads -> &str -> Option<usize> ! none @ it shared, name shared
refuse : Threads -> String -> Span -> &str -> () @ it shared, shown owned, span owned, name shared
threaded : Threads -> &Expr -> Expr ! none @ it shared, e shared
callee_arity : Threads -> &Expr -> Option<usize> ! none @ it shared, callee shared
thread : &mut Program -> &[Oracle] -> Vec<Unresolved> ! mut at + mut current + mut depth + mut f + mut rows + diverge @ program shared, oracles shared
carrier : &FnDecl -> &[&'a Oracle] -> Option<&Oracle> ! none @ f shared, carriers shared
head_of : &str -> Option<String> ! none @ text shared
lower : &mut FnDecl -> &Oracle -> &Threads -> () ! mut at + mut current + mut depth + mut f + mut rows + diverge @ f unique, oracle shared, threads shared
body_of : &mut Clause -> &Threads -> bool -> Option<String> ! none + mut rows @ clause shared, threads shared, stacked shared
kept : Expr -> &Stmt -> Stmt @ expr owned, was shared
rows_of : &Block -> &Threads -> bool -> Vec<Stmt> @ written shared, threads shared, stacked owned
taken : Expr -> bool -> Expr @ value owned, stacked shared
state_at : Span -> Expr @ at owned
stray : &str -> Span -> Unresolved @ name shared, at owned
stray_site : &mut Expr -> &Threads -> () @ e shared, threads shared
arguments : &str -> Vec<String> ! mut at + mut current + mut depth + diverge @ text shared
mentions : &str -> &str -> bool @ text shared, head shared
STATE : &str
Threads.stateful field
Threads.named field
Threads.called field
Threads.open field
Threads.finish method
Threads.arity method
Threads.refuse method
Threads.threaded method
Threads.callee_arity method
hash vh1:664e57940f9f66dd9821dd8e7bea633273878e60e1295fcdb7066f768ec16356 STATE
hash vh1:6c241fbc404801509fcd8a836b1eb478b8b11191b358ade7e7f633504e5a3770 Threads
hash vh1:e9e4b92e869d28e730bc89497c9e384a2f478437e4861510a1b7c36e9363c8d0 thread
hash vh1:4c344977945bdedf454f36f46a097412ba6a0e8cf8aa4b5f431b1925cf56e66b stray_site
hash vh1:0bcaf63d1b2ce4fcb723ba0020aaea73688091e58c9df6719fb9571a0f8faef4 arguments
hash vh1:31758c8ef3cf619b4247bc33c51266925685ac56ce8267a8c26c9f7e1b557ad9 mentions

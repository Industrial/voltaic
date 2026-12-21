# voltaic 2 signature sidecar — generated, do not edit
slotted : &str -> &str -> &Expr -> Option<Expr> ! none @ slot shared, name shared, value shared
callee_of : &Expr -> Option<String> ! none @ __vlt_a0 shared
inner_of : &Stmt -> Option<Expr> ! none @ stmt shared
nested_row : Expr -> &[Nested] -> Expr ! mut b @ e shared, known shared
resumables : &Program -> &[&Oracle] -> Vec<Nested> @ program shared, found shared
WRAP : &str
RUNNING : &str
Nested.name field
Nested.owner field
Nested.element field

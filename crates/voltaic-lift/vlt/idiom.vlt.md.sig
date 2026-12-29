# voltaic interface 1.0 — generated, do not edit
edition 4.0
statement_idiom : &str -> &syn::Stmt -> usize -> Option<Vec<String>> ! none + mut i + mut next + diverge @ source shared, stmt shared, indent shared
interpolate : &syn::Macro -> Option<String> ! none + mut i + mut next + diverge @ mac shared
only_expr : &syn::Block -> Option<&syn::Expr> ! none @ block shared
comprehension : &syn::Expr -> Option<String> ! none @ expr shared
binds : &str -> &Forced -> &syn::Signature -> &syn::Block -> usize -> &mut Vec<Hatch> -> Option<Vec<String>> ! none + mut bound @ source shared, forced shared, sig shared, block shared, indent shared, hatches shared
PRELUDE : &str
hash vh1:52f0296a79ba4de7d3687bead59e594ca2dd26cbc7204b73d0fc2ec572ed3c31 PRELUDE
hash vh1:761557b42e0e8afdc4c819dbe97c0c8c2b078cf0ec20164f2ebad7b219c83617 statement_idiom
hash vh1:186d8800b501cbf42ecf46cb3f1894d14a1b87c69707644c050b884ed6fb99c3 binds

# voltaic interface 1.0 — generated, do not edit
edition 4.0
statement_idiom : &str -> &syn::Stmt -> usize -> bool -> Option<Vec<String>> ! none + mut i + mut next + diverge @ source shared, stmt shared, indent shared, idiomatic shared
built : &syn::Local -> bool @ l shared
interpolate : &syn::Macro -> Option<String> ! none + mut i + mut next + diverge @ mac shared
lead_of : &str -> Option<usize> ! none @ name shared
placeholder : &[syn::Expr] -> usize -> &str -> Option<String> ! none @ args shared, next shared, spec shared
only_expr : &syn::Block -> Option<&syn::Expr> ! none @ block shared
comprehension : &syn::Expr -> Option<String> ! none @ expr shared
binds : &str -> &Forced -> &syn::Signature -> &syn::Block -> usize -> &mut Vec<Hatch> -> Option<Vec<String>> ! none + mut bound @ source shared, forced shared, sig shared, block shared, indent shared, hatches shared
draw : &str -> &Forced -> &syn::Stmt -> bool -> &str -> usize -> &mut Vec<Hatch> -> Option<(Vec<String>, usize)> ! none @ source shared, forced shared, stmt shared, last shared, pad shared, indent shared, hatches shared
PRELUDE : &str
hash vh1:421a377d247b27666cb4b6db3806682df47adcf55e59d86d6888ef68532afccd PRELUDE
hash vh1:5ae225e4e42756da5f7572d7610c2b87495f9c75f22cf3af9ae8e31ca30c0c2a statement_idiom
hash vh1:0a30f249b78b612f2b0e3b6d976f685b86117c87513f0c6d43d766992ce1e50a binds

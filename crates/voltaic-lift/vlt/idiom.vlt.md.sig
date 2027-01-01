# voltaic interface 1.0 — generated, do not edit
edition 4.0
statement_idiom : &str -> &syn::Stmt -> usize -> bool -> Option<Vec<String>> ! none + mut i + mut next + diverge @ source shared, stmt shared, indent shared, idiomatic shared
built : &syn::Local -> bool @ l shared
interpolate : &syn::Macro -> Option<String> ! none + mut i + mut next + diverge @ mac shared
only_expr : &syn::Block -> Option<&syn::Expr> ! none @ block shared
comprehension : &syn::Expr -> Option<String> ! none @ expr shared
binds : &str -> &Forced -> &syn::Signature -> &syn::Block -> usize -> &mut Vec<Hatch> -> Option<Vec<String>> ! none + mut bound @ source shared, forced shared, sig shared, block shared, indent shared, hatches shared
PRELUDE : &str
hash vh1:421a377d247b27666cb4b6db3806682df47adcf55e59d86d6888ef68532afccd PRELUDE
hash vh1:ec0bf3f452b98ba6511773420a634b47dd4ea1a009a3da99075ff3935f8e2294 statement_idiom
hash vh1:4626d90180ceb476bf8123ff880c755cd37e41ec51314cedaa44f705ce8c8fa8 binds

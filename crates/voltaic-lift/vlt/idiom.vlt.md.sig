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
hash vh1:2c9867d618de6c1ef222f88b6fa36bdefbce9c841af86784b6efd9038484c95d statement_idiom
hash vh1:a1b87e1c80f04d038d14f04cec40487ed2bff0d215e452777142b4d77b5f8237 binds

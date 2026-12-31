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
hash vh1:1f6453c7f468d102d7364f7dbc1dc571f1d325d54e2c525f4161d12d8a792f32 statement_idiom
hash vh1:164ecfda2d7eb1534681bc0d02b3e9d0767e2fce52d199966e4d2bf4b5228e5d binds

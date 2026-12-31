# voltaic interface 1.0 — generated, do not edit
edition 4.0
statement_idiom : &str -> &syn::Stmt -> usize -> Option<Vec<String>> ! none + mut i + mut next + diverge @ source shared, stmt shared, indent shared
interpolate : &syn::Macro -> Option<String> ! none + mut i + mut next + diverge @ mac shared
only_expr : &syn::Block -> Option<&syn::Expr> ! none @ block shared
comprehension : &syn::Expr -> Option<String> ! none @ expr shared
binds : &str -> &Forced -> &syn::Signature -> &syn::Block -> usize -> &mut Vec<Hatch> -> Option<Vec<String>> ! none + mut bound @ source shared, forced shared, sig shared, block shared, indent shared, hatches shared
PRELUDE : &str
hash vh1:2db620894e72b210f756bf09311b39c96fdb602ce03533ad3034c1bbf4a1ed25 PRELUDE
hash vh1:b8acd8839d22ba591b11c223ba4d6ffe17b38c8c662f9c99aea92541d32b5b5b statement_idiom
hash vh1:3f8db804fa9995b8c579c36d41b228142c00a73c041153179cd6d1f5dd7c6ff3 binds

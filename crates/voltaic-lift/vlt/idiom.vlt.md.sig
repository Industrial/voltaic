# voltaic interface 1.0 — generated, do not edit
edition 4.0
statement_idiom : &str -> &syn::Stmt -> usize -> Option<Vec<String>> ! none + mut i + mut next + diverge @ source shared, stmt shared, indent shared
interpolate : &syn::Macro -> Option<String> ! none + mut i + mut next + diverge @ mac shared
only_expr : &syn::Block -> Option<&syn::Expr> ! none @ block shared
comprehension : &syn::Expr -> Option<String> ! none @ expr shared
binds : &str -> &Forced -> &syn::Signature -> &syn::Block -> usize -> &mut Vec<Hatch> -> Option<Vec<String>> ! none + mut bound @ source shared, forced shared, sig shared, block shared, indent shared, hatches shared
PRELUDE : &str
hash vh1:2db620894e72b210f756bf09311b39c96fdb602ce03533ad3034c1bbf4a1ed25 PRELUDE
hash vh1:0c12b4d425e8c6269376e53220a0fb9135dd7d431d7606d2203b2019ddb8dd90 statement_idiom
hash vh1:ea1a225c6c506922fc061c76ded61b82775724da594382f41d893d36ab125ca4 binds

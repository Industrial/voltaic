# voltaic interface 1.0 — generated, do not edit
edition 4.0
statement_idiom : &str -> &syn::Stmt -> usize -> Option<Vec<String>> ! none + mut i + mut next + diverge @ source shared, stmt shared, indent shared
interpolate : &syn::Macro -> Option<String> ! none + mut i + mut next + diverge @ mac shared
only_expr : &syn::Block -> Option<&syn::Expr> ! none @ block shared
comprehension : &syn::Expr -> Option<String> ! none @ expr shared
binds : &str -> &Forced -> &syn::Signature -> &syn::Block -> usize -> &mut Vec<Hatch> -> Option<Vec<String>> ! none + mut bound @ source shared, forced shared, sig shared, block shared, indent shared, hatches shared
PRELUDE : &str
hash vh1:2db620894e72b210f756bf09311b39c96fdb602ce03533ad3034c1bbf4a1ed25 PRELUDE
hash vh1:07c3145a24f113ce60e93a9790654b15702fa4354b14ca08a9ffaa0771cad445 statement_idiom
hash vh1:dd0555e67b81c32c274bb5df35f18a7c874dd909cef94b5f614c5a44cbb6192f binds

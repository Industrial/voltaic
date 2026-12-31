# voltaic interface 1.0 — generated, do not edit
edition 4.0
statement_idiom : &str -> &syn::Stmt -> usize -> Option<Vec<String>> ! none + mut i + mut next + diverge @ source shared, stmt shared, indent shared
interpolate : &syn::Macro -> Option<String> ! none + mut i + mut next + diverge @ mac shared
only_expr : &syn::Block -> Option<&syn::Expr> ! none @ block shared
comprehension : &syn::Expr -> Option<String> ! none @ expr shared
binds : &str -> &Forced -> &syn::Signature -> &syn::Block -> usize -> &mut Vec<Hatch> -> Option<Vec<String>> ! none + mut bound @ source shared, forced shared, sig shared, block shared, indent shared, hatches shared
PRELUDE : &str
hash vh1:2db620894e72b210f756bf09311b39c96fdb602ce03533ad3034c1bbf4a1ed25 PRELUDE
hash vh1:61cd47a6852331e91f71e5d38296dedb613188e474572b5a1969f6f444fc530e statement_idiom
hash vh1:253bd4f4fb2e3c5d75e4c5035eae071edfff96a76e69a29d0c7311d8abed47bf binds

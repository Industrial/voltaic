# voltaic interface 1.0 — generated, do not edit
edition 4.0
lift_block : &str -> &Forced -> &syn::Block -> usize -> bool -> &mut Vec<Hatch> -> Vec<String> ! fail String + mut check + mut current + mut from + diverge @ source shared, forced shared, block shared, indent shared, unit shared, hatches shared
ends_in_value : &syn::Block -> bool @ block shared
block_like : &syn::Expr -> bool @ __vlt_a0 shared
statement : &str -> &Forced -> &syn::Stmt -> usize -> &mut Vec<Hatch> -> Result<Vec<String>, String> ! fail String + mut check + mut current + mut from + diverge @ source owned, forced owned, stmt shared, indent owned, hatches owned
compound : &syn::BinOp -> bool @ op shared
else_block : &syn::Expr -> Option<&syn::Block> ! none @ expr shared
control : &str -> &Forced -> &syn::Expr -> usize -> &mut Vec<Hatch> -> Result<Vec<String>, String> ! fail String + mut check + mut current + mut from + diverge @ source owned, forced owned, expr shared, indent owned, hatches owned
ladder : &str -> &Forced -> &syn::ExprIf -> usize -> &mut Vec<Hatch> -> Result<Vec<String>, String> ! fail String + mut check + mut current + mut from + diverge @ source shared, forced shared, first shared, indent shared, hatches shared
row : &str -> &str -> Vec<String> -> Vec<String> @ pad shared, check shared, body shared
arms : &str -> &Forced -> &syn::ExprMatch -> usize -> &mut Vec<Hatch> -> Result<Vec<String>, String> ! fail String + mut check + mut current + mut from + diverge @ source shared, forced shared, m shared, indent shared, hatches shared
split_guard : &syn::Pat -> (&syn::Pat, Option<&syn::Expr>) @ pat owned
hash vh1:110f3f0b8bd9c24b1749284009c79b4008b6e544ce259073ef9b516faa692293 lift_block
hash vh1:033cec1e15de2002163b77753ef30d07e2960c6095c1c8d2070673f2df15f850 block_like
hash vh1:c6592c7b03f4781b42fa8e1feeef9bea7040f36f4afbc24dfc9d9b77fa6e2a20 statement
hash vh1:d407f2c63ce0c4e0e4d04e31397c28d2a9a41b3ad84d5e2e54f1beb8e1afcf26 control

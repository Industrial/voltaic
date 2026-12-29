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
hash vh1:d4c06ace84545695a3f3c2bc9b48d4b4651897216d98feb6821b6fbf2947740b lift_block
hash vh1:033cec1e15de2002163b77753ef30d07e2960c6095c1c8d2070673f2df15f850 block_like
hash vh1:adc2858dc1fc1ba953bd909be22874ceb90add3e74ef0f50cf21653534b86833 statement
hash vh1:2b6ea27ccd727a592ab7141b5d120af81a242241edc009ad30ca532f453e3540 control

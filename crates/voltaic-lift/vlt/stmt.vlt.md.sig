# voltaic interface 1.0 — generated, do not edit
edition 4.0
lift_block : &str -> &Forced -> &syn::Block -> usize -> bool -> &mut Vec<Hatch> -> Vec<String> ! fail String + mut check + mut from + diverge @ source shared, forced shared, block shared, indent shared, unit shared, hatches shared
ends_in_value : &syn::Block -> bool @ block shared
block_like : &syn::Expr -> bool @ __vlt_a0 shared
statement : &str -> &Forced -> &syn::Stmt -> usize -> &mut Vec<Hatch> -> Result<Vec<String>, String> ! fail String + mut check + mut from + diverge @ source owned, forced owned, stmt shared, indent owned, hatches owned
compound : &syn::BinOp -> bool @ op shared
else_block : &syn::Expr -> Option<&syn::Block> ! none @ expr shared
control : &str -> &Forced -> &syn::Expr -> usize -> &mut Vec<Hatch> -> Result<Vec<String>, String> ! fail String + mut check + mut from + diverge @ source owned, forced owned, expr shared, indent owned, hatches owned
ladder : &str -> &Forced -> &syn::ExprIf -> usize -> &mut Vec<Hatch> -> Result<Vec<String>, String> ! fail String + mut check + mut from + diverge @ source shared, forced shared, first shared, indent shared, hatches shared
rungs : &str -> &Forced -> &syn::ExprIf -> &str -> usize -> &mut Vec<Hatch> -> &mut Vec<String> -> Result<(), String> ! fail String + mut check + mut from + diverge @ source owned, forced owned, current shared, pad owned, indent owned, hatches owned, out owned
row : &str -> &str -> Vec<String> -> Vec<String> @ pad shared, check shared, body shared
inline : &str -> bool @ line shared
arms : &str -> &Forced -> &syn::ExprMatch -> usize -> &mut Vec<Hatch> -> Result<Vec<String>, String> ! fail String + mut check + mut from + diverge @ source shared, forced shared, m shared, indent shared, hatches shared
arm_rows : &str -> &Forced -> &syn::Arm -> &str -> &str -> usize -> &mut Vec<Hatch> -> Result<Vec<String>, String> ! fail String + mut check + mut from + diverge @ source shared, forced shared, arm shared, subject shared, pad owned, indent shared, hatches shared
split_guard : &syn::Pat -> (&syn::Pat, Option<&syn::Expr>) @ pat owned
hash vh1:accf040dd248462762a789269726fcfde3fe12fad777ad4b68b38cef5d569353 lift_block
hash vh1:033cec1e15de2002163b77753ef30d07e2960c6095c1c8d2070673f2df15f850 block_like
hash vh1:f29fa85058aa5f7c8671c344afed3fc13d2591545438771e041335641e73bb71 statement
hash vh1:444ca0b3ab902663cacc6208e3c00065a4b458f699c18754d2b60db9a0cc8a7a control

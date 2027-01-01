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
hash vh1:473bfa65000670885ea1af61a1a5dac668316cb5952cb094b680ab0430523523 lift_block
hash vh1:033cec1e15de2002163b77753ef30d07e2960c6095c1c8d2070673f2df15f850 block_like
hash vh1:1825571f64471d05cc9b5c8dac2ba7a4e77012661175fede17ebbe786e6d68e6 statement
hash vh1:c8a2ef1f0c882541ce690cb78bdbade1d813a9117a68e0e4d027c2fc6d964427 control

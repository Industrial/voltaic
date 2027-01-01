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
hash vh1:a908255112d83270e25b4e784205db1ca49a4b8d0d3631a8b03187bb0a024c03 lift_block
hash vh1:033cec1e15de2002163b77753ef30d07e2960c6095c1c8d2070673f2df15f850 block_like
hash vh1:f8832c2f710a7c75ce9c280f13d268c7ffb83276f0e152b2da0fdfbb97623a7c statement
hash vh1:6a3e4fef310b66bd35ac270ac175ca94acecdabb39d414a2e9ef490e049bd2c0 control

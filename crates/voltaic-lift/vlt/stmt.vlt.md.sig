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
inline : &str -> bool @ line shared
arms : &str -> &Forced -> &syn::ExprMatch -> usize -> &mut Vec<Hatch> -> Result<Vec<String>, String> ! fail String + mut check + mut current + mut from + diverge @ source shared, forced shared, m shared, indent shared, hatches shared
split_guard : &syn::Pat -> (&syn::Pat, Option<&syn::Expr>) @ pat owned
hash vh1:bedcd365a28bc5bccd6c1e2d0b4d2dac6f4f657ca670ed96b7e15a6c0df3c458 lift_block
hash vh1:033cec1e15de2002163b77753ef30d07e2960c6095c1c8d2070673f2df15f850 block_like
hash vh1:bc0b3c4d9c28dbaac96baca4b416236fbe342462c4d2fa685895c1979ada2e71 statement
hash vh1:c933890d0442c3c3934a03d78fdd583776545f6c41d9365ee9132880543e28f9 control

# voltaic interface 1.0 — generated, do not edit
edition 4.0
lift_expr : &syn::Expr -> Result<String, String> ! fail String + diverge @ expr shared
value_path : &syn::Path -> Result<String, String> ! fail String @ path owned
lift_lit : &syn::Lit -> Result<String, String> ! fail String @ lit shared
exprs : Vec<&syn::Expr> -> Result<Vec<String>, String> ! fail String + diverge @ items shared
arguments : Vec<&syn::Expr> -> Result<String, String> ! fail String + diverge @ items shared
argument : &syn::Expr -> Result<String, String> ! fail String + diverge @ expr shared
is_atomic : &syn::Expr -> bool @ expr shared
receiver : &syn::Expr -> Result<String, String> ! fail String + diverge @ expr shared
callee : &syn::Expr -> Result<String, String> ! fail String + diverge @ expr shared
record : &syn::ExprStruct -> Result<String, String> ! fail String + diverge @ s shared
closure : &syn::ExprClosure -> Result<String, String> ! fail String + diverge @ c shared
lift_macro : &syn::Macro -> Result<String, String> ! fail String @ mac shared
hash vh1:52e7f7e3a781e6e24fd5d2e355ca9c1c212b15fedb5739aaf9f4df797fe984a9 lift_expr
hash vh1:056d363510609b8336ffb884ff0fb8dfd68b1d0592af2c670ac5657a476f0c98 value_path
hash vh1:78ac3b63ed2122d23629914957595c1dd2ab4fbf5eb9157f8a27a62b03202fab lift_lit
hash vh1:d15acea9d986476bbc147e360a2fb6457bae4c505221c6cb7388c3d216f62ba4 argument
hash vh1:e3082c3d124841db893ce12d83eb68e48e55e93cdc462edb59caf0facbc424c5 is_atomic
hash vh1:35721d0e01498d9fbbc873b1ffdb442bb111a7728ddd1f678dd96c3ae3ea5cf1 lift_macro

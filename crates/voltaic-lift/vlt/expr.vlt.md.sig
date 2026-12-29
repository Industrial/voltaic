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
hash vh1:259a6bca60314cd4acaab27743e81e3e741e55ec3e8333feeb37e4b6f3d8acc0 lift_expr
hash vh1:0d8c6afdb80e9ec1228a312526438f31afa90907d21876ba6910f6b311cb717d value_path
hash vh1:f4a3053fae529f7ff842a7a29d0bafec883aeb21ab96d9f558c58d67b5acf5ab lift_lit
hash vh1:d0ff1b484565a193a3b56bab404f0d1a480a2b2971321576494249c8cb3f6752 argument
hash vh1:e3082c3d124841db893ce12d83eb68e48e55e93cdc462edb59caf0facbc424c5 is_atomic
hash vh1:5a8d009244a4c711f9d4f8f38143f101bced26ed4be399b380ffc68d87d0f80f lift_macro

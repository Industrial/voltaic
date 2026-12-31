# voltaic interface 1.0 — generated, do not edit
edition 4.0
lift_expr : &syn::Expr -> Result<String, String> ! fail String + diverge @ expr shared
value_path : &syn::Path -> Result<String, String> ! fail String @ path owned
lift_lit : &syn::Lit -> Result<String, String> ! fail String @ lit shared
exprs : Vec<&syn::Expr> -> Result<Vec<String>, String> ! fail String + diverge @ items shared
arguments : Vec<&syn::Expr> -> bool -> Result<String, String> ! fail String + diverge @ items shared, made shared
unit : &syn::Expr -> bool @ __vlt_a0 shared
bare : &syn::Expr -> bool @ __vlt_a0 shared
constructor : &syn::Expr -> bool @ __vlt_a0 shared
word : String -> String @ op owned
argument : &syn::Expr -> Result<String, String> ! fail String + diverge @ expr shared
is_atomic : &syn::Expr -> bool @ expr shared
receiver : &syn::Expr -> Result<String, String> ! fail String + diverge @ expr shared
callee : &syn::Expr -> Result<String, String> ! fail String + diverge @ expr shared
record : &syn::ExprStruct -> Result<String, String> ! fail String + diverge @ s shared
closure : &syn::ExprClosure -> Result<String, String> ! fail String + diverge @ c shared
lift_macro : &syn::Macro -> Result<String, String> ! fail String @ mac shared
hash vh1:aae3720545e6cf3a871f00fdfbf05705744230792d9c0ac075c821cc7b91c0c2 lift_expr
hash vh1:7e37a29f84d783adad5593aad388a9e07b8bfe4df8f6ca11fcd5c33383f9b960 value_path
hash vh1:78ac3b63ed2122d23629914957595c1dd2ab4fbf5eb9157f8a27a62b03202fab lift_lit
hash vh1:bdb24ea9232d30c7c4f6599b90408893810ea158cba27fddcdab185eb7ae38f7 argument
hash vh1:e3082c3d124841db893ce12d83eb68e48e55e93cdc462edb59caf0facbc424c5 is_atomic
hash vh1:35721d0e01498d9fbbc873b1ffdb442bb111a7728ddd1f678dd96c3ae3ea5cf1 lift_macro

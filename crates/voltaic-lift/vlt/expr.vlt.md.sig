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
hash vh1:5b31bc447b201932472a914067214dff65f17a2f18aeaba333c526b393b9cbf3 lift_expr
hash vh1:65f6ec71e81597663b3fcc727be86d7137aa21132a1f61f98dee19b193315ac4 value_path
hash vh1:78ac3b63ed2122d23629914957595c1dd2ab4fbf5eb9157f8a27a62b03202fab lift_lit
hash vh1:fc66e8a4828a2b20e217690e8820cf5ddef1246ca395b053c048d4a744a0f927 argument
hash vh1:e3082c3d124841db893ce12d83eb68e48e55e93cdc462edb59caf0facbc424c5 is_atomic
hash vh1:35721d0e01498d9fbbc873b1ffdb442bb111a7728ddd1f678dd96c3ae3ea5cf1 lift_macro

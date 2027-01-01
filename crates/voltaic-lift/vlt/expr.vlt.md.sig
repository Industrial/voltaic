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
hash vh1:b3b65c6ce3cebdadef49f3e6de8e3154d9df7a9bb7fea0db19bfa54d4a1179aa lift_expr
hash vh1:480c8b0f4473d710180c37d0ffe77bd61a76c09363ba7d19d75e5cdbc24a86b8 value_path
hash vh1:78ac3b63ed2122d23629914957595c1dd2ab4fbf5eb9157f8a27a62b03202fab lift_lit
hash vh1:0af64c16f59a7e11ab8f760e2db7270e612c5ca8281794d3bc100bfe53d555f6 argument
hash vh1:e3082c3d124841db893ce12d83eb68e48e55e93cdc462edb59caf0facbc424c5 is_atomic
hash vh1:35721d0e01498d9fbbc873b1ffdb442bb111a7728ddd1f678dd96c3ae3ea5cf1 lift_macro

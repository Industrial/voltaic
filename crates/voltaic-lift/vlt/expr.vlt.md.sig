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
hash vh1:90a387d363b0da42e99448c36af30ee4e15e81ec6e18ae39f22cf569a07ce519 lift_expr
hash vh1:9ca82e96a5d37ca0818b59bc78ad62aa12f3a3550519aba2fd9678f7ec6d0c99 value_path
hash vh1:78ac3b63ed2122d23629914957595c1dd2ab4fbf5eb9157f8a27a62b03202fab lift_lit
hash vh1:c9fe9b14e3aaac2180a591ce667ae3b0ecbaf0e1de5c7426ec1844c67ccce9a3 argument
hash vh1:e3082c3d124841db893ce12d83eb68e48e55e93cdc462edb59caf0facbc424c5 is_atomic
hash vh1:35721d0e01498d9fbbc873b1ffdb442bb111a7728ddd1f678dd96c3ae3ea5cf1 lift_macro

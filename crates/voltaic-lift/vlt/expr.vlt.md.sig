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
record_field : &syn::FieldValue -> Result<String, String> ! fail String + diverge @ field shared
closure : &syn::ExprClosure -> Result<String, String> ! fail String + diverge @ c shared
closure_param : &syn::Pat -> Result<String, String> ! fail String @ one shared
lift_macro : &syn::Macro -> Result<String, String> ! fail String @ mac shared
hash vh1:3464371d1a7bce3abe2dd08be98ee9f7aeefe4fc24c6fab2ef04a9cff365d027 lift_expr
hash vh1:a58356654cc1f4e7ab661aaa9ebce0d911da419fc6eac94a888847acbd7d1aa7 value_path
hash vh1:78ac3b63ed2122d23629914957595c1dd2ab4fbf5eb9157f8a27a62b03202fab lift_lit
hash vh1:bd5690229134c9aaa4889238579d87f16b94b87d39c58599a27b94f71fedc6ae argument
hash vh1:e3082c3d124841db893ce12d83eb68e48e55e93cdc462edb59caf0facbc424c5 is_atomic
hash vh1:35721d0e01498d9fbbc873b1ffdb442bb111a7728ddd1f678dd96c3ae3ea5cf1 lift_macro

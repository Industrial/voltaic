# voltaic 2 signature sidecar — generated, do not edit
is_text_macro : &str -> bool @ name shared
text_macro_type : &str -> Ty @ name shared
macro_type : &str -> &[Expr] -> &mut Store -> &Scope -> Ty @ name owned, args shared, store owned, env owned

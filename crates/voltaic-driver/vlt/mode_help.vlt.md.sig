# voltaic interface 1.0 — generated, do not edit
edition 4.0
mode_help : &Program -> voltaic_diag::Diagnostic -> voltaic_diag::Diagnostic ! mut shown @ program shared, found owned
quoted : &str -> Option<String> ! none @ message shared
argument_at : &[Expr] -> Span -> Option<(String, String)> ! none @ calls shared, at shared
signed_here : &Program -> &str -> bool @ program shared, name shared
signs : &Item -> &str -> bool @ __vlt_a0 shared, name shared
moved_by : &[Expr] -> &str -> usize -> Option<String> ! none @ calls shared, name shared, before shared
keeper_at : &[Expr] -> Span -> Option<String> ! none @ calls shared, at shared
names : &Expr -> &str -> bool @ __vlt_a0 shared, name shared
receiver_at : &[Expr] -> &str -> Span -> Option<String> ! none @ calls shared, name shared, at shared
hash vh1:1d727620115888f368df4516d5c2ddd4a32304cbef4c6c52cab28995c78433f3 mode_help

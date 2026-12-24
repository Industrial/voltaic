# voltaic 2 signature sidecar — generated, do not edit
mode_help : &Program -> voltaic_diag::Diagnostic -> voltaic_diag::Diagnostic ! mut shown @ program shared, found owned
quoted : &str -> Option<String> ! none @ message shared
argument_at : &[Expr] -> Span -> Option<(String, String)> ! none @ calls shared, at shared
signed_here : &Program -> &str -> bool @ program shared, name shared
signs : &Item -> &str -> bool @ __vlt_a0 shared, name shared
moved_by : &[Expr] -> &str -> usize -> Option<String> ! none @ calls shared, name shared, before shared
keeper_at : &[Expr] -> Span -> Option<String> ! none @ calls shared, at shared
names : &Expr -> &str -> bool @ __vlt_a0 shared, name shared
receiver_at : &[Expr] -> &str -> Span -> Option<String> ! none @ calls shared, name shared, at shared

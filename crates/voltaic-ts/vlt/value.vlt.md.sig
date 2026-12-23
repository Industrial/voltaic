# voltaic 2 signature sidecar — generated, do not edit
literal : &Expr -> Result<String, String> ! fail String + mut body + diverge @ expr shared
every : &[Expr] -> Result<Vec<String>, String> ! fail String + mut body + diverge @ items shared
number : &str -> Result<String, String> ! fail String + mut body @ text shared
string : &str -> Result<String, String> ! fail String + diverge @ text shared
quoted : &str -> String @ text shared

# voltaic interface 1.0 — generated, do not edit
edition 4.0
literal : &Expr -> Result<String, String> ! fail String + mut body + diverge @ expr shared
every : &[Expr] -> Result<Vec<String>, String> ! fail String + mut body + diverge @ items shared
number : &str -> Result<String, String> ! fail String + mut body @ text shared
string : &str -> Result<String, String> ! fail String + diverge @ text shared
quoted : &str -> String @ text shared
hash vh1:7684f6bf4cfef4a12e1dc2b0a467bb42c9490494e43355a706b7ca3799456269 literal

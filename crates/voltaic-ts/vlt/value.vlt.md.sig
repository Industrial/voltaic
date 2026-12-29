# voltaic interface 1.0 — generated, do not edit
edition 4.0
literal : &Expr -> Result<String, String> ! fail String + mut body + diverge @ expr shared
every : &[Expr] -> Result<Vec<String>, String> ! fail String + mut body + diverge @ items shared
number : &str -> Result<String, String> ! fail String + mut body @ text shared
string : &str -> Result<String, String> ! fail String + diverge @ text shared
quoted : &str -> String @ text shared
hash vh1:8c20f913dd0b65ae2e35687b2556be9250218ee7102f88604da88e59593bb03c literal

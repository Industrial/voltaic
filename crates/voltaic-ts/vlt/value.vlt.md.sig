# voltaic interface 1.0 — generated, do not edit
edition 4.0
literal : &Expr -> Result<String, String> ! fail String + mut body + diverge @ expr shared
every : &[Expr] -> Result<Vec<String>, String> ! fail String + mut body + diverge @ items shared
number : &str -> Result<String, String> ! fail String + mut body @ text shared
string : &str -> Result<String, String> ! fail String + diverge @ text shared
quoted : &str -> String @ text shared
hash vh1:e3aa2a76188974eb4af60cc9a774b8968073dffa2c467ed6f3556151d600cc37 literal

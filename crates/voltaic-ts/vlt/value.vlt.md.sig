# voltaic interface 1.0 — generated, do not edit
edition 4.0
literal : &Expr -> Result<String, String> ! fail String + mut body + diverge @ expr shared
every : &[Expr] -> Result<Vec<String>, String> ! fail String + mut body + diverge @ items shared
number : &str -> Result<String, String> ! fail String + mut body @ text shared
string : &str -> Result<String, String> ! fail String + diverge @ text shared
quoted : &str -> String @ text shared
hash vh1:c54d2346bd5f491176974d577ff41a5e88aa2d89e783d7c7f579e49aaa5e7941 literal

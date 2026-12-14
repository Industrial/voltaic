# voltaic 2 signature sidecar — generated, do not edit
pattern_text : &Pattern -> &Scope -> bool -> Result<String, String> ! fail String + diverge @ pattern shared, scope shared, top shared
binder : &str -> &Scope -> Result<String, String> ! fail String @ name owned, scope shared
literal : &str -> Result<String, String> ! fail String @ text shared
applied_pattern : &str -> &[Pattern] -> &Scope -> Result<String, String> ! fail String + diverge @ path shared, args shared, scope shared
each : &[Pattern] -> &Scope -> Result<Vec<String>, String> ! fail String + diverge @ items shared, scope shared

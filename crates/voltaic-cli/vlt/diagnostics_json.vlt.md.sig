# voltaic 2 signature sidecar — generated, do not edit
put : &mut Map<String, Value> -> &str -> Value -> () @ map shared, key shared, value shared
diagnostic_json : &voltaic_diag::Diagnostic -> Value @ found shared
wire_json : &voltaic_diag::Wire -> Value @ found shared
document : &[voltaic_diag::Diagnostic] -> Value @ found shared
document_with : &[voltaic_diag::Diagnostic] -> &str -> Vec<String> -> Value @ found shared, key shared, extra shared
answer : Vec<Value> -> Vec<(&str, Value)> -> Value @ found shared, extra shared
located : String -> &str -> String -> &str -> usize -> usize -> Value @ code owned, severity shared, message owned, path shared, line owned, column owned
skipped : &str -> &str -> &str -> Value @ kind shared, name shared, reason shared
output : &Option<PathBuf> -> &str -> (&'static str, Value) @ out shared, text shared
show : &Value -> () ! io @ value shared
refuse : &[voltaic_diag::Diagnostic] -> bool -> bool -> String ! io @ found owned, plain owned, json shared
warn : &[voltaic_diag::Diagnostic] -> bool -> bool -> () ! io @ found shared, plain shared, json shared
SCHEMA : u64

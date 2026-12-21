# voltaic 2 signature sidecar — generated, do not edit
put : &mut Map<String, Value> -> &str -> Value -> () @ map shared, key shared, value owned
diagnostic_json : &voltaic_diag::Diagnostic -> Value @ found shared
document : &[voltaic_diag::Diagnostic] -> Value @ found shared
document_with : &[voltaic_diag::Diagnostic] -> &str -> Vec<String> -> Value @ found shared, key shared, extra shared
show : &Value -> () ! io @ value shared
refuse : &[voltaic_diag::Diagnostic] -> bool -> bool -> String ! io @ found owned, plain owned, json shared
warn : &[voltaic_diag::Diagnostic] -> bool -> bool -> () ! io @ found shared, plain shared, json shared
SCHEMA : u64

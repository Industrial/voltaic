# voltaic interface 1.0 — generated, do not edit
edition 4.0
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
hash vh1:6e28bc84fcb5edb216a8f07ad29f69a2bc381eb555ec74b6114dad9ffbd32e8a SCHEMA
hash vh1:e7199b4cb5545ffaf42c49832389c267e3d62b968a29cd4cbe1c20320f2f8f53 put
hash vh1:ba052e3231fb83b8b6fc7898d7e7ced7eb660889eb4d386691235118eb2093e9 diagnostic_json
hash vh1:267c6b2ce41485e736894fb399603bf1a6307153edaed84c4aabdb48d8393e45 wire_json
hash vh1:38f563a512a197d96dfd4c391cf4459ac8a3c0e85ad74d96ff08d93a4856925b document
hash vh1:bb1e0c6051015edf6f17cd16e850284ef9c28f14668bdd1017673cff4d38d818 document_with
hash vh1:77e8376334d6bc85e3e1de496470b9608f686780eee256925fd935aeeb260a34 answer
hash vh1:3b13343fe1f6ebe872b2580e7b640d2822dda1cc3251fe34242ffef343d5debd located
hash vh1:2edab91957a498e50ebe762061562f0beb18aa2ae7c3c71265ae6e681699483f skipped
hash vh1:60ecfa924bbea203e733c416434cda5920506a712ee68c620c9bbdd9baf4a2ac output
hash vh1:007ee3506a198e2ae17a59f2625fa17016ba21d8c69f6430bfe394425eacc3c3 show
hash vh1:af969cb9570eae06c96a5d045a1a6237af75fac7dbf2279bbb3773ed9c391f22 refuse
hash vh1:5a92824c9b8fff7599f03842428d476034036ab4e5f7b60bfbef946c6f2bd848 warn

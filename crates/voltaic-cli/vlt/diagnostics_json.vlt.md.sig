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
hash vh1:00a38d5a923c81e37981184f9b1b0ea16ee4f47b264af91567602a01c0480bfe SCHEMA
hash vh1:e7199b4cb5545ffaf42c49832389c267e3d62b968a29cd4cbe1c20320f2f8f53 put
hash vh1:005de601f3da241197980574aae64ada210acd0ec34dacd87de072b628872693 diagnostic_json
hash vh1:7590a1dd3009581e57f426b919a6fec8019c0c4ba5940907e61f63511bacaed9 wire_json
hash vh1:bb0ef06bc5de1e001aebef2f06640d5205d66277d7078cfa4c85436d408b8b87 document
hash vh1:90c3fc06a21dc8822c15872e35b63ad449e3fa3177c7e59778aa652bb86d4e33 document_with
hash vh1:0db7cb778edbae36f50d54e1ccddb3b7507d61063aa3545a3d101f5abbc4d957 answer
hash vh1:28f301feaba5d61e5096e1d357f89ea71672387c229209fc19235511e5993970 located
hash vh1:237a24ae7d66a14eed3175c3c0f35e65069e335e8f48720de818a9ae4ea150c3 skipped
hash vh1:b2990c1f4b0a7b5a11b25f05425e1d550896b0b4cd981be4fcfec57cf7f67ef2 output
hash vh1:51bb7ac28d1b3ec8e41256c880baf4cfecec865c5334416166f0b4ac9178b911 show
hash vh1:28bbb23fed9cb8907ac19d108b7eb3f1e22cfdb17dbadb3028100d9209dea29e refuse
hash vh1:e80e3d5ee2479cb960763c558e9ea8ddbdffc6055687fcfaa78166de003c68ed warn

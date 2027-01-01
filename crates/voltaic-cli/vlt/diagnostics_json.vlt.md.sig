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
hash vh1:e0a33d998dcc11b94bdc90b371d7a1bc047f00f1923b2b2ef537622e679073ad SCHEMA
hash vh1:e7199b4cb5545ffaf42c49832389c267e3d62b968a29cd4cbe1c20320f2f8f53 put
hash vh1:005de601f3da241197980574aae64ada210acd0ec34dacd87de072b628872693 diagnostic_json
hash vh1:7590a1dd3009581e57f426b919a6fec8019c0c4ba5940907e61f63511bacaed9 wire_json
hash vh1:329d6429dbcc5201ddc2b0530a8c09b16655304405d18c155a152f13163e1ea6 document
hash vh1:df56ebad5900b7ec5dbdf240decdbbf903e67e2cac67672b14c06ed199797be3 document_with
hash vh1:6e19698b804d47bfa8b4f66cf58ba4c80439fe204fade3de66f57d95f0921fa0 answer
hash vh1:28f301feaba5d61e5096e1d357f89ea71672387c229209fc19235511e5993970 located
hash vh1:237a24ae7d66a14eed3175c3c0f35e65069e335e8f48720de818a9ae4ea150c3 skipped
hash vh1:b2990c1f4b0a7b5a11b25f05425e1d550896b0b4cd981be4fcfec57cf7f67ef2 output
hash vh1:51bb7ac28d1b3ec8e41256c880baf4cfecec865c5334416166f0b4ac9178b911 show
hash vh1:41dd63c0ac25d4218a01705185534bddef5f4ad316dcdcac4b7bdf2107c78898 refuse
hash vh1:9ba34b7aa8d54ca32ef7590bdd6f1dd6f80518cd80419c8c294da8606b2649f6 warn

# voltaic 2 signature sidecar — generated, do not edit
with_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut at + mut cursor + mut end + mut i + diverge @ _path shared, text shared
handler_respelled : &str -> String @ line shared
bound_name : &str -> Option<(String, String)> ! none @ trimmed shared
last_bind : &[String] -> usize -> Option<usize> ! none + mut at + diverge @ lines shared, before shared
lambda_bind : &mut Vec<String> -> usize -> () ! mut end + mut i + diverge @ lines shared, at shared
WITH_DO : Rewrite

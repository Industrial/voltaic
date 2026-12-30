# voltaic interface 1.0 — generated, do not edit
edition 4.0
with_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut at + mut cursor + mut end + mut i + diverge @ _path shared, text shared
handler_respelled : &str -> String @ line shared
bound_name : &str -> Option<(String, String)> ! none @ trimmed shared
last_bind : &[String] -> usize -> Option<usize> ! none + mut at + diverge @ lines shared, before shared
lambda_bind : &mut Vec<String> -> usize -> () ! mut end + mut i + diverge @ lines shared, at shared
WITH_DO : Rewrite
hash vh1:edb5688331543cfb975f07bbf57c74f63d835c076eeb6b97e4d0146e780b615b WITH_DO

# voltaic interface 1.0 — generated, do not edit
edition 4.0
const_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut kept @ path shared, text shared
kept_deletions : &Path -> &[String] -> &[usize] -> &String -> String ! mut kept @ path shared, lines shared, found shared, was shared
same : &Path -> &str -> &String -> bool @ path shared, text shared, was shared
unmarked : &[String] -> &[usize] -> String @ lines shared, at shared
unconst : &str -> String @ line shared
visibility : &str -> &str @ line shared
named : &str -> bool @ text shared
receiver_value : &str -> Option<(&str, &str)> ! none @ after shared
written_value : &str -> bool @ line shared
const_marked : &[String] -> Vec<usize> @ lines shared
CONST_INFERRED : Rewrite
hash vh1:9a4a84003e3194ddb03a1b5e8248eaa640177367463666a9c7a81c3beda33452 CONST_INFERRED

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
hash vh1:ad9529e554b3d30c2280858efec2c4c8092187d07a23d4a933e3308fb70e5cd5 CONST_INFERRED

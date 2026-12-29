# voltaic interface 1.0 — generated, do not edit
edition 4.0
const_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut kept @ path shared, text shared
kept_deletions : &Path -> &[String] -> &[usize] -> &String -> String ! mut kept @ path shared, lines shared, found shared, was shared
same : &Path -> &str -> &String -> bool @ path shared, text shared, was shared
unmarked : &[String] -> &[usize] -> String @ lines shared, at shared
unconst : &str -> String @ line shared
written_value : &str -> bool @ line shared
const_marked : &[String] -> Vec<usize> @ lines shared
CONST_INFERRED : Rewrite
hash vh1:56d6f44eced2749c707739741cf62871a1048c6f77a5f4d055da62f2306b1fee CONST_INFERRED

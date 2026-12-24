# voltaic 2 signature sidecar — generated, do not edit
const_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut kept @ path shared, text shared
kept_deletions : &Path -> &[String] -> &[usize] -> &String -> String ! mut kept @ path shared, lines shared, found shared, was shared
same : &Path -> &str -> &String -> bool @ path shared, text shared, was shared
unmarked : &[String] -> &[usize] -> String @ lines shared, at shared
unconst : &str -> String @ line shared
written_value : &str -> bool @ line shared
const_marked : &[String] -> Vec<usize> @ lines shared
CONST_INFERRED : Rewrite

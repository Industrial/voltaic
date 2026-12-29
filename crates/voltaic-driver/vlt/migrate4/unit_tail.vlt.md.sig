# voltaic interface 1.0 — generated, do not edit
edition 4.0
tail_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut kept + diverge @ path shared, text shared
kept_deletions : &Path -> &[&str] -> &[usize] -> &(String, String) -> Vec<usize> ! none + mut kept @ path shared, lines shared, found shared, was shared
tail_built : &Path -> &str -> Option<(String, String)> ! none @ path shared, text shared
sidecar : &str -> Option<String> ! none @ text shared
without : &[&str] -> &[usize] -> String @ lines shared, deleted shared
tail_candidates : &[&str] -> Vec<usize> ! diverge @ lines shared
closes_block : &[&str] -> usize -> bool ! diverge @ lines shared, at shared
tail_indent_of : &str -> usize @ line shared
says_only_unit : &str -> bool @ line shared
UNIT_TAIL : Rewrite
hash vh1:326ca169a7a9be1bcf9e1bf654caf5f07476d5a4e112be09d4ed20ccd5207662 UNIT_TAIL

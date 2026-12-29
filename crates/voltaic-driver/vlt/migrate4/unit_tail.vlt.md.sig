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
hash vh1:0f762016c85cb507d369c4ddd9cf3ce7f10ba6817d1c15290e55d31d27edafcb UNIT_TAIL

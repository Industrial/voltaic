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
hash vh1:e0c8d7d1dbcf4f69010fa2c8874841727250f29b01e8225e23d48cf1a9bb49ab UNIT_TAIL

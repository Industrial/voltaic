# voltaic interface 1.0 — generated, do not edit
edition 4.0
async_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut now @ path shared, text shared
kept_edits : &Path -> &[String] -> &[(usize, Vec<Vec<String>>)] -> &(String, String) -> String ! mut now @ path shared, lines shared, found shared, was shared
held : &Path -> &str -> &(String, String) -> bool @ path shared, text shared, was shared
async_edits : &[String] -> Vec<(usize, Vec<Vec<String>>)> @ lines shared
signature_head : &str -> bool @ head shared
plain_name : &str -> bool @ name shared
ASYNC_INFERRED : Rewrite
hash vh1:5f7c89856202f71de18e084db71bdb059ca514d6a7fb77333b347a4fb31a80d3 ASYNC_INFERRED

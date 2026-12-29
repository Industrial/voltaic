# voltaic interface 1.0 — generated, do not edit
edition 4.0
async_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut now @ path shared, text shared
kept_edits : &Path -> &[String] -> &[(usize, Vec<Vec<String>>)] -> &(String, String) -> String ! mut now @ path shared, lines shared, found shared, was shared
held : &Path -> &str -> &(String, String) -> bool @ path shared, text shared, was shared
async_edits : &[String] -> Vec<(usize, Vec<Vec<String>>)> @ lines shared
signature_head : &str -> bool @ head shared
plain_name : &str -> bool @ name shared
ASYNC_INFERRED : Rewrite
hash vh1:d23a6d2f69624fe34ebf9102bf2223562c6656c66f35c9b57a3fc5e218feeac7 ASYNC_INFERRED

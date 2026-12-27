# voltaic 2 signature sidecar — generated, do not edit
ATTRIBUTE : &str
propagate_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut all + mut at + mut now + diverge @ path shared, text shared
armed_text : &str -> String ! mut at + diverge @ text shared
gap_after : &str -> &str @ head shared
first_code : &str -> usize ! mut at + diverge @ text shared
refused : &str -> Refusal @ reason shared
unchanged_renames : String -> Rewritten @ text owned
same : &Path -> &str -> &(String, String) -> bool @ path shared, text shared, was shared
shifted : &[(usize, usize)] -> usize -> Vec<(usize, usize)> @ spans shared, by shared
marked : &Path -> &str -> &[(usize, usize)] -> &(String, String) -> String ! mut all + mut now @ path shared, text shared, sites shared, was shared
dropped : &Path -> &str -> &[(usize, usize)] -> &(String, String) -> String ! mut all + mut now @ path shared, text shared, sites shared, was shared
spelled : &str -> usize -> usize -> bool -> String @ text shared, start shared, end shared, wrapped shared
cut : &str -> usize -> usize -> bool -> String @ text shared, start shared, end shared, unwrap shared
PROPAGATE : Rewrite

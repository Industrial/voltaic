# voltaic 2 signature sidecar — generated, do not edit
reassign_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal @ _path shared, text shared
colon_eq : &str -> usize -> Option<usize> ! none @ text shared, from shared
row_split : &str -> &[usize] -> usize -> Option<(usize, usize, String)> ! none @ text shared, starts shared, target owned
discards : &str -> &str -> bool @ was shared, now shared
line_starts : &str -> Vec<usize> @ text shared
line_of : &[usize] -> usize -> usize @ starts shared, offset shared
REASSIGN : Rewrite

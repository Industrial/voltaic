# voltaic interface 1.0 — generated, do not edit
edition 4.0
reassign_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal @ _path shared, text shared
colon_eq : &str -> usize -> Option<usize> ! none @ text shared, from shared
row_split : &str -> &[usize] -> usize -> Option<(usize, usize, String)> ! none @ text shared, starts shared, target owned
discards : &str -> &str -> bool @ was shared, now shared
line_starts : &str -> Vec<usize> @ text shared
line_of : &[usize] -> usize -> usize @ starts shared, offset shared
REASSIGN : Rewrite
hash vh1:f1ad83a9c2cc529bf7533582fc689f589c238aed8029b66c19774e48b3ed1711 REASSIGN

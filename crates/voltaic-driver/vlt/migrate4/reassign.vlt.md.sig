# voltaic interface 1.0 — generated, do not edit
edition 4.0
reassign_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal @ _path shared, text shared
colon_eq : &str -> usize -> Option<usize> ! none @ text shared, from shared
row_split : &str -> &[usize] -> usize -> Option<(usize, usize, String)> ! none @ text shared, starts shared, target owned
discards : &str -> &str -> bool @ was shared, now shared
line_starts : &str -> Vec<usize> @ text shared
line_of : &[usize] -> usize -> usize @ starts shared, offset shared
REASSIGN : Rewrite
hash vh1:a71d92668c4f4afcb5d4f9a4aaf295f4d2638eeafba34859927453618d6ea538 REASSIGN

# voltaic interface 1.0 — generated, do not edit
edition 4.0
over_mut_row : &str -> &str -> bool @ was shared, now shared
over_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut current + diverge @ _path shared, text shared
over_assigned : &str -> &Expr -> Option<String> ! none + diverge @ text shared, e shared
over_place : &Expr -> bool ! diverge @ __vlt_a0 shared
OVER_ASSIGN : Rewrite
hash vh1:27b611e0a79bdf4d26bb19f59fc31f5303daae3ff366d9f6631be771f6ad522d OVER_ASSIGN

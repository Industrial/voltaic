# voltaic interface 1.0 — generated, do not edit
edition 4.0
over_mut_row : &str -> &str -> bool @ was shared, now shared
over_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut current + diverge @ _path shared, text shared
broadcast_left : &str -> usize -> Refusal @ text shared, at shared
over_assigned : &str -> &Expr -> Option<String> ! none + diverge @ text shared, e shared
over_place : &Expr -> bool ! diverge @ __vlt_a0 shared
OVER_ASSIGN : Rewrite
hash vh1:b71833d00dc8d3fdb0eb7d8f529b4225c952565a40ab8f02a3e683affddb60ce OVER_ASSIGN

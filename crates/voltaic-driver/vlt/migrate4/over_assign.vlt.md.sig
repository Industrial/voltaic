# voltaic interface 1.0 — generated, do not edit
edition 4.0
over_mut_row : &str -> &str -> bool @ was shared, now shared
over_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut current + diverge @ _path shared, text shared
over_assigned : &str -> &Expr -> Option<String> ! none + diverge @ text shared, e shared
over_place : &Expr -> bool ! diverge @ __vlt_a0 shared
OVER_ASSIGN : Rewrite
hash vh1:b33f6d8373b994b9e868fa58a442caad2e7e1167a5828ebee02ffa9adc66a4a6 OVER_ASSIGN

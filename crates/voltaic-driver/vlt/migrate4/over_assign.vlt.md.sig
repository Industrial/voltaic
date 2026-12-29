# voltaic 2 signature sidecar — generated, do not edit
over_mut_row : &str -> &str -> bool @ was shared, now shared
over_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut current + diverge @ _path shared, text shared
over_assigned : &str -> &Expr -> Option<String> ! none + diverge @ text shared, e shared
over_place : &Expr -> bool ! diverge @ __vlt_a0 shared
OVER_ASSIGN : Rewrite

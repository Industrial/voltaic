# voltaic 2 signature sidecar — generated, do not edit
mut_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut at + mut end + mut near + mut start + diverge @ path shared, text shared
without_std : &Path -> &str -> Vec<voltaic_ast::Span> @ path shared, text shared
without_muts : &str -> &[voltaic_ast::Span] -> String @ text shared, spans shared
formatted : &str -> String -> String ! mut at + mut end + mut near + mut start + diverge @ before shared, after owned
blanks_only : &str -> &str -> bool @ left shared, right shared
touched_runs : &[&str] -> &[&str] -> Vec<bool> ! mut at + mut end + mut near + mut start + diverge @ was shared, now shared
MUT : Rewrite

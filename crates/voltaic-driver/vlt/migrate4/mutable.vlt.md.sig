# voltaic interface 1.0 — generated, do not edit
edition 4.0
mut_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal + mut at + mut end + mut near + mut shift + mut start + diverge @ path shared, text shared
cursor_muts : &str -> Vec<voltaic_ast::Span> ! mut shift @ text shared
cursor_starts : &str -> Vec<usize> @ text shared
without_std : &Path -> &str -> Vec<voltaic_ast::Span> @ path shared, text shared
without_muts : &str -> &[voltaic_ast::Span] -> String @ text shared, spans shared
formatted : &str -> String -> String ! mut at + mut end + mut near + mut start + diverge @ before shared, after owned
blanks_only : &str -> &str -> bool @ left shared, right shared
touched_runs : &[&str] -> &[&str] -> Vec<bool> ! mut at + mut end + mut near + mut start + diverge @ was shared, now shared
MUT : Rewrite
hash vh1:66f6aa4df8686d4f5347096cfc38d53baf5370fb6416ebc9a55a4731d00fcb4f MUT
hash vh1:d4d06a407d9eff96324f9a9c9e72b0b3442bdfe7178133ce3b88e3bfbc1dd022 formatted

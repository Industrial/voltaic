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
hash vh1:b5378a08b8f9b170af648ee387a5a1fe194d68da961160c07e5113bfb3f4c1b8 MUT
hash vh1:65d5b48f2d13578eb4b5b34ad0fe77e9194f7d07652c7bd804e76d5992b0dd40 formatted

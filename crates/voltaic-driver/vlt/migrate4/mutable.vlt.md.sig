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
hash vh1:ea1b5dcdf9b1f351d56d5a2e189d860bab24e61eb48aa68dde7b2484e6a57349 MUT
hash vh1:c66f35d02f36f813e7f20e73c6aef6eaacf9666663e86fee15fff5c79dceca98 formatted

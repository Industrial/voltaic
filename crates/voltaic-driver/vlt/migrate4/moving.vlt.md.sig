# voltaic interface 1.0 — generated, do not edit
edition 4.0
move_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal @ path shared, text shared
without_move : &str -> &[voltaic_ast::Span] -> String @ text shared, found shared
keyword_before : &str -> usize -> Option<std::ops::Range<usize>> ! none @ text shared, start shared
MOVE : Rewrite
hash vh1:33afc209f74b4eb7a45f02365cfd92360756e55d32106aaa241278140fcaf562 MOVE

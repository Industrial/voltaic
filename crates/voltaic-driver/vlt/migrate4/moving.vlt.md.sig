# voltaic interface 1.0 — generated, do not edit
edition 4.0
move_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal @ path shared, text shared
without_move : &str -> &[voltaic_ast::Span] -> String @ text shared, found shared
keyword_before : &str -> usize -> Option<std::ops::Range<usize>> ! none @ text shared, start shared
MOVE : Rewrite
hash vh1:af3986e03c19710de3b8d4fbce9dd3d1263f73fabe6fb059bfc42ae87b196016 MOVE

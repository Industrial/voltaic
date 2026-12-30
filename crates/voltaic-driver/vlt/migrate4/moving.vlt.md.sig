# voltaic interface 1.0 — generated, do not edit
edition 4.0
move_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal @ path shared, text shared
without_move : &str -> &[voltaic_ast::Span] -> String @ text shared, found shared
keyword_before : &str -> usize -> Option<std::ops::Range<usize>> ! none @ text shared, start shared
MOVE : Rewrite
hash vh1:e202f60e6c713ffe01ec1b6bdcbc683c84fb69155e5f6d71cec25c788520a701 MOVE

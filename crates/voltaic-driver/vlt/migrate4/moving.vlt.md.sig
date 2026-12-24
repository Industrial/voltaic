# voltaic 2 signature sidecar — generated, do not edit
move_rewrite : &Path -> &str -> Result<Rewritten, Refusal> ! fail Refusal @ path shared, text shared
without_move : &str -> &[voltaic_ast::Span] -> String @ text shared, found shared
keyword_before : &str -> usize -> Option<std::ops::Range<usize>> ! none @ text shared, start shared
MOVE : Rewrite
